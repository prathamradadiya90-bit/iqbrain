import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/chapter_era_background.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../cognitive_engine/domain/curriculum_catalog.dart';
import '../../gamification/presentation/mystery_chest_dialog.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../onboarding/presentation/age_gate_screen.dart';
import '../../onboarding/presentation/interactive_tutorial_screen.dart';
import '../../puzzles/domain/tactile_puzzle_engine.dart';
import '../../puzzles/presentation/tactile_puzzle_board.dart';
import '../../session/presentation/question_canvas_screen.dart';
import '../../session/presentation/sound_test_screen.dart';
import '../../train/presentation/train_screen.dart';
import 'chapter_path_painter.dart';
import 'home_sidebar_drawer.dart';

/// KnowIQ? Home Dashboard:
/// - Atmospheric animated 10-Chapter era backgrounds (Jungle -> Ancient -> School -> College -> Hospital -> Modern -> Cyber -> Ocean -> Mountain -> Cosmic)
/// - 10 Chapters × 10 Units × 10 Tasks × 10 Questions winding competition path
/// - Live 5-Heart balance (-1 mistake, +1/5h & +1/5 tasks) & strict 3-Test/24h cycle guard
/// - Quick White/Dark mode switch & Ask-a-Question launcher
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int? _selectedChapter;
  int? _selectedUnit;
  bool _showAllHomeCards = false;
  late final ScrollController _scrollCtrl;
  final ValueNotifier<double> _scrollPx = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    _scrollCtrl = ScrollController()
      ..addListener(() {
        if (_scrollCtrl.hasClients) _scrollPx.value = _scrollCtrl.offset;
      });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _scrollPx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final now = DateTime.now();
    final theme = Theme.of(context);
    final economy = state.tryEconomy;
    final lang = state.interfaceLang;

    // Derive unlocked position in the progressive 10-chapter variable curriculum
    final pos =
        CurriculumCatalog.progressPositionForSessions(state.sessionsCompleted);
    final unlockedChapter = pos.chapterIndex;
    final unlockedUnitInCurrent = pos.unitIndex;

    final activeChapterIdx = _selectedChapter ?? unlockedChapter;
    final activeUnitIdx = _selectedUnit ??
        (activeChapterIdx == unlockedChapter ? unlockedUnitInCurrent : 1);
    final chapter = CurriculumCatalog.chapterAt(activeChapterIdx);
    final units = CurriculumCatalog.unitsForChapter(activeChapterIdx);
    final activeUnit = units[(activeUnitIdx - 1).clamp(0, units.length - 1)];

    final maxUnlockedUnitForActiveChapter = activeChapterIdx < unlockedChapter
        ? CurriculumCatalog.unitCountForChapter(activeChapterIdx)
        : (activeChapterIdx > unlockedChapter ? 0 : unlockedUnitInCurrent);
    final isLockedPreview = activeChapterIdx > unlockedChapter ||
        activeUnitIdx > maxUnlockedUnitForActiveChapter;
    final subThemeLabel = CurriculumCatalog.unitSubThemeLabel(activeUnitIdx);
    final unitAccent = CurriculumCatalog.unitAccent(chapter, activeUnitIdx);

    final testsLeft24h = economy.testsRemainingIn24Hours(now);
    final hasHearts = economy.heartsRemaining > 0;
    final canOfferRewarded = AdPolicyGuard.canOfferRewardedAd(
      band: state.ageBand,
      economy: economy,
    );

    Future<void> triggerRewardedHeartRefill() async {
      if (AdPolicyGuard.requiresParentGateForAd(state.ageBand)) {
        final ok = await ParentalGateDialog.verify(
          context,
          purpose: 'watch a child-safe contextual ad for 1 heart refill',
        );
        if (!ok) return;
      }
      final unlocked = await ctrl.claimRewardedHeartRefill();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            unlocked
                ? '+1 Heart refilled!'
                : 'Ad unavailable right now. +1 heart refills automatically every 5h.',
          ),
        ),
      );
    }

    void openInteractivePuzzles({TactilePuzzleFamily? initialFamily}) {
      if (state.isChildDailyCapReached) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Daily screen-time limit (${state.childDailyCapMinutes} min) reached for ${state.childName}. Great job resting your brain today!',
            ),
          ),
        );
        return;
      }
      Navigator.of(context).push(
        KnowPageRoute(
          builder: (_) => TactilePuzzleStudioScreen(
            initialFamily: initialFamily ?? TactilePuzzleFamily.slidingTile,
            difficulty: activeChapterIdx >= 5 ? 3 : (activeChapterIdx >= 2 ? 2 : 1),
            soundEnabled: state.soundEnabled,
            celebrationsEnabled: state.celebrationEffectsEnabled,
            onSolved: (spec) => ctrl.recordInteractivePuzzleSolved(spec),
          ),
        ),
      );
    }

    void showRefillHeartsSheet() {
      final dur = economy.timeUntilNextHeart(now);
      final mins = dur?.inMinutes ?? 300;
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.danger.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.favorite_rounded, color: c.danger),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Out of Hearts', style: theme.textTheme.titleLarge),
                        Text(
                          'Next +1 heart in ${mins ~/ 60}h ${mins % 60}m (auto-refills every 5h).',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (canOfferRewarded) ...[
                KnowPrimaryButton(
                  label: 'Refill +1 Heart (Opt-in Ad)',
                  icon: Icons.play_circle_outline_rounded,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    triggerRewardedHeartRefill();
                  },
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  openInteractivePuzzles();
                },
                icon: const Icon(Icons.extension_rounded, size: 18),
                label: const Text('Practice Free Tactile Puzzles'),
              ),
            ],
          ),
        ),
      );
    }

    void showHeartsOrLimitSnack() {
      if (state.isChildDailyCapReached) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Daily screen-time limit (${state.childDailyCapMinutes} min) reached for ${state.childName}. Great job resting your brain today!',
            ),
          ),
        );
      } else if (!hasHearts) {
        showRefillHeartsSheet();
      } else if (testsLeft24h <= 0) {
        final dur = economy.timeUntilNextTestSlot(now);
        final mins = dur?.inMinutes ?? 1440;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Daily 24h limit reached (3/3 tests completed). Next test unlocks in ${mins ~/ 60}h ${mins % 60}m.',
            ),
          ),
        );
      }
    }

    void launchTask(CurriculumTaskSpec task) {
      if (state.isChildDailyCapReached || !economy.canStartSession) {
        showHeartsOrLimitSnack();
        return;
      }
      if (state.pausedWorkout != null) {
        ctrl.clearPausedWorkout();
      }
      final seed = SeededRng.hashSeed(
        '${task.id}_${now.year}-${now.month}-${now.day}_${economy.testsUsedIn24Hours(now)}',
      );
      final rawItems = task.isMegaTask
          ? ref.read(itemRepositoryProvider).buildMegaTask(
                unitIndex: task.globalTaskIndex,
                sessionSeed: seed,
                targetCount: task.questionCount,
              )
          : ref.read(itemRepositoryProvider).buildDailyWorkout(
                todayFields: [
                  task.field,
                  CognitiveField.values[
                      (task.field.index + 1) % CognitiveField.values.length],
                ],
                fieldTiers: state.fieldTiers,
                exposureHistory: state.exposureHistory,
                now: now,
                sessionSeed: seed,
                fieldElos: state.fieldElos,
                sessionsCompleted: state.sessionsCompleted,
                targetCount: task.questionCount,
              );
      // Variable 7–18 questions per task based on chapter/unit/task spec
      final targetQ = task.questionCount;
      final sizedItems =
          rawItems.length >= targetQ ? rawItems.take(targetQ).toList() : rawItems;

      Navigator.of(context).push(
        KnowPageRoute(
          builder: (_) => QuestionCanvasScreen(
            items: sizedItems,
            isBaseline: false,
            advancesPath: !isLockedPreview &&
                task.globalTaskIndex == state.sessionsCompleted + 1,
            sessionTitle: 'Ch.${task.chapterIndex} U.${task.unitIndex} · ${task.competitionName}',
            untimed: !state.effectiveTimedMode,
          ),
        ),
      );
    }

    void launchDailyWorkout() {
      if (state.isChildDailyCapReached) {
        showHeartsOrLimitSnack();
        return;
      }
      final paused = state.pausedWorkout;
      if (paused != null && paused.items.isNotEmpty) {
        if (paused.countsAsTry && (!hasHearts || testsLeft24h <= 0)) {
          showHeartsOrLimitSnack();
          return;
        }
        Navigator.of(context).push(
          KnowPageRoute(
            builder: (_) => QuestionCanvasScreen(
              items: paused.items,
              isBaseline: false,
              countsAsTry: paused.countsAsTry,
              advancesPath: paused.advancesPath,
              sessionTitle: paused.title,
              untimed: paused.untimed,
              initialQuestionIndex: paused.questionIndex,
              initialOutcomes: paused.outcomes,
              initialMissedItems: paused.missedItems,
            ),
          ),
        );
        return;
      }
      final nextTaskIdx =
          (pos.taskIndexInUnit - 1).clamp(0, activeUnit.tasks.length - 1);
      launchTask(activeUnit.tasks[nextTaskIdx]);
    }

    void launchDailyPuzzle() {
      if (state.isChildDailyCapReached) {
        showHeartsOrLimitSnack();
        return;
      }
      final items = ref.read(itemRepositoryProvider).buildDailyMystery(now);
      Navigator.of(context).push(
        KnowPageRoute(
          builder: (_) => QuestionCanvasScreen(
            items: items,
            isBaseline: false,
            countsAsTry: false,
            isDailyMystery: true,
            sessionTitle: 'Daily KnowIQ Puzzle',
            untimed: !state.effectiveTimedMode,
          ),
        ),
      );
    }

    void launchMistakesReview() {
      if (state.isChildDailyCapReached) {
        showHeartsOrLimitSnack();
        return;
      }
      final missedOrig =
          state.sortedMistakesByDue(now).take(5).map((m) => m.item).toList();
      if (missedOrig.isEmpty) {
        Navigator.of(context).push(
          KnowPageRoute(builder: (_) => const TrainScreen()),
        );
        return;
      }
      final pairs = ref.read(itemRepositoryProvider).buildEquivalentMistakeReview(
            missedOrig,
            sessionSeed: DateTime.now().millisecondsSinceEpoch,
          );
      Navigator.of(context).push(
        KnowPageRoute(
          builder: (_) => QuestionCanvasScreen(
            items: [for (final p in pairs) p.reviewItem],
            mistakeSourceParentIds: [
              for (final p in pairs) p.sourceParentBaseId,
            ],
            isBaseline: false,
            countsAsTry: false,
            isMistakeReview: true,
            sessionTitle: 'Mistakes review',
            untimed: true,
          ),
        ),
      );
    }

    final unreadCount = state.notifications.where((n) => n.unread).length;

    // 1. Minimalist Sticky HUD: XP, Streak, Hearts, Notifications
    Widget hudPill({
      required Widget child,
      Color? bg,
      Gradient? gradient,
      Color? borderColor,
      EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 10),
    }) {
      return Container(
        height: 34,
        padding: padding,
        decoration: BoxDecoration(
          color: gradient == null ? (bg ?? c.surface.withValues(alpha: 0.92)) : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(999),
          border: gradient == null
              ? Border.all(color: borderColor ?? c.borderStrong)
              : null,
        ),
        child: Center(widthFactor: 1, child: child),
      );
    }

    Widget hudIconBtn({
      required String tooltip,
      required VoidCallback onTap,
      required Widget icon,
    }) {
      return SizedBox(
        width: 34,
        height: 34,
        child: KnowInteractiveSurface(
          tooltip: tooltip,
          onTap: onTap,
          color: c.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: c.borderStrong),
          child: Center(child: icon),
        ),
      );
    }

    final topStatus = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        hudIconBtn(
          tooltip: 'Open Menu',
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
          icon: Icon(Icons.menu_rounded, size: 19, color: c.textPrimary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              hudPill(
                gradient: LinearGradient(
                  colors: [c.secondary, c.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded,
                        size: 15, color: Color(0xFF1E0B5C)),
                    const SizedBox(width: 2),
                    Text(
                      '${state.totalXp} XP',
                      style: const TextStyle(
                        color: Color(0xFF1E0B5C),
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              hudPill(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department_rounded,
                        size: 15, color: c.amber),
                    const SizedBox(width: 3),
                    Text(
                      '${state.streakDays}d',
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 34,
                child: KnowInteractiveSurface(
                  onTap: showHeartsOrLimitSnack,
                  color: c.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: hasHearts
                        ? c.danger.withValues(alpha: 0.45)
                        : c.danger,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite_rounded, size: 15, color: c.danger),
                      const SizedBox(width: 3),
                      Text(
                        '${economy.heartsRemaining}/${TryEconomyState.maxHearts}',
                        style: TextStyle(
                          color: c.danger,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            hudIconBtn(
              tooltip: 'Notifications',
              onTap: () => Navigator.of(context).push(
                KnowPageRoute(
                    builder: (_) => const NotificationsCenterScreen()),
              ),
              icon: Icon(
                unreadCount > 0
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_outlined,
                size: 18,
                color: c.textPrimary,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                top: -3,
                right: -3,
                child: IgnorePointer(
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.danger,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: c.surface, width: 1.5),
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 6),
        hudIconBtn(
          tooltip: 'How KnowIQ Works (60s Tour)',
          onTap: () => Navigator.of(context).push(
            KnowPageRoute(builder: (_) => const InteractiveTutorialScreen()),
          ),
          icon: Icon(Icons.help_outline_rounded,
              size: 18, color: c.textPrimary),
        ),
      ],
    );

    void openChapterUnitDrawer() {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModal) {
            final modalUnits = CurriculumCatalog.unitsForChapter(
              _selectedChapter ?? activeChapterIdx,
            );
            final selCh = _selectedChapter ?? activeChapterIdx;
            final selUn = _selectedUnit ?? activeUnitIdx;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.65,
              maxChildSize: 0.9,
              builder: (_, sc) => ListView(
                controller: sc,
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      KnowFloatingPulse(
                        child: ClipOval(
                          child: Image.asset(
                            BrandTokens.heroMascotAsset,
                            width: 44,
                            height: 44,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const KnowLogo(size: 36, variant: KnowLogoVariant.iconOnly),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Select Chapter & Unit',
                                style: theme.textTheme.titleLarge),
                            Text('10 Chapters · ${CurriculumCatalog.totalStandardTasks} Tasks · KnowIQ? Mastery Path',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: c.textSecondary,
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final ch in CurriculumCatalog.chapters)
                        ChoiceChip(
                          avatar: Icon(
                            ch.chapterIndex > unlockedChapter
                                ? Icons.lock_outline_rounded
                                : ch.badgeIcon,
                            size: 16,
                          ),
                          label: Text(
                            ch.chapterIndex > unlockedChapter
                                ? 'Ch.${ch.chapterIndex} ${ch.title} (Preview)'
                                : 'Ch.${ch.chapterIndex} ${ch.title}',
                          ),
                          selected: ch.chapterIndex == selCh,
                          onSelected: (_) {
                            setState(() {
                              _selectedChapter = ch.chapterIndex;
                              _selectedUnit = 1;
                            });
                            setModal(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Units (${modalUnits.length} Sub-Themes)', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final u in modalUnits) ...[
                        () {
                          final lockedUnit = selCh > unlockedChapter ||
                              (selCh == unlockedChapter &&
                                  u.unitIndex > unlockedUnitInCurrent);
                          return ChoiceChip(
                            avatar: lockedUnit
                                ? const Icon(Icons.lock_outline_rounded, size: 15)
                                : null,
                            label: Text(u.title),
                            selected: u.unitIndex == selUn,
                            onSelected: (_) {
                              setState(() => _selectedUnit = u.unitIndex);
                              Navigator.of(ctx).pop();
                            },
                          );
                        }(),
                      ],
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    final pausedSnapshot = state.pausedWorkout;
    final hasPaused = state.pausedSessionTitle != null &&
        pausedSnapshot != null &&
        pausedSnapshot.items.isNotEmpty;
    final canResumePaused = hasPaused &&
        !state.isChildDailyCapReached &&
        (!pausedSnapshot.countsAsTry || (hasHearts && testsLeft24h > 0));
    final canStartOrResume =
        !state.isChildDailyCapReached && (canResumePaused || economy.canStartSession);
    final nextTaskNumber =
        pos.taskIndexInUnit.clamp(1, activeUnit.tasks.length);

    // 2. Single Combined Quest Header (Chapter/Unit switcher + Single Primary CTA)
    final unitBanner = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [unitAccent, const Color(0xFF1E0B5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: openChapterUnitDrawer,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Stack(
                    children: [
                      KnowFloatingPulse(
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.22),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.45),
                              width: 1.5,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              BrandTokens.heroMascotAsset,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                chapter.badgeIcon,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: unitAccent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Icon(chapter.badgeIcon,
                              color: Colors.white, size: 11),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHAPTER ${chapter.chapterIndex}: ${chapter.title.toUpperCase()}',
                        style: const TextStyle(
                          color: Color(0xFFEAE4FF),
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        activeUnit.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        isLockedPreview
                            ? '🔒 Theme Preview · $subThemeLabel'
                            : '✨ $subThemeLabel · ${chapter.eraLabel}',
                        style: const TextStyle(
                          color: Color(0xFFDCD3FF),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.tr(lang, 'Switch'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (isLockedPreview) ...[
            KnowPrimaryButton(
              label: 'GO TO CURRENT (CH.$unlockedChapter · UNIT $unlockedUnitInCurrent)',
              backgroundColor: c.secondary,
              foregroundColor: c.secondaryInk,
              onPressed: () => setState(() {
                _selectedChapter = unlockedChapter;
                _selectedUnit = unlockedUnitInCurrent;
              }),
            ),
          ] else ...[
            KnowPrimaryButton(
              label: canResumePaused
                  ? 'RESUME NOW'
                  : (economy.canStartSession
                      ? 'START $nextTaskNumber · UNIT $activeUnitIdx'
                      : (!hasHearts ? 'REFILL HEARTS' : '24H LIMIT (3/3 DONE)')),
              backgroundColor: c.secondary,
              foregroundColor: c.secondaryInk,
              onPressed: canStartOrResume
                  ? launchDailyWorkout
                  : showHeartsOrLimitSnack,
            ),
          ],
        ],
      ),
    );

    final streakWidgetCard = KnowStreakWidgetCard(
      streakDays: state.streakDays,
      totalXp: state.totalXp,
      isPinned: state.widgetPromptShown,
      onTogglePin: () async {
        final pinned = await ctrl.requestPinHomeWidget();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              pinned
                  ? 'Home-screen widget pin prompt opened!'
                  : 'Long-press your home screen to add KnowIQ? Daily Streak widget.',
            ),
          ),
        );
      },
      onQuickStart: canStartOrResume
          ? launchDailyWorkout
          : showHeartsOrLimitSnack,
    );

    final pathNodes = _ChapterUnitPath(
      unit: activeUnit,
      chapter: chapter,
      sessionsCompleted: state.sessionsCompleted,
      dailyMysteryCompleted: state.dailyMysteryCompleted,
      mistakesCount: state.mistakesQueue.length,
      canStart: !isLockedPreview && canStartOrResume,
      isLockedPreview: isLockedPreview,
      onLaunchTask: launchTask,
      onDailyPuzzle: launchDailyPuzzle,
      onMistakesReview: launchMistakesReview,
      onLockedTap: () {
        if (isLockedPreview) {
          showModalBottomSheet<void>(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (ctx) => Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.lock_outline_rounded,
                            color: c.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Challenge Locked',
                                style: theme.textTheme.titleLarge),
                            Text(
                              'Ch.$activeChapterIdx · Unit $activeUnitIdx (${chapter.title})',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Complete Ch.$unlockedChapter · Unit $unlockedUnitInCurrent tasks sequentially to unlock this destination.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  KnowAnimatedProgressBar(
                    value: ((state.sessionsCompleted % 10) / 10).clamp(0.05, 1.0),
                    height: 8,
                    color: chapter.accentColor,
                  ),
                  const SizedBox(height: 16),
                  KnowPrimaryButton(
                    label: 'Jump to Current Unit',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        _selectedChapter = unlockedChapter;
                        _selectedUnit = unlockedUnitInCurrent;
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        } else {
          showHeartsOrLimitSnack();
        }
      },
    );

    // 5. Week Ring & Hearts + 24h Limit Card
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final weekRingCard = KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.tr(lang, 'This week'),
                  style: theme.textTheme.titleMedium),
              Text(
                '${state.weeklyActiveDays}/7 days${state.earnedWeeklyRingBadge ? " · Badge!" : ""}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: state.earnedWeeklyRingBadge
                      ? c.emerald
                      : c.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        state.weekCompletion[i] ? c.secondary : c.surfaceSubtle,
                    border: Border.all(
                      color: state.weekCompletion[i] ? c.secondary : c.border,
                    ),
                  ),
                  child: Text(
                    dayLetters[i],
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: state.weekCompletion[i]
                          ? c.secondaryInk
                          : c.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    final triesCard = KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppStrings.tr(lang, 'Hearts & 24h Tests'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$testsLeft24h/${TryEconomyState.maxTestsPer24Hours} tests left',
                style: TextStyle(
                  color: c.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < TryEconomyState.maxHearts; i++) ...[
                Icon(
                  i < economy.heartsRemaining
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 20,
                  color: i < economy.heartsRemaining ? c.danger : c.locked,
                ),
                const SizedBox(width: 4),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${economy.heartsRemaining}/${TryEconomyState.maxHearts} hearts',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (!hasHearts && canOfferRewarded) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: triggerRewardedHeartRefill,
              icon: const Icon(Icons.favorite_border_rounded),
              label: const Text('Refill +1 Heart (Opt-in Ad)'),
            ),
          ],
        ],
      ),
    );

    final midnightNext = DateTime(now.year, now.month, now.day + 1);
    final resetDiff = midnightNext.difference(now);
    final resetLabel =
        'Refreshes in ${resetDiff.inHours}h ${resetDiff.inMinutes % 60}m';

    final dailyQuests = state.effectiveDailyQuests;
    final doneQuestsCount = dailyQuests.where((q) => q.done).length;
    final dailyQuestsCard = KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 18, color: c.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.tr(lang, 'Daily Quests'),
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      resetLabel,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: c.textSecondary, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: state.dailyChestClaimed
                      ? c.emeraldSoft
                      : (state.canClaimDailyChest
                          ? c.secondary
                          : c.primarySoft),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  state.dailyChestClaimed
                      ? 'Chest Claimed ✓'
                      : (state.canClaimDailyChest
                          ? 'Chest Ready!'
                          : '$doneQuestsCount/3'),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: state.dailyChestClaimed
                        ? c.emerald
                        : (state.canClaimDailyChest
                            ? c.secondaryInk
                            : c.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < dailyQuests.length; i++) ...[
            Builder(builder: (_) {
              final q = dailyQuests[i];
              void runQuestAction() {
                switch (q.template.actionRoute) {
                  case 'sound':
                    if (state.isChildDailyCapReached) {
                      showHeartsOrLimitSnack();
                      return;
                    }
                    Navigator.of(context).push(
                      KnowPageRoute(builder: (_) => const SoundTestScreen()),
                    );
                    break;
                  case 'puzzle':
                    final fam = TactilePuzzleFamily.values
                        .where((f) => f.name == q.template.puzzleFamily)
                        .firstOrNull;
                    openInteractivePuzzles(initialFamily: fam);
                    break;
                  case 'revision':
                    launchMistakesReview();
                    break;
                  case 'mystery':
                    launchDailyPuzzle();
                    break;
                  default:
                    if (!canStartOrResume) {
                      showHeartsOrLimitSnack();
                      return;
                    }
                    launchDailyWorkout();
                }
              }

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: q.done ? null : runQuestAction,
                child: Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 4 : 10, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              q.template.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight:
                                    q.done ? FontWeight.w700 : FontWeight.w600,
                                color: q.done ? c.emerald : c.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (!q.done)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: c.primarySoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Go · ${q.current}/${q.template.target}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: c.primary,
                                ),
                              ),
                            )
                          else
                            Text(
                              '✓ +${q.template.bonusXp} XP',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: c.emerald,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      KnowAnimatedProgressBar(
                        value: q.ratio,
                        height: 6,
                        backgroundColor: c.surfaceSubtle,
                        color: q.done ? c.emerald : c.primary,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: openInteractivePuzzles,
            icon: const Icon(Icons.extension_rounded, size: 17),
            label: const Text('Interactive Tactile Puzzle Studio'),
          ),
          if (state.canClaimDailyChest) ...[
            const SizedBox(height: 12),
            KnowPrimaryButton(
              label: 'Open Mystery Chest',
              icon: Icons.card_giftcard_rounded,
              onPressed: () {
                final reward = ctrl.claimDailyQuestChest();
                if (reward == null) return;
                showKnowDialog<void>(
                  context: context,
                  builder: (_) => MysteryChestDialog(
                    bonusXp: reward.bonusXp,
                    bonusHearts: reward.bonusHearts,
                    bonusFreezes: reward.bonusFreezes,
                    bonusHints: reward.bonusHints,
                    resetLabel: resetLabel,
                    accentColor: chapter.accentColor,
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );

    final soundSuiteCard = KnowSurfaceCard(
      onTap: () => Navigator.of(context).push(
        KnowPageRoute(builder: (_) => const SoundTestScreen()),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [chapter.accentColor, c.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.graphic_eq_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.tr(lang, 'Acoustic & Sound IQ Suite'),
                    style: theme.textTheme.titleMedium),
                Text(
                  'Harmonic pitch memory, rhythm deduction & motif comparison.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Icon(Icons.play_circle_outline_rounded, color: c.primary),
        ],
      ),
    );

    // 6. Mistakes Review & Suggested Skill
    final weakest = state.weakestField;
    final focusCard = KnowSurfaceCard(
      onTap: state.mistakesQueue.isNotEmpty
          ? launchMistakesReview
          : () => Navigator.of(context).push(
                KnowPageRoute(builder: (_) => const TrainScreen()),
              ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: state.mistakesQueue.isNotEmpty ? c.errorSoft : c.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              state.mistakesQueue.isNotEmpty
                  ? Icons.refresh_rounded
                  : weakest.icon,
              color: state.mistakesQueue.isNotEmpty ? c.danger : c.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.mistakesQueue.isNotEmpty
                      ? 'Mistakes review (${state.mistakesQueue.length})'
                      : 'Suggested: ${weakest.localizedShortName(lang)}',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  state.mistakesQueue.isNotEmpty
                      ? 'Practise the puzzles you missed to make them stick.'
                      : '${weakest.localizedShortName(lang)} has the most room to grow.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.textSecondary),
        ],
      ),
    );

    final starterCard =
        (!state.hasCompletedBaseline && !state.ageBand.isChildOrUnknown)
            ? KnowSurfaceCard(
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(
                    builder: (_) => const BaselineIntroAndResultScreen(),
                  ),
                ),
                color: c.primarySoft,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.explore_outlined, color: c.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Take the 18-question Starter Check for your KnowIQ practice snapshot',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: c.primary),
                  ],
                ),
              )
            : null;

    final showFirstTimeGuide =
        !state.hasDismissedFirstTimeGuide && state.sessionsCompleted < 2;
    final firstTimeGuideCard = showFirstTimeGuide
        ? _FirstTimeGuideCard(
            userName: state.userName,
            hasCompletedFirstTask: state.sessionsCompleted >= 1,
            hasCustomEmojiAvatar: state.avatarConfig.emojiRecipe != null,
            onStartFirstTask: canStartOrResume
                ? launchDailyWorkout
                : showHeartsOrLimitSnack,
            onOpenTour: () => Navigator.of(context).push(
              KnowPageRoute(
                builder: (_) => const InteractiveTutorialScreen(),
              ),
            ),
            onOpenAvatar: () => Navigator.of(context).push(
              KnowPageRoute(builder: (_) => const IdentityEditorScreen()),
            ),
            onDismiss: ctrl.dismissFirstTimeGuide,
          )
        : null;

    final showSecondaryCards = _showAllHomeCards;

    return Scaffold(
      key: _scaffoldKey,
      drawer: HomeSidebarDrawer(
        state: state,
        controller: ctrl,
        chapter: chapter,
        activeUnitIdx: activeUnitIdx,
        testsLeft24h: testsLeft24h,
        onOpenChapterSwitcher: openChapterUnitDrawer,
        onOpenPuzzles: openInteractivePuzzles,
      ),
      body: ChapterEraBackground(
        chapter: chapter,
        unitIndex: activeUnitIdx,
        scrollOffset: _scrollPx,
        isDark: state.darkMode,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final pad = KnowLayout.pagePadding(w);
              final twoCol = w >= 860;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: BrandTokens.maxDesktopContentWidth,
                  ),
                  child: ListView(
                    controller: _scrollCtrl,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.all(pad),
                    children: [
                      KnowEntrance(delayMs: 0, child: topStatus),
                      const SizedBox(height: 10),
                      KnowEntrance(delayMs: 40, child: unitBanner),
                      if (firstTimeGuideCard != null) ...[
                        const SizedBox(height: 12),
                        KnowEntrance(delayMs: 60, child: firstTimeGuideCard),
                      ],
                      const SizedBox(height: 12),
                      if (twoCol)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: pathNodes,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 5,
                              child: Column(
                                children: [
                                  streakWidgetCard,
                                  const SizedBox(height: 12),
                                  weekRingCard,
                                  const SizedBox(height: 12),
                                  triesCard,
                                  const SizedBox(height: 12),
                                  dailyQuestsCard,
                                  const SizedBox(height: 12),
                                  soundSuiteCard,
                                  const SizedBox(height: 12),
                                  focusCard,
                                  if (starterCard != null) ...[
                                    const SizedBox(height: 12),
                                    starterCard,
                                  ],
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        KnowEntrance(delayMs: 80, child: pathNodes),
                        if (!showSecondaryCards) ...[
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _showAllHomeCards = true),
                            icon: const Icon(Icons.expand_more_rounded),
                            label: const Text(
                              'Explore Quests, Hearts & Sound Suite',
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _showAllHomeCards = false),
                            icon: const Icon(Icons.expand_less_rounded),
                            label: const Text('Show Fewer Cards'),
                          ),
                          const SizedBox(height: 14),
                          KnowEntrance(delayMs: 110, child: streakWidgetCard),
                          const SizedBox(height: 14),
                          KnowEntrance(delayMs: 140, child: soundSuiteCard),
                          const SizedBox(height: 14),
                          KnowEntrance(delayMs: 230, child: triesCard),
                          const SizedBox(height: 14),
                          KnowEntrance(delayMs: 245, child: dailyQuestsCard),
                          const SizedBox(height: 14),
                          KnowEntrance(delayMs: 260, child: weekRingCard),
                          const SizedBox(height: 14),
                          KnowEntrance(delayMs: 290, child: focusCard),
                          if (starterCard != null) ...[
                            const SizedBox(height: 12),
                            starterCard,
                          ],
                        ],
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChapterUnitPath extends StatelessWidget {
  const _ChapterUnitPath({
    required this.unit,
    required this.chapter,
    required this.sessionsCompleted,
    required this.dailyMysteryCompleted,
    required this.mistakesCount,
    required this.canStart,
    this.isLockedPreview = false,
    required this.onLaunchTask,
    required this.onDailyPuzzle,
    required this.onMistakesReview,
    required this.onLockedTap,
  });

  final CurriculumUnitSpec unit;
  final ChapterThemeSpec chapter;
  final int sessionsCompleted;
  final bool dailyMysteryCompleted;
  final int mistakesCount;
  final bool canStart;
  final bool isLockedPreview;
  final void Function(CurriculumTaskSpec task) onLaunchTask;
  final VoidCallback onDailyPuzzle;
  final VoidCallback onMistakesReview;
  final VoidCallback onLockedTap;

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final pathStyle = CurriculumCatalog.pathStyleForChapter(chapter.chapterIndex);
    final completedInUnit = unit.tasks
        .where((t) => sessionsCompleted >= t.globalTaskIndex)
        .length;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      child: Column(
        children: [
          Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: false,
                      painter: ChapterPathPainter(
                        style: pathStyle,
                        taskCount: unit.tasks.length,
                        completedCount: completedInUnit,
                        accentColor: chapter.accentColor,
                        trackColor: c.borderStrong,
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  const SizedBox(height: 4),
              for (var i = 0; i < unit.tasks.length; i++) ...[
                Builder(builder: (_) {
                  final task = unit.tasks[i];
                  final isCompleted = sessionsCompleted >= task.globalTaskIndex;
                  final isCurrent = !isLockedPreview &&
                      (sessionsCompleted + 1 == task.globalTaskIndex);
                  final isFutureTask = !isCompleted && !isCurrent;
                  final isMega = task.isMegaTask;
                  final bg = isCompleted
                      ? c.secondary
                      : (isCurrent
                          ? chapter.accentColor
                          : (isLockedPreview || isFutureTask
                              ? (isMega
                                  ? c.amber.withValues(alpha: 0.65)
                                  : c.surfaceSubtle)
                              : (isMega ? c.amber : c.primarySoft)));
                  final lipColor = isCompleted
                      ? const Color(0xFF96BA08)
                      : (isCurrent
                          ? Color.lerp(chapter.accentColor, Colors.black, 0.35)!
                          : (isMega
                              ? const Color(0xFFB45309)
                              : c.borderStrong));
                  final fg = isCompleted
                      ? c.secondaryInk
                      : (isCurrent ? Colors.white : c.textSecondary);

                  final showMascot =
                      i == 2 || i == 7 || i == 13 || i == 20;
                  final nodeWidget = Transform.translate(
                    offset: Offset(chapterNodeOffsetX(pathStyle, i), 0),
                child: Column(
                  children: [
                    if (isCurrent)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: chapter.accentColor, width: 2),
                        ),
                        child: Text(
                          'START ${task.taskIndex} · UNIT ${task.unitIndex}',
                          style: TextStyle(
                            color: chapter.accentColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    InkWell(
                      onTap: () {
                        if (canStart && (isCurrent || isCompleted)) {
                          onLaunchTask(task);
                        } else {
                          onLockedTap();
                        }
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: isMega ? 78 : 68,
                            height: isMega ? 72 : 62,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: bg,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: lipColor,
                                  offset: const Offset(0, 6),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Icon(
                              task.taskIndex == unit.tasks.length
                                  ? Icons.workspace_premium_rounded
                                  : (task.taskIndex == unit.tasks.length ~/ 2
                                      ? Icons.emoji_events_rounded
                                      : task.field.icon),
                              color: fg,
                              size: isMega ? 32 : 27,
                            ),
                          ),
                          if (isCompleted)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: c.emerald,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 13),
                              ),
                            )
                          else if (isLockedPreview || isFutureTask)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: c.borderStrong, width: 1.5),
                                ),
                                child: Icon(Icons.lock_rounded,
                                    color: c.textSecondary, size: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.surface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${task.taskIndex} · ${task.competitionName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: c.textPrimary,
                          fontWeight: isMega ? FontWeight.w800 : FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );

              if (!showMascot) return nodeWidget;
              final mascotBadge = KnowFloatingPulse(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            chapter.accentColor.withValues(alpha: 0.25),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          BrandTokens.heroMascotAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const KnowLogo(size: 48, variant: KnowLogoVariant.iconOnly),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.surface.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: chapter.accentColor.withValues(alpha: 0.45)),
                      ),
                      child: Text(
                        i == 2 ? 'Go Unit ${unit.unitIndex}!' : 'Finish Strong!',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
              final onLeft = chapterNodeOffsetX(pathStyle, i) >= 0;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: onLeft
                    ? [
                        mascotBadge,
                        const SizedBox(width: 14),
                        Expanded(child: Center(child: nodeWidget)),
                      ]
                    : [
                        Expanded(child: Center(child: nodeWidget)),
                        const SizedBox(width: 14),
                        mascotBadge,
                      ],
              );
            }),
            if (i < unit.tasks.length - 1) const SizedBox(height: 20),
          ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ActionChip(
                avatar: Icon(
                  dailyMysteryCompleted
                      ? Icons.check_circle_rounded
                      : Icons.auto_awesome_rounded,
                  size: 16,
                  color: chapter.accentColor,
                ),
                label: Text(dailyMysteryCompleted ? 'Daily ✓' : 'Daily Puzzle'),
                onPressed: onDailyPuzzle,
              ),
              if (mistakesCount > 0)
                OutlinedButton.icon(
                  onPressed: onMistakesReview,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text('Review $mistakesCount Mistake(s)'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Builder(builder: (context) {
            final bonusList = CurriculumCatalog.bonusTasksForUnit(
              chapter.chapterIndex,
              unit.unitIndex,
            );
            final unitProgress = isLockedPreview
                ? 0
                : unit.tasks
                    .where((t) => sessionsCompleted >= t.globalTaskIndex)
                    .length;
            return KnowSurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          size: 17, color: c.amber),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Unit ${unit.unitIndex} Bonus Expeditions',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var bIdx = 0; bIdx < bonusList.length; bIdx++) ...[
                    Builder(builder: (context) {
                      final b = bonusList[bIdx];
                      final requiredTasks =
                          bIdx == 0 ? (unit.tasks.length ~/ 2) : unit.tasks.length;
                      final unlocked = !isLockedPreview &&
                          unitProgress >= requiredTasks &&
                          canStart;
                      return Padding(
                        padding: EdgeInsets.only(top: bIdx == 0 ? 0 : 8),
                        child: KnowInteractiveSurface(
                          onTap: () {
                            if (unlocked) {
                              onLaunchTask(b);
                            } else {
                              onLockedTap();
                            }
                          },
                          color: unlocked ? c.amberSoft : c.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Icon(
                                unlocked
                                    ? Icons.emoji_events_rounded
                                    : Icons.lock_outline_rounded,
                                size: 18,
                                color: unlocked ? c.amber : c.textSecondary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      b.competitionName,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      unlocked
                                          ? 'Bonus ready · +XP reward'
                                          : 'Unlock at Task $requiredTasks',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded,
                                  color: c.textSecondary),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FirstTimeGuideCard extends StatelessWidget {
  final String? userName;
  final bool hasCompletedFirstTask;
  final bool hasCustomEmojiAvatar;
  final VoidCallback onStartFirstTask;
  final VoidCallback onOpenTour;
  final VoidCallback onOpenAvatar;
  final VoidCallback onDismiss;

  const _FirstTimeGuideCard({
    required this.userName,
    required this.hasCompletedFirstTask,
    required this.hasCustomEmojiAvatar,
    required this.onStartFirstTask,
    required this.onOpenTour,
    required this.onOpenAvatar,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final trimmed = userName?.trim() ?? '';
    final greeting = trimmed.isNotEmpty
        ? 'Welcome, $trimmed! Start in 3 easy steps'
        : 'Welcome! Start in 3 easy steps';

    return KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.explore_rounded, color: c.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(greeting, style: theme.textTheme.titleMedium),
                    Text(
                      'New here? Follow these quick steps so nothing feels confusing.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dismiss guide',
                visualDensity: VisualDensity.compact,
                onPressed: onDismiss,
                icon: Icon(Icons.close_rounded, size: 18, color: c.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _GuideStepRow(
            stepNumber: '1',
            title: 'Play Task 1 (~2 min)',
            subtitle: 'Tap START 1 above or circle 1 on the path.',
            done: hasCompletedFirstTask,
            actionLabel: 'Start',
            onAction: onStartFirstTask,
          ),
          const SizedBox(height: 8),
          _GuideStepRow(
            stepNumber: '2',
            title: 'Take the 60s Interactive Tour',
            subtitle: 'See how XP, streaks, hearts & 9 cognitive skills work.',
            done: false,
            actionLabel: 'Tour',
            onAction: onOpenTour,
          ),
          const SizedBox(height: 8),
          _GuideStepRow(
            stepNumber: '3',
            title: 'Pick Your 3D Emoji Avatar',
            subtitle: 'Choose from 12 characters or customize your look.',
            done: hasCustomEmojiAvatar,
            actionLabel: 'Avatar',
            onAction: onOpenAvatar,
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: c.surfaceSubtle,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Top bar: ⚡ XP points  ·  🔥 Daily streak  ·  ❤️ Hearts (mistakes)  ·  3/3 Daily tests',
              style: theme.textTheme.bodySmall?.copyWith(
                color: c.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideStepRow extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String subtitle;
  final bool done;
  final String actionLabel;
  final VoidCallback onAction;

  const _GuideStepRow({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? c.emeraldSoft : c.primarySoft,
            shape: BoxShape.circle,
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 15, color: c.emerald)
              : Text(
                  stepNumber,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: c.primary,
                  ),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: c.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          onPressed: onAction,
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
