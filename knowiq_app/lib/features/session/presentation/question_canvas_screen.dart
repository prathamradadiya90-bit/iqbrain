import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/constants/motion_tokens.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/utils/sound_fx_service.dart';
import '../../../core/widgets/confetti_burst.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../cognitive_engine/domain/irt_engine.dart';
import '../../cognitive_engine/domain/question_item.dart';
import '../../growth/presentation/success_story.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../onboarding/presentation/age_gate_screen.dart';
import 'widgets/shape_cell_canvas.dart';

/// Single DRY Question Canvas rendering all 12 v3.0 exercise types across all 9 fields.
/// - Clean distraction-free focus: NO brain logo, NO hearts bar, NO leaderboards, NO ads.
/// - Supports Read Aloud, Hint, Skip for now, Report this question, and keyboard shortcuts.
class QuestionCanvasScreen extends ConsumerStatefulWidget {
  final List<QuestionItem> items;
  final bool isBaseline;
  final bool countsAsTry;
  final bool isDailyMystery;
  final bool isMistakeReview;
  final List<String>? mistakeSourceParentIds;
  final bool advancesPath;
  final String sessionTitle;
  final bool untimed;
  final int initialQuestionIndex;
  final List<bool> initialOutcomes;
  final List<QuestionItem> initialMissedItems;
  final String? duelOpponentName;
  final int? duelSeed;
  final int? duelTargetScore;

  const QuestionCanvasScreen({
    super.key,
    required this.items,
    required this.isBaseline,
    this.countsAsTry = true,
    this.isDailyMystery = false,
    this.isMistakeReview = false,
    this.mistakeSourceParentIds,
    this.advancesPath = false,
    required this.sessionTitle,
    this.untimed = true,
    this.initialQuestionIndex = 0,
    this.initialOutcomes = const [],
    this.initialMissedItems = const [],
    this.duelOpponentName,
    this.duelSeed,
    this.duelTargetScore,
  });

  @override
  ConsumerState<QuestionCanvasScreen> createState() =>
      _QuestionCanvasScreenState();
}

class _QuestionCanvasScreenState extends ConsumerState<QuestionCanvasScreen> {
  static const int _paceSeconds = 25;

  late final List<QuestionItem> _activeItems =
      List<QuestionItem>.from(widget.items.take(18));
  late final List<String>? _mistakeSourceIds = widget.mistakeSourceParentIds != null
      ? List<String>.from(widget.mistakeSourceParentIds!)
      : null;

  int _index = 0;
  String? _selectedId;
  bool _showHint = false;
  bool _hintUnlockedForCurrent = false;
  bool _isMemoryFlashing = false;
  bool _memoryRevealed = false;
  int _memorySpotlightIdx = 0;
  int _secondsLeft = _paceSeconds;
  bool _paceElapsed = false;
  bool _isSubmitting = false;
  bool _readingAloud = false;
  Timer? _memoryTimer;
  Timer? _paceTimer;

  // Interactive exercise state for Symbol Hunt (#8), Matching Pairs (#10),
  // Reverse Builder (#7), Number Recall (#3), Typing (#12) & contextual tips.
  final Set<int> _huntSelectedIndices = {};
  final Map<String, String> _matchedPairs = {};
  String? _selectedCueLeft;
  final TextEditingController _typingCtrl = TextEditingController();
  final List<int> _reverseOrderSlotIndices = [];
  List<String> _reversePoolTokens = [];
  bool _numberSeriesTypingMode = false;
  bool _tipDismissedForCurrent = false;
  bool _tipForceOpened = false;

  final Map<CognitiveField, List<ObservedResponse>> _resultsByField = {};
  final List<QuestionItem> _missedItems = [];
  final List<bool> _outcomeHistory = [];
  late final DateTime _sessionStartedAt = DateTime.now();
  int _correctCount = 0;
  int _sessionCombo = 0;

  QuestionItem get _current => _activeItems[_index];

  bool get _isTypingActive =>
      _current.mechanic == QuestionMechanic.wordFluencyTyping ||
      (_current.mechanic == QuestionMechanic.numberSeries &&
          _numberSeriesTypingMode);

  bool get _isAnchorItem => _current.itemId.startsWith('gen_ltr_enc_');

  void _playTapSound() {
    SoundFxService.tapSelection(
      soundEnabled: ref.read(appControllerProvider).soundEnabled,
    );
  }

  @override
  void initState() {
    super.initState();
    if (_activeItems.isNotEmpty) {
      _index = widget.initialQuestionIndex.clamp(0, _activeItems.length - 1);
      final restoredCount = widget.initialOutcomes.length.clamp(0, _index);
      for (var i = 0; i < restoredCount; i++) {
        final item = _activeItems[i];
        final ok = widget.initialOutcomes[i];
        _outcomeHistory.add(ok);
        if (ok) {
          _correctCount++;
        }
        _resultsByField.putIfAbsent(item.field, () => []).add(
              ObservedResponse(
                irtA: item.irtA,
                irtB: item.irtB,
                isCorrect: ok,
              ),
            );
      }
      _missedItems.addAll(widget.initialMissedItems);
      _prepareCurrentItem();
    }
  }

  @override
  void dispose() {
    _memoryTimer?.cancel();
    _paceTimer?.cancel();
    _typingCtrl.dispose();
    super.dispose();
  }

  void _startPaceTimerIfNeeded() {
    _paceTimer?.cancel();
    if (widget.untimed || !_memoryRevealed) return;
    _paceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          _paceElapsed = true;
        });
      }
    });
  }

  void _prepareCurrentItem() {
    _memoryTimer?.cancel();
    _paceTimer?.cancel();
    _selectedId = null;
    _huntSelectedIndices.clear();
    _matchedPairs.clear();
    _selectedCueLeft = null;
    _typingCtrl.clear();
    _reverseOrderSlotIndices.clear();
    _numberSeriesTypingMode = false;
    _tipDismissedForCurrent = false;
    _tipForceOpened = false;
    final revTokens = _current.memoryTokens;
    _reversePoolTokens = (_current.mechanic == QuestionMechanic.reverseOrder &&
            revTokens != null &&
            revTokens.isNotEmpty)
        ? SeededRng(_current.seed ^ _current.itemId.hashCode)
            .shuffled(revTokens)
        : const [];
    _isSubmitting = false;
    _showHint = false;
    _hintUnlockedForCurrent = false;
    _readingAloud = false;
    _secondsLeft = _paceSeconds;
    _paceElapsed = false;

    final tokens = _current.memoryTokens;
    final isFlashMechanic =
        _current.mechanic == QuestionMechanic.memoryFlash ||
            _current.mechanic == QuestionMechanic.reverseOrder;

    if (isFlashMechanic && tokens != null && tokens.isNotEmpty) {
      _isMemoryFlashing = true;
      _memoryRevealed = false;
      _memorySpotlightIdx = 0;
      _memoryTimer = Timer.periodic(const Duration(milliseconds: 700), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_memorySpotlightIdx < tokens.length - 1) {
          setState(() => _memorySpotlightIdx++);
        } else {
          timer.cancel();
          setState(() {
            _isMemoryFlashing = false;
            _memoryRevealed = true;
          });
          _startPaceTimerIfNeeded();
        }
      });
    } else {
      _isMemoryFlashing = false;
      _memoryRevealed = true;
      _startPaceTimerIfNeeded();
    }
  }

  bool get _canCheck {
    if (!_memoryRevealed) return false;
    switch (_current.mechanic) {
      case QuestionMechanic.symbolHunt:
        return _huntSelectedIndices.isNotEmpty;
      case QuestionMechanic.matchingPairs:
        final pairs = _current.matchingPairs ?? const {};
        return _matchedPairs.length == pairs.length && pairs.isNotEmpty;
      case QuestionMechanic.reverseOrder:
        if (_reversePoolTokens.isNotEmpty) {
          return _reverseOrderSlotIndices.length == _reversePoolTokens.length;
        }
        return _selectedId != null;
      case QuestionMechanic.numberSeries:
        if (_numberSeriesTypingMode) {
          return _typingCtrl.text.trim().isNotEmpty;
        }
        return _selectedId != null;
      case QuestionMechanic.wordFluencyTyping:
        return _typingCtrl.text.trim().isNotEmpty;
      default:
        return _selectedId != null;
    }
  }

  String _normalizeAnswer(String raw) {
    return raw
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[.,!?;:]+|[.,!?;:]+$'), '')
        .toLowerCase();
  }

  bool _evaluateCurrentAnswer() {
    final item = _current;
    switch (item.mechanic) {
      case QuestionMechanic.symbolHunt:
        final grid = item.huntGrid ?? const [];
        final target = item.targetSymbol ?? '';
        final expectedIndices = <int>{
          for (var i = 0; i < grid.length; i++)
            if (grid[i] == target) i,
        };
        return expectedIndices.isNotEmpty &&
            _huntSelectedIndices.length == expectedIndices.length &&
            _huntSelectedIndices.containsAll(expectedIndices);
      case QuestionMechanic.matchingPairs:
        final expected = item.matchingPairs ?? const {};
        if (_matchedPairs.length != expected.length) return false;
        return expected.entries
            .every((e) => _matchedPairs[e.key] == e.value);
      case QuestionMechanic.reverseOrder:
        final tokens = item.memoryTokens;
        if (_reversePoolTokens.isNotEmpty &&
            tokens != null &&
            tokens.isNotEmpty) {
          final expected = tokens.reversed.toList();
          if (_reverseOrderSlotIndices.length != expected.length) return false;
          for (var i = 0; i < expected.length; i++) {
            final idx = _reverseOrderSlotIndices[i];
            if (idx < 0 || idx >= _reversePoolTokens.length) return false;
            if (_reversePoolTokens[idx] != expected[i]) return false;
          }
          return true;
        }
        return _selectedId == item.correctId;
      case QuestionMechanic.numberSeries:
        if (_numberSeriesTypingMode) {
          final expectedOpt = item.options
              .where((o) => o.id == item.correctId)
              .firstOrNull;
          if (expectedOpt == null) return false;
          final typedNorm = _normalizeAnswer(_typingCtrl.text);
          final expectedNorm = _normalizeAnswer(expectedOpt.label);
          if (typedNorm == expectedNorm) return true;
          final typedNum = num.tryParse(typedNorm);
          final expectedNum = num.tryParse(expectedNorm);
          return typedNum != null &&
              expectedNum != null &&
              typedNum == expectedNum;
        }
        return _selectedId == item.correctId;
      case QuestionMechanic.wordFluencyTyping:
        final typed = _normalizeAnswer(_typingCtrl.text);
        if (typed.isEmpty) return false;
        final accepted = <String>[
          ...?item.acceptedAnswers,
          if ((item.acceptedAnswers == null || item.acceptedAnswers!.isEmpty) &&
              item.options.isNotEmpty)
            item.options.first.label,
        ];
        return accepted
            .map(_normalizeAnswer)
            .where((a) => a.isNotEmpty)
            .any((a) => _isSpellingClose(typed, a));
      default:
        return _selectedId == item.correctId;
    }
  }

  /// Spelling-tolerant check for Exercise 12 (Word fluency / typing, Section 9.2).
  bool _isSpellingClose(String a, String b) {
    if (a == b) return true;
    if ((a.length - b.length).abs() > 1 || b.length < 4) return false;
    var diffs = 0;
    final len = a.length < b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      if (a[i] != b[i]) diffs++;
    }
    diffs += (a.length - b.length).abs();
    return diffs <= 1;
  }

  void _selectOptionByIndex(int idx) {
    if (!_memoryRevealed) return;
    if (idx >= 0 && idx < _current.options.length) {
      SoundFxService.tapSelection(
          soundEnabled: ref.read(appControllerProvider).soundEnabled);
      setState(() => _selectedId = _current.options[idx].id);
    }
  }

  void _skipForNow() {
    if (_index >= _activeItems.length - 1 || _isSubmitting || _isAnchorItem) {
      return;
    }
    setState(() {
      final skipped = _activeItems.removeAt(_index);
      _activeItems.add(skipped);
      final srcIds = _mistakeSourceIds;
      if (srcIds != null && _index < srcIds.length) {
        final skippedId = srcIds.removeAt(_index);
        srcIds.add(skippedId);
      }
      _prepareCurrentItem();
    });
  }

  void _triggerReadAloud() {
    final soundOn = ref.read(appControllerProvider).soundEnabled;
    SoundFxService.playToneSequence(const [2, 3], soundEnabled: soundOn);
    setState(() => _readingAloud = true);
  }

  Future<void> _submitAnswer() async {
    if (_isSubmitting || _activeItems.isEmpty || !_canCheck) return;
    _isSubmitting = true;
    _paceTimer?.cancel();

    final item = _current;
    final isCorrect = _evaluateCurrentAnswer();
    final controller = ref.read(appControllerProvider.notifier);
    final state = ref.read(appControllerProvider);

    unawaited(SoundFxService.playAnswerFeedback(
      isCorrect: isCorrect,
      soundEnabled: state.soundEnabled,
    ));

    _outcomeHistory.add(isCorrect);
    int remainingHearts = state.tryEconomy.heartsRemaining;
    if (isCorrect) {
      _correctCount++;
      _sessionCombo++;
    } else {
      _sessionCombo = 0;
      _missedItems.add(item);
      if (widget.countsAsTry) {
        remainingHearts = controller.loseHeartOnMistake();
      }
    }

    _resultsByField.putIfAbsent(item.field, () => []).add(
          ObservedResponse(
            irtA: item.irtA,
            irtB: item.irtB,
            isCorrect: isCorrect,
          ),
        );

    final action = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(BrandTokens.radiusXl)),
      ),
      builder: (_) => _FeedbackSheet(
        isCorrect: isCorrect,
        item: item,
        isLast: _index == _activeItems.length - 1,
        questionIndex: _index,
        comboCount: _sessionCombo,
        celebrationsEnabled: state.celebrationEffectsEnabled,
        lang: state.interfaceLang,
        questionLang: state.questionLang,
      ),
    );

    if (!mounted) return;

    // Pause session if learner ran out of all 5 hearts mid-test (Duolingo style).
    if (widget.countsAsTry && !isCorrect && remainingHearts <= 0) {
      await _showOutOfHeartsDialog();
      if (!mounted) return;
      final refreshed = ref.read(appControllerProvider).tryEconomy.heartsRemaining;
      if (refreshed <= 0) {
        _savePausedIfApplicable();
        Navigator.of(context).pop();
        return;
      }
    }
    if (action == 'similar' && !isCorrect && _index < _activeItems.length - 1) {
      // Optionally offer a similar item from the same field/tier right after a miss
      final repo = ref.read(itemRepositoryProvider);
      final similar = repo.getItemsForField(
        field: item.field,
        targetTier: (item.difficultyTier - 1).clamp(1, 3),
        sessionSeed: DateTime.now().millisecondsSinceEpoch,
        count: 1,
      );
      if (similar.isNotEmpty) {
        _activeItems.insert(_index + 1, similar.first);
        final srcIds = _mistakeSourceIds;
        if (srcIds != null && _index + 1 <= srcIds.length) {
          srcIds.insert(_index + 1, '');
        }
      }
    }

    if (_index < _activeItems.length - 1) {
      setState(() {
        _index++;
        _prepareCurrentItem();
      });
    } else {
      final prevSessions = state.sessionsCompleted;
      final controller = ref.read(appControllerProvider.notifier);
      controller.recordPlaySeconds(
        DateTime.now().difference(_sessionStartedAt).inSeconds,
      );
      controller.recordSessionCompletion(
        isBaseline: widget.isBaseline,
        countsAsTry: widget.countsAsTry,
        isDailyMystery: widget.isDailyMystery,
        advancesPath: widget.advancesPath &&
            !widget.isBaseline &&
            !widget.isDailyMystery &&
            !widget.isMistakeReview,
        mysteryOutcomes: widget.isDailyMystery ? _outcomeHistory : null,
        resultsByField: _resultsByField,
        missedItems: widget.isMistakeReview ? const [] : _missedItems,
        completedItems: _activeItems,
      );
      if (widget.isMistakeReview) {
        for (var i = 0; i < _activeItems.length; i++) {
          final solved = i < _outcomeHistory.length && _outcomeHistory[i];
          final srcIds = _mistakeSourceIds;
          final targetId = (srcIds != null && i < srcIds.length)
              ? srcIds[i]
              : _activeItems[i].parentBaseId;
          if (targetId.isEmpty) continue;
          controller.resolveMistakeItem(
            targetId,
            mastered: solved,
          );
        }
      }
      if (widget.duelOpponentName != null &&
          widget.duelSeed != null &&
          widget.duelTargetScore != null) {
        controller.recordFriendDuelResult(
          opponentName: widget.duelOpponentName!,
          seed: widget.duelSeed!,
          myScore: _correctCount,
          friendScore: widget.duelTargetScore!,
          totalQuestions: _activeItems.length,
        );
      }
      if (widget.isBaseline) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (ctx) => StartingPointResultScreen(
              onStartFirstTask: () => Navigator.of(ctx).pop(),
            ),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => _SessionSummaryScreen(
              title: widget.sessionTitle,
              total: _activeItems.length,
              correct: _correctCount,
              outcomes: _outcomeHistory,
              items: List<QuestionItem>.from(_activeItems),
              missedItems: List<QuestionItem>.from(_missedItems),
              isFirstSessionEver: prevSessions == 0,
            ),
          ),
        );
      }
    }
  }

  void _openAskQuestion() {
    Navigator.of(context).push(
      KnowPageRoute(builder: (_) => const HelpDeskScreen()),
    );
  }

  Future<void> _showOutOfHeartsDialog() async {
    final c = context.kc;
    final ctrl = ref.read(appControllerProvider.notifier);
    final st = ref.read(appControllerProvider);
    final nextHeartDur = st.tryEconomy.timeUntilNextHeart();
    final mins = nextHeartDur?.inMinutes ?? 300;
    final h = mins ~/ 60;
    final m = mins % 60;
    final toBonus = TryEconomyState.completionsPerBonusHeart -
        (st.sessionsCompleted % TryEconomyState.completionsPerBonusHeart);

    await showKnowDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.favorite_border_rounded, color: c.danger),
            const SizedBox(width: 8),
            const Expanded(child: Text('Out of Hearts')),
          ],
        ),
        content: Text(
          'You used all 5 hearts. Your test progress is safely paused.\n\n'
          '• Next +1 heart regenerates in ${h}h ${m}m (every 5 hours).\n'
          '• Complete $toBonus more task(s) to earn a bonus +1 heart.',
        ),
        actions: [
          if (AdPolicyGuard.canOfferRewardedAd(
            band: st.ageBand,
            economy: st.tryEconomy,
          ))
            TextButton.icon(
              onPressed: () async {
                if (AdPolicyGuard.requiresParentGateForAd(st.ageBand)) {
                  final ok = await ParentalGateDialog.verify(
                    ctx,
                    purpose: 'watch a child-safe ad to refill 1 heart',
                  );
                  if (!ok) return;
                }
                final refilled = await ctrl.claimRewardedHeartRefill();
                if (!ctx.mounted) return;
                if (refilled) Navigator.of(ctx).pop();
              },
              icon: const Icon(Icons.play_circle_outline_rounded),
              label: const Text('Refill +1 Heart'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Pause & Exit'),
          ),
        ],
      ),
    );
  }

  void _reportQuestion() {
    showKnowDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report this question'),
        content: const Text(
          'Let us know if this puzzle looks confusing or has an error. We log item ID and seed for review.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(BrandTokens.neutralDismissLabel),
          ),
          FilledButton(
            onPressed: () {
              ref
                  .read(appControllerProvider.notifier)
                  .reportItem(_current.itemId);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Thanks! Question ${_current.itemId} flagged for review.',
                  ),
                ),
              );
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  void _savePausedIfApplicable() {
    if (_index > 0 &&
        !widget.isBaseline &&
        !widget.isDailyMystery &&
        !widget.isMistakeReview) {
      ref.read(appControllerProvider.notifier).savePausedSession(
            PausedWorkoutSnapshot(
              title: widget.sessionTitle,
              questionIndex: _index,
              items: List<QuestionItem>.from(_activeItems),
              outcomes: List<bool>.from(_outcomeHistory),
              missedItems: List<QuestionItem>.from(_missedItems),
              countsAsTry: widget.countsAsTry,
              advancesPath: widget.advancesPath,
              untimed: widget.untimed,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final uiLang = state.interfaceLang;
    final qLang = state.questionLang;

    if (_activeItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.sessionTitle)),
        body: Center(
          child: KnowSurfaceCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('No items ready right now.',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final progress = (_index + 1) / _activeItems.length;
    final tileMinHeight = state.comfortMode
        ? BrandTokens.comfortTouchTarget
        : BrandTokens.minTouchTarget;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.digit1): () {
          if (!_isTypingActive) _selectOptionByIndex(0);
        },
        const SingleActivator(LogicalKeyboardKey.digit2): () {
          if (!_isTypingActive) _selectOptionByIndex(1);
        },
        const SingleActivator(LogicalKeyboardKey.digit3): () {
          if (!_isTypingActive) _selectOptionByIndex(2);
        },
        const SingleActivator(LogicalKeyboardKey.digit4): () {
          if (!_isTypingActive) _selectOptionByIndex(3);
        },
        const SingleActivator(LogicalKeyboardKey.enter): () {
          if (!_isTypingActive && _canCheck && !_isSubmitting) {
            _submitAnswer();
          }
        },
      },
      child: PopScope(
        canPop: _index == 0 ||
            (!widget.isBaseline &&
                !widget.isDailyMystery &&
                !widget.isMistakeReview),
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) {
            _savePausedIfApplicable();
            return;
          }
          final leave = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Leave this round?'),
              content: const Text(
                'Progress in this round will not be saved if you exit now.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Stay'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Leave'),
                ),
              ],
            ),
          );
          if (leave == true && mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final pad = KnowLayout.pagePadding(w);
                  final wideOptions = w >= 720;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 740),
                      child: Padding(
                        padding: EdgeInsets.all(pad),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Region A: Top Bar (Close X, Progress bar, Question count)
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'Leave this session',
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 36, minHeight: 36),
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                                Expanded(
                                  child: KnowAnimatedProgressBar(
                                    value: progress,
                                    height: 8,
                                    backgroundColor: c.primarySoft,
                                    color: c.primary,
                                  ),
                                ),
                                if (_sessionCombo >= 2) ...[
                                  const SizedBox(width: 6),
                                  KnowSpringPop(
                                    key: ValueKey('combo_$_sessionCombo'),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: c.amberSoft,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: c.amber.withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Text(
                                        '🔥 $_sessionCombo×',
                                        style: TextStyle(
                                          color: c.textPrimary,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(width: 6),
                                // Remaining Hearts (start 5, -1 mistake, +1/5h & +1/5 tasks)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: c.danger.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.favorite_rounded,
                                          size: 15, color: c.danger),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${state.tryEconomy.heartsRemaining}',
                                        style: TextStyle(
                                          color: c.danger,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${_index + 1}/${_activeItems.length}',
                                  style: theme.textTheme.titleMedium,
                                ),
                                IconButton(
                                  tooltip: AppStrings.askQuestion(uiLang),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 34, minHeight: 34),
                                  onPressed: _openAskQuestion,
                                  icon: const Icon(
                                    Icons.live_help_outlined,
                                    size: 20,
                                  ),
                                ),
                                IconButton(
                                  tooltip: AppStrings.reportQuestion(uiLang),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 34, minHeight: 34),
                                  onPressed: _reportQuestion,
                                  icon: const Icon(Icons.flag_outlined,
                                      size: 20),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Chip(
                                  label: Text(
                                      _current.field.localizedShortName(uiLang)),
                                  visualDensity: VisualDensity.compact,
                                ),
                                if (AppStrings.mechanicTip(
                                        uiLang, _current.mechanic.name)
                                    .isNotEmpty)
                                  ActionChip(
                                    avatar: Icon(
                                      Icons.help_outline_rounded,
                                      size: 16,
                                      color: c.primary,
                                    ),
                                    label: Text(AppStrings.mechanicLabel(
                                        uiLang, _current.mechanic.name)),
                                    onPressed: () => setState(() {
                                      _tipForceOpened = !_tipForceOpened;
                                    }),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ActionChip(
                                  avatar: Icon(
                                    _readingAloud
                                        ? Icons.volume_up_rounded
                                        : Icons.record_voice_over_outlined,
                                    size: 16,
                                    color: c.primary,
                                  ),
                                  label: Text(AppStrings.readAloud(uiLang)),
                                  onPressed: _triggerReadAloud,
                                  visualDensity: VisualDensity.compact,
                                ),
                                if (!widget.untimed)
                                  Chip(
                                    backgroundColor: _paceElapsed
                                        ? c.amberSoft
                                        : c.emeraldSoft,
                                    label: Text(
                                      _paceElapsed
                                          ? 'Take your time'
                                          : '${_secondsLeft}s',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: _paceElapsed
                                            ? c.textPrimary
                                            : c.emerald,
                                      ),
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                            if (_readingAloud)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'Reading: ${_current.localizedPrompt(qLang)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: c.primary,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            // Region B + C: Question, Stimulus & Answer Area
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: KnowMotionTokens.duration(
                                    context, KnowMotionTokens.card),
                                switchInCurve: KnowMotionTokens.easeOut,
                                transitionBuilder: (child, anim) =>
                                    FadeTransition(
                                  opacity: anim,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.025),
                                      end: Offset.zero,
                                    ).animate(anim),
                                    child: child,
                                  ),
                                ),
                                child: SingleChildScrollView(
                                  key: ValueKey('q_${_index}_${_current.itemId}'),
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      _current.localizedPrompt(qLang),
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(fontSize: 22),
                                    ),
                                    const SizedBox(height: 12),
                                    if (_shouldShowMechanicTip(
                                        state, uiLang)) ...[
                                      _MechanicTipBanner(
                                        mechanicLabel:
                                            AppStrings.mechanicLabel(
                                                uiLang, _current.mechanic.name),
                                        tipText: AppStrings.mechanicTip(
                                            uiLang, _current.mechanic.name),
                                        gotItLabel:
                                            AppStrings.gotItBtn(uiLang),
                                        skipLabel:
                                            AppStrings.skipTipsBtn(uiLang),
                                        onGotIt: () {
                                          ref
                                              .read(appControllerProvider
                                                  .notifier)
                                              .markMechanicTipSeen(
                                                  _current.mechanic.name);
                                          setState(() {
                                            _tipDismissedForCurrent = true;
                                            _tipForceOpened = false;
                                          });
                                        },
                                        onSkipAll: () {
                                          ref
                                              .read(appControllerProvider
                                                  .notifier)
                                              .skipAllMechanicTips();
                                          setState(() {
                                            _tipDismissedForCurrent = true;
                                            _tipForceOpened = false;
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                    _StimulusView(
                                      item: _current,
                                      questionLang: qLang,
                                      uiLang: uiLang,
                                      isMemoryFlashing: _isMemoryFlashing,
                                      memorySpotlightIdx: _memorySpotlightIdx,
                                      soundEnabled: state.soundEnabled,
                                      selectedOption: _selectedId == null
                                          ? null
                                          : _current.options
                                              .where((o) => o.id == _selectedId)
                                              .firstOrNull,
                                      typedNumberPreview: _numberSeriesTypingMode
                                          ? _typingCtrl.text.trim()
                                          : null,
                                      onReplayMemory: () =>
                                          setState(() => _prepareCurrentItem()),
                                    ),
                                    AnimatedSize(
                                      duration: KnowMotionTokens.duration(
                                          context, KnowMotionTokens.dropdown),
                                      curve: KnowMotionTokens.easeOut,
                                      alignment: Alignment.topCenter,
                                      child: _showHint
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 12),
                                              child: KnowSurfaceCard(
                                                color: c.primarySoft,
                                                padding:
                                                    const EdgeInsets.all(14),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                        Icons
                                                            .lightbulb_outline_rounded,
                                                        color: c.primary),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        _current.localizedHint(
                                                            qLang),
                                                        style: theme.textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                                color: c
                                                                    .textPrimary),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildAnswerArea(
                                      c,
                                      theme,
                                      qLang,
                                      uiLang,
                                      wideOptions,
                                      tileMinHeight,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                children: [
                                  TextButton(
                                    onPressed: _index < _activeItems.length - 1 &&
                                            !_isAnchorItem
                                        ? _skipForNow
                                        : null,
                                    child: Text(AppStrings.skipForNow(uiLang)),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      if (!_showHint && !_hintUnlockedForCurrent) {
                                        final ok = ref
                                            .read(appControllerProvider.notifier)
                                            .consumeHintToken();
                                        if (!ok) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'No hint tokens left. Complete lessons or chests to earn more.',
                                              ),
                                            ),
                                          );
                                          return;
                                        }
                                        _hintUnlockedForCurrent = true;
                                      }
                                      setState(() => _showHint = !_showHint);
                                    },
                                    icon: const Icon(
                                        Icons.tips_and_updates_outlined,
                                        size: 18),
                                    label: Text(_showHint
                                        ? AppStrings.hideHint(uiLang)
                                        : AppStrings.hintTokensLabel(
                                            uiLang, state.hintTokens)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Region D: Dominant Check Action
                            KnowPrimaryButton(
                              label: AppStrings.checkBtn(uiLang),
                              onPressed: _canCheck ? _submitAnswer : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _shouldShowMechanicTip(AppState state, String uiLang) {
    final tip = AppStrings.mechanicTip(uiLang, _current.mechanic.name);
    if (tip.isEmpty) return false;
    if (_tipForceOpened) return true;
    if (_tipDismissedForCurrent) return false;
    return !state.seenMechanicTips.contains(_current.mechanic.name);
  }

  Widget _buildAnswerArea(
    KnowColors c,
    ThemeData theme,
    String qLang,
    String uiLang,
    bool wideOptions,
    double tileMinHeight,
  ) {
    if (!_memoryRevealed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Semantics(
          liveRegion: true,
          child: Text(
            AppStrings.watchAndRemember(uiLang),
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    // Exercise 7: Reverse Order Interactive Sequence Builder
    if (_current.mechanic == QuestionMechanic.reverseOrder &&
        _reversePoolTokens.isNotEmpty) {
      final totalSlots = _reversePoolTokens.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.reverseOrderTapHint(uiLang),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 10),
          KnowSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.reverseOrderSlotsLabel(uiLang),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: c.textSecondary),
                    ),
                    Text(
                      '${_reverseOrderSlotIndices.length}/$totalSlots',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: c.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List.generate(totalSlots, (slotIdx) {
                    final hasToken = slotIdx < _reverseOrderSlotIndices.length;
                    final poolIdx =
                        hasToken ? _reverseOrderSlotIndices[slotIdx] : -1;
                    final label =
                        hasToken ? _reversePoolTokens[poolIdx] : '${slotIdx + 1}';
                    return Semantics(
                      button: hasToken,
                      label: hasToken
                          ? 'Position ${slotIdx + 1}: $label. Tap to remove'
                          : 'Empty position ${slotIdx + 1}',
                      child: hasToken
                          ? KnowInteractiveSurface(
                              onTap: () {
                                _playTapSound();
                                setState(() {
                                  _reverseOrderSlotIndices.removeAt(slotIdx);
                                });
                              },
                              color: c.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: c.primary, width: 1.8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: c.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(Icons.close_rounded,
                                      size: 15, color: c.primary),
                                ],
                              ),
                            )
                          : Container(
                              constraints: const BoxConstraints(
                                  minWidth: 48, minHeight: 44),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: c.surfaceSubtle,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: c.border),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                    );
                  }),
                ),
                if (_reverseOrderSlotIndices.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          _playTapSound();
                          setState(() => _reverseOrderSlotIndices.removeLast());
                        },
                        icon: const Icon(Icons.undo_rounded, size: 17),
                        label: Text(AppStrings.reverseOrderUndo(uiLang)),
                      ),
                      const SizedBox(width: 6),
                      TextButton.icon(
                        onPressed: () {
                          _playTapSound();
                          setState(() => _reverseOrderSlotIndices.clear());
                        },
                        icon: const Icon(Icons.restart_alt_rounded, size: 17),
                        label: Text(AppStrings.reverseOrderReset(uiLang)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(_reversePoolTokens.length, (poolIdx) {
              final token = _reversePoolTokens[poolIdx];
              final used = _reverseOrderSlotIndices.contains(poolIdx);
              return Semantics(
                button: true,
                enabled: !used,
                selected: used,
                label: used ? '$token already placed' : 'Place $token',
                child: KnowInteractiveSurface(
                  onTap: used
                      ? null
                      : () {
                          _playTapSound();
                          setState(() => _reverseOrderSlotIndices.add(poolIdx));
                        },
                  color: used ? c.surfaceSubtle : c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: used ? c.border : c.primary.withValues(alpha: 0.65),
                    width: used ? 1.0 : 1.5,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 36,
                      minHeight: (tileMinHeight - 28).clamp(24, 52),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          token,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: used ? c.textSecondary : c.textPrimary,
                          ),
                        ),
                        if (used) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.check_rounded,
                              size: 16, color: c.textSecondary),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      );
    }

    // Exercise 8: Symbol Hunt interactive grid
    if (_current.mechanic == QuestionMechanic.symbolHunt &&
        _current.huntGrid != null) {
      final grid = _current.huntGrid!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Chip(
              avatar: Icon(Icons.touch_app_rounded, size: 16, color: c.primary),
              label: Text(
                AppStrings.symbolHuntSelected(
                    uiLang, _huntSelectedIndices.length),
              ),
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: grid.length <= 9 ? 3 : 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.2,
            ),
            itemCount: grid.length,
            itemBuilder: (_, idx) {
              final picked = _huntSelectedIndices.contains(idx);
              return Semantics(
                button: true,
                selected: picked,
                label: 'Cell ${idx + 1}: ${grid[idx]}',
                child: KnowInteractiveSurface(
                  onTap: () {
                    _playTapSound();
                    setState(() {
                      if (picked) {
                        _huntSelectedIndices.remove(idx);
                      } else {
                        _huntSelectedIndices.add(idx);
                      }
                    });
                  },
                  color: picked ? c.secondary : c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: picked ? c.primary : c.border,
                    width: picked ? 2.2 : 1.0,
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Text(
                          grid[idx],
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: picked ? c.secondaryInk : c.textPrimary,
                          ),
                        ),
                      ),
                      if (picked)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: c.secondaryInk,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );
    }

    // Exercise 10: Matching Pairs interactive 1-to-1 connector
    if (_current.mechanic == QuestionMechanic.matchingPairs &&
        _current.matchingPairs != null) {
      final pairs = _current.matchingPairs!;
      final leftKeys = pairs.keys.toList();
      final rightValues = pairs.values.toList()..sort();
      final pairNumberByLeft = <String, int>{};
      var pairBadgeIdx = 1;
      for (final left in leftKeys) {
        if (_matchedPairs.containsKey(left)) {
          pairNumberByLeft[left] = pairBadgeIdx++;
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                AppStrings.matchingPairsHint(uiLang),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: c.textSecondary),
              ),
              Chip(
                label: Text(
                  AppStrings.matchingPairsProgress(
                      uiLang, _matchedPairs.length, pairs.length),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    for (final left in leftKeys)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Semantics(
                          button: true,
                          selected: _selectedCueLeft == left,
                          label: _matchedPairs[left] != null
                              ? '$left paired with ${_matchedPairs[left]}'
                              : left,
                          child: KnowInteractiveSurface(
                            onTap: () {
                              _playTapSound();
                              setState(() {
                                if (_selectedCueLeft == left) {
                                  _selectedCueLeft = null;
                                } else {
                                  _selectedCueLeft = left;
                                }
                              });
                            },
                            color: _selectedCueLeft == left
                                ? c.primarySoft
                                : (_matchedPairs.containsKey(left)
                                    ? c.lightMint
                                    : c.surface),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedCueLeft == left
                                  ? c.primary
                                  : (_matchedPairs.containsKey(left)
                                      ? c.secondaryInk.withValues(alpha: 0.45)
                                      : c.border),
                              width: _selectedCueLeft == left ? 2 : 1,
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(left,
                                      style: theme.textTheme.titleMedium),
                                ),
                                if (_matchedPairs[left] != null)
                                  Flexible(
                                    child: Text(
                                      '#${pairNumberByLeft[left]} → ${_matchedPairs[left]}',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        color: c.secondaryInk,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    for (final right in rightValues)
                      Builder(
                        builder: (_) {
                          final linkedLeft = _matchedPairs.entries
                              .where((e) => e.value == right)
                              .map((e) => e.key)
                              .firstOrNull;
                          final linkedIdx = linkedLeft == null
                              ? null
                              : pairNumberByLeft[linkedLeft];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Semantics(
                              button: _selectedCueLeft != null,
                              selected: linkedIdx != null,
                              label: linkedIdx != null
                                  ? '$right paired (#$linkedIdx)'
                                  : right,
                              child: KnowInteractiveSurface(
                                onTap: _selectedCueLeft == null
                                    ? null
                                    : () {
                                        _playTapSound();
                                        setState(() {
                                          final cue = _selectedCueLeft!;
                                          if (_matchedPairs[cue] == right) {
                                            _matchedPairs.remove(cue);
                                          } else {
                                            // Maintain clean 1-to-1 bijection
                                            _matchedPairs.removeWhere(
                                                (_, v) => v == right);
                                            _matchedPairs[cue] = right;
                                          }
                                          _selectedCueLeft = null;
                                        });
                                      },
                                color: linkedIdx != null
                                    ? c.surfaceSubtle
                                    : c.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedCueLeft != null &&
                                          linkedIdx == null
                                      ? c.primary.withValues(alpha: 0.5)
                                      : c.border,
                                ),
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (linkedIdx != null) ...[
                                      Text(
                                        '#$linkedIdx ',
                                        style: TextStyle(
                                          color: c.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                    Flexible(
                                      child: Text(right,
                                          style: theme.textTheme.titleMedium),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_matchedPairs.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() {
                  _matchedPairs.clear();
                  _selectedCueLeft = null;
                }),
                child: Text(AppStrings.clearPairsBtn(uiLang)),
              ),
            ),
        ],
      );
    }

    // Exercise 12: Word Fluency / Typing
    if (_current.mechanic == QuestionMechanic.wordFluencyTyping) {
      return KnowSurfaceCard(
        padding: const EdgeInsets.all(16),
        child: TextField(
          controller: _typingCtrl,
          textInputAction: TextInputAction.done,
          scrollPadding: const EdgeInsets.only(bottom: 120),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) {
            if (_canCheck && !_isSubmitting) _submitAnswer();
          },
          decoration: InputDecoration(
            labelText: AppStrings.typeYourAnswer(uiLang),
            hintText: AppStrings.typeAnswerHint(uiLang),
            suffixIcon: _typingCtrl.text.isEmpty
                ? null
                : IconButton(
                    tooltip: AppStrings.reverseOrderReset(uiLang),
                    onPressed: () {
                      _typingCtrl.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
      );
    }

    // Exercise 3: Number Series with optional active-recall typing toggle
    if (_current.mechanic == QuestionMechanic.numberSeries) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_numberSeriesTypingMode)
            KnowSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _typingCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                    signed: true, decimal: true),
                textInputAction: TextInputAction.done,
                scrollPadding: const EdgeInsets.only(bottom: 120),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) {
                  if (_canCheck && !_isSubmitting) _submitAnswer();
                },
                decoration: InputDecoration(
                  labelText: AppStrings.typeYourAnswer(uiLang),
                  hintText: AppStrings.typeNumberHint(uiLang),
                  suffixIcon: _typingCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: AppStrings.reverseOrderReset(uiLang),
                          onPressed: () {
                            _typingCtrl.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            )
          else
            _buildStandardOptions(c, theme, qLang, wideOptions, tileMinHeight),
          if (_current.options.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _numberSeriesTypingMode = !_numberSeriesTypingMode;
                    _selectedId = null;
                    _typingCtrl.clear();
                  });
                },
                icon: Icon(
                  _numberSeriesTypingMode
                      ? Icons.grid_view_rounded
                      : Icons.keyboard_alt_outlined,
                  size: 17,
                ),
                label: Text(
                  _numberSeriesTypingMode
                      ? AppStrings.chooseFromOptions(uiLang)
                      : AppStrings.typeAnswerInstead(uiLang),
                ),
              ),
            ),
          ],
        ],
      );
    }

    // Visual tile options (Complete Pattern, Odd One Out, Rotate & Fold)
    if ((_current.mechanic == QuestionMechanic.completePattern ||
            _current.mechanic == QuestionMechanic.oddOneOut ||
            _current.mechanic == QuestionMechanic.rotateAndFold) &&
        _current.options.any((o) => o.visual != null)) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
        children: _current.options.map((opt) {
          final selected = _selectedId == opt.id;
          return Semantics(
            button: true,
            selected: selected,
            label: opt.localizedLabel(qLang),
            child: _VisualOptionTile(
              option: opt,
              selected: selected,
              onTap: () {
                SoundFxService.tapSelection(
                    soundEnabled: ref.read(appControllerProvider).soundEnabled);
                setState(() => _selectedId = opt.id);
              },
            ),
          );
        }).toList(),
      );
    }

    return _buildStandardOptions(c, theme, qLang, wideOptions, tileMinHeight);
  }

  Widget _buildStandardOptions(
    KnowColors c,
    ThemeData theme,
    String qLang,
    bool wideOptions,
    double tileMinHeight,
  ) {
    // Standard 2-4 option tiles
    return LayoutBuilder(
      builder: (_, box) {
        final cols = wideOptions ? 2 : 1;
        const gap = 10.0;
        final itemW = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: _current.options.asMap().entries.map((entry) {
            final optIdx = entry.key;
            final opt = entry.value;
            final selected = _selectedId == opt.id;
            final badge = String.fromCharCode(65 + optIdx);

            return SizedBox(
              width: itemW,
              child: Semantics(
                button: true,
                selected: selected,
                label: 'Option $badge: ${opt.localizedLabel(qLang)}',
                child: KnowInteractiveSurface(
                  borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                  color: selected ? c.primarySoft : c.surface,
                  hoverColor: c.surfaceSubtle,
                  border: Border.all(
                    color: selected ? c.primary : c.border,
                    width: selected ? 2.0 : 1.0,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: () {
                    SoundFxService.tapSelection(
                        soundEnabled:
                            ref.read(appControllerProvider).soundEnabled);
                    setState(() => _selectedId = opt.id);
                  },
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: tileMinHeight - 20),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? c.primary : c.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: selected ? Colors.white : c.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            opt.localizedLabel(qLang),
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (selected)
                          Icon(Icons.check_circle_rounded, color: c.primary),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _MechanicTipBanner extends StatelessWidget {
  final String mechanicLabel;
  final String tipText;
  final String gotItLabel;
  final String skipLabel;
  final VoidCallback onGotIt;
  final VoidCallback onSkipAll;

  const _MechanicTipBanner({
    required this.mechanicLabel,
    required this.tipText,
    required this.gotItLabel,
    required this.skipLabel,
    required this.onGotIt,
    required this.onSkipAll,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return KnowSurfaceCard(
      color: c.primarySoft,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates_rounded, size: 17, color: c.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  mechanicLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            tipText,
            style: theme.textTheme.bodyMedium?.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            runSpacing: 4,
            children: [
              TextButton(
                onPressed: onSkipAll,
                style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact),
                child: Text(skipLabel),
              ),
              FilledButton.tonal(
                onPressed: onGotIt,
                style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact),
                child: Text(gotItLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StimulusView extends StatefulWidget {
  final QuestionItem item;
  final String questionLang;
  final String uiLang;
  final bool isMemoryFlashing;
  final int memorySpotlightIdx;
  final bool soundEnabled;
  final QuestionOption? selectedOption;
  final String? typedNumberPreview;
  final VoidCallback onReplayMemory;

  const _StimulusView({
    required this.item,
    required this.questionLang,
    this.uiLang = 'en',
    required this.isMemoryFlashing,
    required this.memorySpotlightIdx,
    required this.soundEnabled,
    this.selectedOption,
    this.typedNumberPreview,
    required this.onReplayMemory,
  });

  @override
  State<_StimulusView> createState() => _StimulusViewState();
}

class _StimulusViewState extends State<_StimulusView> {
  int _quarterTurns = 0;

  @override
  void didUpdateWidget(covariant _StimulusView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.itemId != widget.item.itemId) {
      _quarterTurns = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final item = widget.item;
    final questionLang = widget.questionLang;
    final isMemoryFlashing = widget.isMemoryFlashing;
    final memorySpotlightIdx = widget.memorySpotlightIdx;
    final onReplayMemory = widget.onReplayMemory;
    final previewCell = widget.selectedOption?.visual;

    if (item.mechanic == QuestionMechanic.completePattern &&
        item.matrixCells != null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.2,
          ),
          itemCount: item.matrixCells!.length,
          itemBuilder: (_, idx) {
            final cell = item.matrixCells![idx];
            if (cell == null) {
              return Container(
                decoration: BoxDecoration(
                  color: previewCell != null ? c.primarySoft : c.lightMint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: previewCell != null ? c.primary : c.secondary,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: previewCell != null
                      ? ShapeCellCanvas(cell: previewCell, size: 22)
                      : Text(
                          '?',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: c.secondaryInk,
                          ),
                        ),
                ),
              );
            }
            return KnowSurfaceCard(
              padding: const EdgeInsets.all(6),
              child: Center(child: ShapeCellCanvas(cell: cell, size: 22)),
            );
          },
        ),
      );
    }

    if ((item.mechanic == QuestionMechanic.memoryFlash ||
            item.mechanic == QuestionMechanic.reverseOrder) &&
        item.memoryTokens != null) {
      final tokens = item.memoryTokens!;
      return KnowSurfaceCard(
        child: Column(
          children: [
            if (isMemoryFlashing) ...[
              Text(
                '${memorySpotlightIdx + 1} of ${tokens.length}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  key: ValueKey(memorySpotlightIdx),
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.primary, width: 2),
                  ),
                  child: Text(
                    tokens[memorySpotlightIdx],
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: c.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  tokens.length,
                  (i) => Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= memorySpotlightIdx ? c.primary : c.border,
                    ),
                  ),
                ),
              ),
            ] else
              TextButton.icon(
                onPressed: onReplayMemory,
                icon: const Icon(Icons.replay_rounded),
                label: Text(AppStrings.showSequenceAgain(widget.uiLang)),
              ),
          ],
        ),
      );
    }

    if (item.mechanic == QuestionMechanic.rotateAndFold &&
        item.stimulusVisual != null) {
      final sub = item.localizedSubPrompt(questionLang);
      final deg = ((_quarterTurns * 90) % 360 + 360) % 360;
      return KnowSurfaceCard(
        child: Column(
          children: [
            GestureDetector(
              onHorizontalDragEnd: (details) {
                final v = details.primaryVelocity ?? 0;
                if (v.abs() > 80) {
                  setState(() => _quarterTurns += v > 0 ? 1 : -1);
                }
              },
              child: Container(
                width: 104,
                height: 104,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.primary.withValues(alpha: 0.45)),
                ),
                child: AnimatedRotation(
                  turns: _quarterTurns / 4.0,
                  duration: const Duration(milliseconds: 180),
                  child: ShapeCellCanvas(cell: item.stimulusVisual!, size: 48),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.rotate_left_rounded, size: 16),
                  label: const Text('-90°'),
                  onPressed: () => setState(() => _quarterTurns--),
                ),
                Chip(
                  label: Text('$deg°',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: c.primary)),
                ),
                ActionChip(
                  avatar: const Icon(Icons.rotate_right_rounded, size: 16),
                  label: const Text('+90°'),
                  onPressed: () => setState(() => _quarterTurns++),
                ),
              ],
            ),
            if (sub != null) ...[
              const SizedBox(height: 10),
              Text(
                sub,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: c.textSecondary,
                    ),
              ),
            ],
          ],
        ),
      );
    }

    final sub = item.localizedSubPrompt(questionLang);
    if (sub != null) {
      String displaySub = sub;
      if (item.mechanic == QuestionMechanic.numberSeries && sub.endsWith('?')) {
        final preview = (widget.typedNumberPreview != null &&
                widget.typedNumberPreview!.isNotEmpty)
            ? widget.typedNumberPreview!
            : widget.selectedOption?.localizedLabel(questionLang);
        if (preview != null && preview.isNotEmpty) {
          displaySub = '${sub.substring(0, sub.length - 1)}$preview';
        }
      }
      return KnowSurfaceCard(
        child: Center(
          child: Text(
            displaySub,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: c.primary,
                  letterSpacing: 0.5,
                ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _VisualOptionTile extends StatelessWidget {
  final QuestionOption option;
  final bool selected;
  final VoidCallback onTap;

  const _VisualOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return KnowInteractiveSurface(
      onTap: onTap,
      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
      color: selected ? c.primarySoft : c.surface,
      hoverColor: c.surfaceSubtle,
      border: Border.all(
        color: selected ? c.primary : c.border,
        width: selected ? 2.2 : 1.0,
      ),
      child: Stack(
        children: [
          Center(
            child: option.visual != null
                ? ShapeCellCanvas(
                    cell: option.visual!,
                    size: option.visual!.count == 1 ? 34 : 22,
                  )
                : Text(option.label),
          ),
          if (selected)
            Positioned(
              top: 6,
              right: 6,
              child: Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: c.primary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Region E: Slide-up Feedback Panel (Section 9.3, Mockups 7 & 8):
/// - Correct: Pale lime (#EFFCA8) + check icon + "Great thinking!" + Lime CONTINUE
/// - Miss: Soft rose (#FFE3EC) with #7A1235 ink + cross icon + rotating positive-mindset line + TRY A SIMILAR ONE
class _FeedbackSheet extends StatelessWidget {
  final bool isCorrect;
  final QuestionItem item;
  final bool isLast;
  final int questionIndex;
  final int comboCount;
  final bool celebrationsEnabled;
  final String lang;
  final String questionLang;

  const _FeedbackSheet({
    required this.isCorrect,
    required this.item,
    required this.isLast,
    required this.questionIndex,
    required this.comboCount,
    required this.celebrationsEnabled,
    required this.lang,
    required this.questionLang,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final lossLines = AppStrings.wrongAnswerLines(lang);
    final headerText = isCorrect
        ? AppStrings.t(lang, 'Great thinking!', 'बहुत बढ़िया सोच!')
        : lossLines[questionIndex % lossLines.length];
    final xpBurst = isCorrect ? (comboCount >= 2 ? 20 : 15) : 0;

    return Container(
      decoration: BoxDecoration(
        color: isCorrect ? c.lightMint : c.dangerSoft,
        borderRadius: const BorderRadius.vertical(
            top: Radius.circular(BrandTokens.radiusXl)),
      ),
      child: Stack(
        children: [
          if (isCorrect && comboCount >= 3 && celebrationsEnabled)
            const Positioned.fill(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConfettiBurst(),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Semantics(
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isCorrect)
                          KnowAnimatedCheckmark(
                            size: 28,
                            color: c.secondaryInk,
                            showRing: true,
                            strokeWidth: 2.6,
                          )
                        else
                          KnowMicroShake(
                            child: Icon(
                              Icons.cancel_rounded,
                              color: c.danger,
                              size: 28,
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            headerText,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: isCorrect ? c.secondaryInk : c.danger,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (isCorrect)
                          KnowSpringPop(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: c.secondary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                comboCount >= 2
                                    ? '+$xpBurst XP · ${comboCount}x!'
                                    : '+$xpBurst XP',
                                style: TextStyle(
                                  color: c.secondaryInk,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.localizedExplanation(questionLang),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: isCorrect ? c.secondaryInk : c.danger,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (isCorrect)
                      KnowPrimaryButton(
                        label: isLast
                            ? AppStrings.seeResultsBtn(lang)
                            : AppStrings.continueBtn(lang),
                        backgroundColor: c.secondary,
                        foregroundColor: c.secondaryInk,
                        onPressed: () => Navigator.of(context).pop('next'),
                      )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isLast) ...[
                        KnowPrimaryButton(
                          label: AppStrings.trySimilar(lang),
                          backgroundColor: c.danger,
                          foregroundColor: Colors.white,
                          onPressed: () =>
                              Navigator.of(context).pop('similar'),
                        ),
                        const SizedBox(height: 8),
                      ],
                      TextButton(
                        onPressed: () => Navigator.of(context).pop('next'),
                        child: Text(
                          isLast
                              ? AppStrings.seeResultsBtn(lang)
                              : AppStrings.continueBtn(lang),
                          style: TextStyle(
                              color: c.danger, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
        ],
      ),
    );
  }
}

/// Win / Close / Learning-Round Summary Screen + Optional Ad Break (Sections 9.4, 10, 15.2).
class _SessionSummaryScreen extends ConsumerStatefulWidget {
  final String title;
  final int total;
  final int correct;
  final List<bool> outcomes;
  final List<QuestionItem> items;
  final List<QuestionItem> missedItems;
  final bool isFirstSessionEver;

  const _SessionSummaryScreen({
    required this.title,
    required this.total,
    required this.correct,
    required this.outcomes,
    this.items = const [],
    this.missedItems = const [],
    this.isFirstSessionEver = false,
  });

  @override
  ConsumerState<_SessionSummaryScreen> createState() =>
      _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends ConsumerState<_SessionSummaryScreen> {
  @override
  void initState() {
    super.initState();
    final pct =
        widget.total == 0 ? 0 : ((widget.correct / widget.total) * 100).round();
    if (pct >= 70) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        SoundFxService.playCelebration(
          soundEnabled: ref.read(appControllerProvider).soundEnabled,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final lang = state.interfaceLang;
    final pct =
        widget.total == 0 ? 0 : ((widget.correct / widget.total) * 100).round();
    final isWin = pct >= 70;
    final isClose = pct >= 50 && pct < 70;
    final isChild = state.ageBand.isChildOrUnknown;

    final winLines = AppStrings.winLines(lang);
    final closeLines = AppStrings.closeSessionLines(lang);
    final lossLines = AppStrings.learningRoundLines(lang);

    final String headline;
    final String message;
    if (isChild) {
      headline = AppStrings.summaryStarsEarned(lang);
      message = 'You explored new brain puzzles today. Great curiosity!';
    } else if (isWin) {
      headline = pct == 100
          ? AppStrings.summaryPerfectRound(lang)
          : AppStrings.summaryComplete(lang);
      message = pct == 100
          ? AppStrings.perfectSessionLine(lang)
          : winLines[state.sessionsCompleted % winLines.length];
    } else if (isClose) {
      headline = AppStrings.summarySoClose(lang);
      message = closeLines[state.sessionsCompleted % closeLines.length];
    } else {
      headline = AppStrings.summaryLearningRound(lang);
      message = lossLines[state.sessionsCompleted % lossLines.length];
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            if (isWin && state.celebrationEffectsEnabled)
              const Align(
                alignment: Alignment.topCenter,
                child: ConfettiBurst(),
              ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      KnowEntrance(
                        child: const KnowLogo(
                          size: 68,
                          variant: KnowLogoVariant.iconOnly,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        headline,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      KnowProgressRing(
                        progress: widget.total == 0
                            ? 0.0
                            : widget.correct / widget.total,
                        size: 112,
                        color: isWin ? c.secondary : c.primary,
                        center: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            KnowAnimatedCounter(
                              value: widget.correct,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              '/${widget.total}',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      KnowSpringPop(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            KnowAnimatedCounter(
                              value: state.streakDays,
                              prefix: '🔥 ',
                              suffix: '-day streak · ',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            KnowAnimatedCounter(
                              value: state.totalXp,
                              suffix: ' XP',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: c.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 16),
                      _buildSessionBreakdownCard(context, c, lang, pct),
                      const SizedBox(height: 16),
                      if (isWin && !isChild) ...[
                        KnowPrimaryButton(
                          label: AppStrings.tryHarder(lang),
                          backgroundColor: c.secondary,
                          foregroundColor: c.secondaryInk,
                          onPressed: state.tryEconomy.heartsRemaining > 0 &&
                                  !state.isChildDailyCapReached
                              ? () {
                                  final hardItems = ref
                                      .read(itemRepositoryProvider)
                                      .getItemsForField(
                                        field: state.weakestField,
                                        targetTier: 3,
                                        sessionSeed: DateTime.now()
                                            .millisecondsSinceEpoch,
                                        count: 5,
                                      );
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => QuestionCanvasScreen(
                                        items: hardItems,
                                        isBaseline: false,
                                        countsAsTry: false,
                                        sessionTitle:
                                            AppStrings.harderRoundTitle(lang),
                                        untimed: !state.effectiveTimedMode,
                                      ),
                                    ),
                                  );
                                }
                              : () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Refill a heart or try again later to start a harder round.',
                                      ),
                                    ),
                                  );
                                },
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (AdPolicyGuard.canAccessSocialFeatures(state.ageBand)) ...[
                        OutlinedButton.icon(
                          onPressed: () {
                            final seed = widget.items.isNotEmpty
                                ? ((widget.items.first.seed.abs() % 9000) +
                                    1000)
                                : (DateTime.now().millisecondsSinceEpoch %
                                        9000 +
                                    1000);
                            final normalizedScore =
                                ((widget.correct / widget.total.clamp(1, 99)) *
                                        7)
                                    .round()
                                    .clamp(0, 7);
                            final code = AppController.buildDuelCode(
                              seed: seed,
                              myScore: normalizedScore,
                            );
                            Clipboard.setData(ClipboardData(text: code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Beat My Score Duel Copied: $code (Share on Friends tab!)'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.bolt_rounded),
                          label: Text(AppStrings.beatMyScoreChallenge(lang)),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => showSuccessStory(
                            context,
                            state,
                            result: '${widget.correct}/${widget.total}',
                            activity: widget.title,
                          ),
                          icon: const Icon(Icons.ios_share_rounded),
                          label: Text(AppStrings.shareStreakCard(lang)),
                        ),
                        const SizedBox(height: 10),
                      ],
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          isWin
                              ? AppStrings.doneToday(lang)
                              : AppStrings.backToHomeBtn(lang),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionBreakdownCard(
    BuildContext context,
    KnowColors c,
    String lang,
    int pct,
  ) {
    final theme = Theme.of(context);
    final skillStats = <CognitiveField, ({int ok, int total})>{};
    final formats = <QuestionMechanic>{};
    final count = widget.items.length < widget.outcomes.length
        ? widget.items.length
        : widget.outcomes.length;
    for (var i = 0; i < count; i++) {
      final item = widget.items[i];
      final ok = widget.outcomes[i];
      formats.add(item.mechanic);
      final prev = skillStats[item.field];
      skillStats[item.field] = (
        ok: (prev?.ok ?? 0) + (ok ? 1 : 0),
        total: (prev?.total ?? 0) + 1,
      );
    }

    return KnowSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                AppStrings.practiceAccuracyLabel(lang),
                style: theme.textTheme.labelLarge,
              ),
              Chip(
                label: Text(
                  '$pct%',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: c.primary,
                  ),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (skillStats.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              AppStrings.skillsPracticedLabel(lang),
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in skillStats.entries)
                  Chip(
                    label: Text(
                      '${entry.key.localizedShortName(lang)} · ${entry.value.ok}/${entry.value.total}',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          if (formats.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              AppStrings.formatsCompletedLabel(lang),
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final mech in formats)
                  Chip(
                    label: Text(AppStrings.mechanicLabel(lang, mech.name)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            AppStrings.practiceDisclaimer(lang),
            style: theme.textTheme.bodySmall?.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
