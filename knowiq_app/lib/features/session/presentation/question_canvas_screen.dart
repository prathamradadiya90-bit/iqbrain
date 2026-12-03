import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sound_fx_service.dart';
import '../../../core/widgets/confetti_burst.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../../core/widgets/quo_companion.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../growth/presentation/success_story.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../cognitive_engine/domain/irt_engine.dart';
import '../../cognitive_engine/domain/question_item.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../onboarding/presentation/age_gate_screen.dart';
import 'widgets/shape_cell_canvas.dart';

/// Single DRY Question Canvas rendering all 6 mechanics across all 12 fields.
/// Supports desktop keyboard shortcuts (1-4 select, Enter submit), responsive grids,
/// and never shows ads during active questions or feedback.
class QuestionCanvasScreen extends ConsumerStatefulWidget {
  final List<QuestionItem> items;
  final bool isBaseline;
  final bool countsAsTry;
  final bool isDailyMystery;
  final bool isMistakeReview;
  final String sessionTitle;
  final bool untimed;
  final int initialQuestionIndex;
  final List<bool> initialOutcomes;
  final List<QuestionItem> initialMissedItems;

  const QuestionCanvasScreen({
    super.key,
    required this.items,
    required this.isBaseline,
    this.countsAsTry = true,
    this.isDailyMystery = false,
    this.isMistakeReview = false,
    required this.sessionTitle,
    this.untimed = true,
    this.initialQuestionIndex = 0,
    this.initialOutcomes = const [],
    this.initialMissedItems = const [],
  });

  @override
  ConsumerState<QuestionCanvasScreen> createState() =>
      _QuestionCanvasScreenState();
}

class _QuestionCanvasScreenState extends ConsumerState<QuestionCanvasScreen> {
  static const int _paceSeconds = 25;

  int _index = 0;
  String? _selectedId;
  bool _showHint = false;
  bool _isMemoryFlashing = false;
  bool _memoryRevealed = false;
  int _memorySpotlightIdx = 0;
  int _combo = 0;
  int _secondsLeft = _paceSeconds;
  bool _paceElapsed = false;
  bool _isSubmitting = false;
  Timer? _memoryTimer;
  Timer? _paceTimer;

  final Map<CognitiveField, List<ObservedResponse>> _resultsByField = {};
  final List<QuestionItem> _missedItems = [];
  final List<bool> _outcomeHistory = [];
  int _correctCount = 0;

  late final List<QuestionItem> _activeItems = widget.items.length > 12
      ? widget.items.take(12).toList()
      : widget.items;

  QuestionItem get _current => _activeItems[_index];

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
          _combo++;
        } else {
          _combo = 0;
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
    _isSubmitting = false;
    _showHint = false;
    _secondsLeft = _paceSeconds;
    _paceElapsed = false;
    final tokens = _current.memoryTokens;
    if (_current.mechanic == QuestionMechanic.memorySpan &&
        tokens != null &&
        tokens.isNotEmpty) {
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

  void _selectOptionByIndex(int idx) {
    if (!_memoryRevealed) return;
    if (idx >= 0 && idx < _current.options.length) {
      SoundFxService.tapSelection();
      setState(() => _selectedId = _current.options[idx].id);
    }
  }

  Future<void> _submitAnswer() async {
    if (_isSubmitting || _activeItems.isEmpty) return;
    final chosen = _selectedId;
    if (chosen == null) return;
    _isSubmitting = true;
    _paceTimer?.cancel();
    final item = _current;
    final isCorrect = chosen == item.correctId;
    final soundOn = ref.read(appControllerProvider).soundEnabled;

    unawaited(SoundFxService.playAnswerFeedback(
      isCorrect: isCorrect,
      soundEnabled: soundOn,
    ));

    _outcomeHistory.add(isCorrect);
    if (isCorrect) {
      _correctCount++;
      _combo++;
    } else {
      _combo = 0;
      _missedItems.add(item);
    }

    _resultsByField.putIfAbsent(item.field, () => []).add(
          ObservedResponse(
            irtA: item.irtA,
            irtB: item.irtB,
            isCorrect: isCorrect,
          ),
        );

    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _FeedbackSheet(
        isCorrect: isCorrect,
        item: item,
        isLast: _index == _activeItems.length - 1,
      ),
    );

    if (!mounted) return;
    if (_index < _activeItems.length - 1) {
      setState(() {
        _index++;
        _prepareCurrentItem();
      });
    } else {
      final controller = ref.read(appControllerProvider.notifier);
      controller.recordSessionCompletion(
        isBaseline: widget.isBaseline,
        countsAsTry: widget.countsAsTry,
        isDailyMystery: widget.isDailyMystery,
        mysteryOutcomes: widget.isDailyMystery ? _outcomeHistory : null,
        resultsByField: _resultsByField,
        missedItems: widget.isMistakeReview ? const [] : _missedItems,
        completedItems: _activeItems,
      );
      if (widget.isMistakeReview) {
        for (var i = 0; i < _activeItems.length; i++) {
          final solved = i < _outcomeHistory.length && _outcomeHistory[i];
          controller.resolveMistakeItem(
            _activeItems[i].parentBaseId,
            mastered: solved,
          );
        }
      }
      if (widget.isBaseline) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => StartingPointResultScreen(
              onStartFirstTask: () => Navigator.of(context).pop(),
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
              missedItems: List<QuestionItem>.from(_missedItems),
            ),
          ),
        );
      }
    }
  }

  void _reportQuestion() {
    showKnowDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report puzzle'),
        content: const Text(
          'Let us know if this puzzle looks confusing or broken.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(BrandTokens.neutralDismissLabel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Thanks! Report saved.'),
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
    if (_activeItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.sessionTitle)),
        body: Center(
          child: KnowSurfaceCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No items ready right now.',
                  style: theme.textTheme.titleMedium,
                ),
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
        const SingleActivator(LogicalKeyboardKey.digit1): () =>
            _selectOptionByIndex(0),
        const SingleActivator(LogicalKeyboardKey.digit2): () =>
            _selectOptionByIndex(1),
        const SingleActivator(LogicalKeyboardKey.digit3): () =>
            _selectOptionByIndex(2),
        const SingleActivator(LogicalKeyboardKey.digit4): () =>
            _selectOptionByIndex(3),
        const SingleActivator(LogicalKeyboardKey.enter): () {
          if (_selectedId != null) _submitAnswer();
        },
      },
      child: PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _savePausedIfApplicable();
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
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'Exit session',
                                  onPressed: () => Navigator.of(context).pop(),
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
                              const SizedBox(width: 10),
                              Text(
                                '${_index + 1}/${_activeItems.length}',
                                style: theme.textTheme.titleMedium,
                              ),
                              IconButton(
                                tooltip: 'Report puzzle',
                                onPressed: _reportQuestion,
                                icon: const Icon(Icons.flag_outlined, size: 22),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Chip(
                                label: Text(_current.field.title),
                                visualDensity: VisualDensity.compact,
                              ),
                              if (!widget.untimed)
                                Chip(
                                  backgroundColor:
                                      _paceElapsed ? c.amberSoft : c.emeraldSoft,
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
                              if (_combo >= 2)
                                Chip(
                                  backgroundColor: c.amberSoft,
                                  label: Text(
                                    '$_combo in a row!',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                          if (!widget.untimed) ...[
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: _secondsLeft / _paceSeconds,
                                minHeight: 4,
                                backgroundColor: c.border,
                                valueColor: AlwaysStoppedAnimation(
                                  _secondsLeft <= 6 ? c.amber : c.emerald,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(_current.prompt,
                              style: theme.textTheme.titleLarge),
                          const SizedBox(height: 12),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  _StimulusView(
                                    item: _current,
                                    isMemoryFlashing: _isMemoryFlashing,
                                    memorySpotlightIdx: _memorySpotlightIdx,
                                    soundEnabled: state.soundEnabled,
                                    onReplayMemory: () =>
                                        setState(() => _prepareCurrentItem()),
                                  ),
                                  if (_showHint) ...[
                                    const SizedBox(height: 12),
                                    KnowSurfaceCard(
                                      color: c.primarySoft,
                                      padding: const EdgeInsets.all(14),
                                      child: Row(
                                        children: [
                                          Icon(Icons.lightbulb_outline_rounded,
                                              color: c.primary),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              _current.hint,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                      color: c.textPrimary),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  if (!_memoryRevealed)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 20),
                                      child: Text(
                                        'Watch and remember...',
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                    )
                                  else if ((_current.mechanic ==
                                              QuestionMechanic.matrixGrid ||
                                          _current.mechanic ==
                                              QuestionMechanic.spatialRotate) &&
                                      _current.options
                                          .any((o) => o.visual != null))
                                    GridView.count(
                                      crossAxisCount: 2,
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 1.6,
                                      children: _current.options.map((opt) {
                                        final selected = _selectedId == opt.id;
                                        return _VisualOptionTile(
                                          option: opt,
                                          selected: selected,
                                          onTap: () {
                                            SoundFxService.tapSelection();
                                            setState(
                                                () => _selectedId = opt.id);
                                          },
                                        );
                                      }).toList(),
                                    )
                                  else
                                    LayoutBuilder(
                                      builder: (_, box) {
                                        final cols = wideOptions ? 2 : 1;
                                        const gap = 10.0;
                                        final itemW =
                                            (box.maxWidth - gap * (cols - 1)) /
                                                cols;
                                        return Wrap(
                                          spacing: gap,
                                          runSpacing: gap,
                                          children: _current.options
                                              .asMap()
                                              .entries
                                              .map((entry) {
                                            final optIdx = entry.key;
                                            final opt = entry.value;
                                            final selected =
                                                _selectedId == opt.id;
                                            final badge =
                                                String.fromCharCode(65 + optIdx);

                                            return SizedBox(
                                              width: itemW,
                                              child: KnowInteractiveSurface(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                color: selected
                                                    ? c.primarySoft
                                                    : c.surface,
                                                hoverColor: c.surfaceSubtle,
                                                border: Border.all(
                                                  color: selected
                                                      ? c.primary
                                                      : c.border,
                                                  width: selected ? 2.0 : 1.0,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 12,
                                                ),
                                                onTap: () {
                                                  SoundFxService.tapSelection();
                                                  setState(() =>
                                                      _selectedId = opt.id);
                                                },
                                                child: ConstrainedBox(
                                                  constraints: BoxConstraints(
                                                    minHeight:
                                                        tileMinHeight - 24,
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        width: 28,
                                                        height: 28,
                                                        alignment:
                                                            Alignment.center,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: selected
                                                              ? c.primary
                                                              : c.primarySoft,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        child: Text(
                                                          badge,
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            fontSize: 13,
                                                            color: selected
                                                                ? Colors.white
                                                                : c.primary,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Expanded(
                                                        child: opt.toneSteps !=
                                                                null
                                                            ? _ToneBars(
                                                                steps: opt
                                                                    .toneSteps!,
                                                                label:
                                                                    opt.label,
                                                              )
                                                            : Text(
                                                                opt.label,
                                                                style: theme
                                                                    .textTheme
                                                                    .titleMedium,
                                                              ),
                                                      ),
                                                      if (selected)
                                                        Icon(
                                                          Icons
                                                              .check_circle_rounded,
                                                          color: c.primary,
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => _showHint = !_showHint),
                              icon: const Icon(
                                  Icons.tips_and_updates_outlined,
                                  size: 18),
                              label: Text(_showHint ? 'Hide hint' : 'Hint'),
                            ),
                          ),
                          const SizedBox(height: 4),
                          KnowPrimaryButton(
                            label: 'Check',
                            onPressed:
                                _selectedId == null ? null : _submitAnswer,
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
}

class _StimulusView extends StatelessWidget {
  final QuestionItem item;
  final bool isMemoryFlashing;
  final int memorySpotlightIdx;
  final bool soundEnabled;
  final VoidCallback onReplayMemory;

  const _StimulusView({
    required this.item,
    required this.isMemoryFlashing,
    required this.memorySpotlightIdx,
    required this.soundEnabled,
    required this.onReplayMemory,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;

    if (item.mechanic == QuestionMechanic.matrixGrid &&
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
                  color: c.amberSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.amber, width: 1.8),
                ),
                child: Center(
                  child: Text(
                    '?',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: c.textPrimary,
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

    if (item.mechanic == QuestionMechanic.memorySpan &&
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
                label: const Text('Show again'),
              ),
          ],
        ),
      );
    }

    if (item.mechanic == QuestionMechanic.spatialRotate &&
        item.stimulusVisual != null) {
      return KnowSurfaceCard(
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.primary.withValues(alpha: 0.35)),
              ),
              child: ShapeCellCanvas(cell: item.stimulusVisual!, size: 46),
            ),
            if (item.subPrompt != null) ...[
              const SizedBox(height: 10),
              Text(
                item.subPrompt!,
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

    if (item.mechanic == QuestionMechanic.audioVisual &&
        item.audioContour != null) {
      return _AnimatedAudioContourCard(
        steps: item.audioContour!,
        soundEnabled: soundEnabled,
      );
    }

    if (item.subPrompt != null) {
      return KnowSurfaceCard(
        child: Center(
          child: Text(
            item.subPrompt!,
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

class _AnimatedAudioContourCard extends StatefulWidget {
  final List<int> steps;
  final bool soundEnabled;

  const _AnimatedAudioContourCard({
    required this.steps,
    required this.soundEnabled,
  });

  @override
  State<_AnimatedAudioContourCard> createState() =>
      _AnimatedAudioContourCardState();
}

class _AnimatedAudioContourCardState extends State<_AnimatedAudioContourCard> {
  int? _activeIdx;
  bool _playing = false;

  Future<void> _playWithBars() async {
    if (_playing) return;
    setState(() => _playing = true);
    unawaited(SoundFxService.playToneSequence(
      widget.steps,
      soundEnabled: widget.soundEnabled,
    ));
    for (var i = 0; i < widget.steps.length; i++) {
      if (!mounted) return;
      setState(() => _activeIdx = i);
      await Future<void>.delayed(const Duration(milliseconds: 280));
    }
    if (mounted) {
      setState(() {
        _activeIdx = null;
        _playing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return KnowSurfaceCard(
      child: Column(
        children: [
          _ToneBars(
            steps: widget.steps,
            label: 'Sound notes',
            activeIndex: _activeIdx,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _playWithBars,
            icon: Icon(
              _playing ? Icons.volume_up_rounded : Icons.graphic_eq_rounded,
            ),
            label: Text(
              _playing
                  ? 'Playing...'
                  : widget.soundEnabled
                      ? 'Play sounds'
                      : 'Show notes (muted)',
            ),
          ),
        ],
      ),
    );
  }
}

class _ToneBars extends StatelessWidget {
  final List<int> steps;
  final String label;
  final int? activeIndex;

  const _ToneBars({
    required this.steps,
    required this.label,
    this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(steps.length, (i) {
            final lvl = steps[i];
            final active = activeIndex == i;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: active ? 13 : 10,
              height: 8.0 + lvl * 6.5 + (active ? 4 : 0),
              margin: const EdgeInsets.only(left: 5),
              decoration: BoxDecoration(
                color: active ? c.amber : c.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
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
      borderRadius: BorderRadius.circular(14),
      color: selected ? c.primarySoft : c.surface,
      hoverColor: c.surfaceSubtle,
      border: Border.all(
        color: selected ? c.primary : c.border,
        width: selected ? 2.2 : 1.0,
      ),
      child: Center(
        child: option.visual != null
            ? ShapeCellCanvas(
                cell: option.visual!,
                size: option.visual!.count == 1 ? 34 : 22,
              )
            : Text(option.label),
      ),
    );
  }
}

class _FeedbackSheet extends StatelessWidget {
  final bool isCorrect;
  final QuestionItem item;
  final bool isLast;

  const _FeedbackSheet({
    required this.isCorrect,
    required this.item,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isCorrect)
                  KnowAnimatedCheckmark(
                    size: 28,
                    color: c.emerald,
                    showRing: true,
                    strokeWidth: 2.6,
                  )
                else
                  Icon(
                    Icons.lightbulb_circle_rounded,
                    color: c.primary,
                    size: 28,
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isCorrect ? 'Correct!' : 'Good try! Here is why:',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: isCorrect ? c.emerald : c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(item.explanation, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            KnowPrimaryButton(
              label: isLast ? 'See Results' : 'Next',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionSummaryScreen extends ConsumerWidget {
  final String title;
  final int total;
  final int correct;
  final List<bool> outcomes;
  final List<QuestionItem> missedItems;

  const _SessionSummaryScreen({
    required this.title,
    required this.total,
    required this.correct,
    required this.outcomes,
    this.missedItems = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final pct = total == 0 ? 0 : ((correct / total) * 100).round();
    final canOfferAd = AdPolicyGuard.canOfferRewardedAd(
      band: state.ageBand,
      economy: state.tryEconomy,
    );

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Align(
              alignment: Alignment.topCenter,
              child: ConfettiBurst(),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      KnowEntrance(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            QuoMascot(
                              mood: QuoMood.celebrate,
                              size: 76,
                              accessory: state.selectedQuoAccessory,
                            ),
                            const SizedBox(height: 10),
                            KnowAnimatedCheckmark(
                              size: 32,
                              color: c.emerald,
                              showRing: true,
                              strokeWidth: 2.6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (state.recentTierUps.isNotEmpty) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: state.recentTierUps
                              .map(
                                (u) => Chip(
                                  avatar: Icon(Icons.trending_up_rounded,
                                      size: 16, color: c.emerald),
                                  backgroundColor: c.emeraldSoft,
                                  label: Text('Level Up: $u'),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        pct >= 60 ? 'Great job!' : 'Nice thinking!',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$correct of $total right ($pct%)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: outcomes
                            .map(
                              (ok) => Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: ok ? c.emerald : c.amber,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      KnowSurfaceCard(
                        child: Text(
                          'Streak: ${state.streakDays} ${state.streakDays == 1 ? 'day' : 'days'} · ${state.totalXp} XP total',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AiBrainCoachScreen(
                                initialTopic: title,
                                focusItem: missedItems.isNotEmpty
                                    ? missedItems.first
                                    : null,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.psychology_alt_outlined),
                        label: Text(missedItems.isNotEmpty
                            ? 'Explain Missed Puzzle with Coach'
                            : 'Review with AI Brain Coach'),
                      ),
                      if (!state.dailyMysteryCompleted &&
                          title != 'Daily Mystery') ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            final mysteryItems = ref
                                .read(itemRepositoryProvider)
                                .buildDailyMystery(DateTime.now());
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => QuestionCanvasScreen(
                                  items: mysteryItems,
                                  isBaseline: false,
                                  countsAsTry: false,
                                  isDailyMystery: true,
                                  sessionTitle: 'Daily Mystery',
                                  untimed: !state.effectiveTimedMode,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.extension_rounded),
                          label: const Text('Play Daily Mystery (4 riddles)'),
                        ),
                      ],
                      if (AdPolicyGuard.canAccessSocialFeatures(state.ageBand)) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => showSuccessStory(
                            context,
                            state,
                            result: '$correct of $total right',
                            activity: title,
                          ),
                          icon: const Icon(Icons.ios_share_rounded),
                          label: const Text('Share Achievement Card'),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (canOfferAd && state.tryEconomy.totalRemaining == 0) ...[
                        OutlinedButton.icon(
                          onPressed: () async {
                            final ok = await ref
                                .read(appControllerProvider.notifier)
                                .claimRewardedExtraTry();
                            if (context.mounted && ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('+1 extra game unlocked!'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.ondemand_video_rounded),
                          label: const Text('Watch short ad for +1 game'),
                        ),
                        const SizedBox(height: 10),
                      ],
                      KnowPrimaryButton(
                        label: 'Back to Home',
                        onPressed: () => Navigator.of(context).pop(),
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
}
