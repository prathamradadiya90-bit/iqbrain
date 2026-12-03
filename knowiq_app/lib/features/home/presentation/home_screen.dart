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
import '../../monetization/domain/ad_policy_guard.dart';
import '../../onboarding/presentation/age_gate_screen.dart';
import '../../session/presentation/question_canvas_screen.dart';
import '../../session/presentation/sound_test_screen.dart';
import '../../train/presentation/train_screen.dart';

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
  int? _selectedChapter;
  int? _selectedUnit;

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final now = DateTime.now();
    final todayFields = state.todayFields(now);
    final theme = Theme.of(context);
    final economy = state.tryEconomy;
    final lang = state.interfaceLang;

    // Derive unlocked position in the 10 × 10 × 10 × 10 progression (1,000 tasks total)
    final defaultChapter =
        ((state.sessionsCompleted ~/ 100) + 1).clamp(1, CurriculumCatalog.chaptersCount);
    final defaultUnit = (((state.sessionsCompleted % 100) ~/ 10) + 1)
        .clamp(1, CurriculumCatalog.unitsPerChapter);

    final activeChapterIdx = _selectedChapter ?? defaultChapter;
    final activeUnitIdx = _selectedUnit ?? defaultUnit;
    final chapter = CurriculumCatalog.chapterAt(activeChapterIdx);
    final units = CurriculumCatalog.unitsForChapter(activeChapterIdx);
    final activeUnit = units[activeUnitIdx - 1];

    final testsLeft24h = economy.testsRemainingIn24Hours(now);
    final hasHearts = economy.heartsRemaining > 0;
    final canOfferRewarded = AdPolicyGuard.canOfferRewardedAd(
      band: state.ageBand,
      economy: economy,
    );

    void showHeartsOrLimitSnack() {
      if (!hasHearts) {
        final dur = economy.timeUntilNextHeart(now);
        final mins = dur?.inMinutes ?? 300;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '0 hearts left! Next +1 heart in ${mins ~/ 60}h ${mins % 60}m, or refill below.',
            ),
          ),
        );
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
      final paused = state.pausedWorkout;
      if (paused != null && paused.items.isNotEmpty) {
        Navigator.of(context).push(
          KnowPageRoute(
            builder: (_) => QuestionCanvasScreen(
              items: paused.items,
              isBaseline: false,
              countsAsTry: paused.countsAsTry,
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
      if (!economy.canStartSession) {
        showHeartsOrLimitSnack();
        return;
      }
      final seed = SeededRng.hashSeed(
        '${task.id}_${now.year}-${now.month}-${now.day}_${economy.testsUsedIn24Hours(now)}',
      );
      final rawItems = task.isMegaTask
          ? ref.read(itemRepositoryProvider).buildMegaTask(
                unitIndex: task.globalTaskIndex,
                sessionSeed: seed,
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
              );
      // Guarantee 10 questions per task per blueprint upgrade
      final sizedItems = rawItems.length >= CurriculumCatalog.questionsPerTask
          ? rawItems.take(CurriculumCatalog.questionsPerTask).toList()
          : rawItems;

      Navigator.of(context).push(
        KnowPageRoute(
          builder: (_) => QuestionCanvasScreen(
            items: sizedItems,
            isBaseline: false,
            sessionTitle: 'Ch.${task.chapterIndex} U.${task.unitIndex} · ${task.competitionName}',
            untimed: !state.effectiveTimedMode,
          ),
        ),
      );
    }

    void launchDailyWorkout() {
      final nextTaskIdx = (state.sessionsCompleted % 10).clamp(0, 9);
      launchTask(activeUnit.tasks[nextTaskIdx]);
    }

    void launchDailyPuzzle() {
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
      final items = state.mistakesQueue.take(5).map((m) => m.item).toList();
      if (items.isEmpty) {
        Navigator.of(context).push(
          KnowPageRoute(builder: (_) => const TrainScreen()),
        );
        return;
      }
      Navigator.of(context).push(
        KnowPageRoute(
          builder: (_) => QuestionCanvasScreen(
            items: items,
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

    // 1. Top 3D Status Bar: XP, Streak, 5 Hearts, 24h Tests, Level, White/Dark toggle, Ask Question
    final iqLevel = (state.overallEstimate.practiceIndex / 25).ceil().clamp(1, 5);
    final topStatus = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [c.secondary, c.amber],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: c.amber.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt_rounded, size: 16, color: Color(0xFF1E0B5C)),
                const SizedBox(width: 3),
                Text(
                  '${state.totalXp} XP',
                  style: const TextStyle(
                    color: Color(0xFF1E0B5C),
                    fontWeight: FontWeight.w900,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: c.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: c.borderStrong),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_rounded,
                    size: 16, color: c.amber),
                const SizedBox(width: 4),
                Text(
                  '${state.streakDays}d',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Hearts Pill (5 starting, -1 mistake, +1/5h & +1/5 tasks)
          KnowInteractiveSurface(
            onTap: showHeartsOrLimitSnack,
            color: c.surface.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: hasHearts ? c.danger.withValues(alpha: 0.45) : c.danger,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite_rounded, size: 16, color: c.danger),
                const SizedBox(width: 4),
                Text(
                  '${economy.heartsRemaining}/${TryEconomyState.maxHearts}',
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
          // IQ Level & 24h Tests Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: c.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: c.borderStrong),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_rounded, size: 15, color: c.primary),
                const SizedBox(width: 4),
                Text(
                  'Lv.$iqLevel · $testsLeft24h/3 (24h)',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            tooltip: state.darkMode
                ? AppStrings.themeLight(lang)
                : AppStrings.themeDark(lang),
            onPressed: () => ctrl.toggleDarkMode(!state.darkMode),
            icon: Icon(
              state.darkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 18,
            ),
          ),
          const SizedBox(width: 4),
          ActionChip(
            avatar: Icon(Icons.live_help_outlined, size: 16, color: c.primary),
            label: Text(AppStrings.askQuestion(lang)),
            onPressed: () => Navigator.of(context).push(
              KnowPageRoute(builder: (_) => const HelpDeskScreen()),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.of(context).push(
              KnowPageRoute(builder: (_) => const NotificationsCenterScreen()),
            ),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
    );

    // 2. 10-Chapter Era Selector Bar + Banner
    final chapterSelector = SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: CurriculumCatalog.chapters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, idx) {
          final ch = CurriculumCatalog.chapters[idx];
          final selected = ch.chapterIndex == activeChapterIdx;
          return ChoiceChip(
            avatar: Icon(
              ch.badgeIcon,
              size: 16,
              color: selected ? Colors.white : ch.accentColor,
            ),
            label: Text('Ch.${ch.chapterIndex} ${ch.title}'),
            selected: selected,
            selectedColor: ch.accentColor,
            labelStyle: TextStyle(
              color: selected ? Colors.white : c.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
            onSelected: (_) => setState(() {
              _selectedChapter = ch.chapterIndex;
              _selectedUnit = 1;
            }),
          );
        },
      ),
    );

    final unitBanner = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [chapter.accentColor, const Color(0xFF1E0B5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
        boxShadow: [
          BoxShadow(
            color: chapter.accentColor.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            child: Icon(chapter.badgeIcon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CHAPTER ${chapter.chapterIndex}: ${chapter.title.toUpperCase()}',
                  style: const TextStyle(
                    color: Color(0xFFEAE4FF),
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${chapter.title} · Unit $activeUnitIdx',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${chapter.eraLabel} · ${chapter.competitionTitle}',
                  style: const TextStyle(
                    color: Color(0xFFE0F7FA),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'All 9 cognitive fields',
            onPressed: () => Navigator.of(context).push(
              KnowPageRoute(builder: (_) => const TrainScreen()),
            ),
            icon: const Icon(Icons.grid_view_rounded, color: Colors.white),
          ),
        ],
      ),
    );

    final hasPaused = state.pausedSessionTitle != null;
    final pausedTotal = state.pausedWorkout?.items.length ?? 10;
    final pausedStep = ((state.pausedQuestionIndex ?? 0) + 1).clamp(1, pausedTotal);
    final nextTaskNumber = ((state.sessionsCompleted % 10) + 1).clamp(1, 10);

    // 3. Today's Hero Card (Clean motivating copy without repeating question counts)
    final heroCard = KnowInteractiveSurface(
      onTap: (hasPaused || economy.canStartSession)
          ? launchDailyWorkout
          : showHeartsOrLimitSnack,
      color: c.heroBackground,
      hoverColor: Color.lerp(c.heroBackground, c.secondary, 0.10),
      border: Border.all(
        color: chapter.accentColor.withValues(alpha: 0.5),
        width: 1.4,
      ),
      borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${chapter.title} · ${chapter.competitionTitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.secondary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
              if (hasPaused)
                TextButton(
                  onPressed: ctrl.clearPausedWorkout,
                  style: TextButton.styleFrom(
                    foregroundColor: c.heroForeground.withValues(alpha: 0.85),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Start fresh'),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hasPaused
                ? 'Resume ${state.pausedSessionTitle}'
                : activeUnit.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: c.heroForeground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasPaused
                ? 'Continue right where you left off'
                : 'Start $nextTaskNumber with Unit $activeUnitIdx · ${todayFields[0].localizedShortName(lang)} & ${todayFields[1].localizedShortName(lang)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: c.heroForeground.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: 14),
          KnowPrimaryButton(
            label: hasPaused
                ? 'RESUME NOW'
                : (economy.canStartSession
                    ? 'START $nextTaskNumber · UNIT $activeUnitIdx'
                    : (!hasHearts ? 'REFILL HEARTS' : '24H LIMIT (3/3 DONE)')),
            backgroundColor: c.secondary,
            foregroundColor: c.secondaryInk,
            onPressed: (hasPaused || economy.canStartSession)
                ? launchDailyWorkout
                : showHeartsOrLimitSnack,
          ),
        ],
      ),
    );

    // 4. Unit Switcher (10 Units inside the active Chapter) + 10-Task Winding Competition Path
    final unitSelector = SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: units.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, idx) {
          final u = units[idx];
          final sel = u.unitIndex == activeUnitIdx;
          return FilterChip(
            label: Text('Unit ${u.unitIndex}'),
            selected: sel,
            selectedColor: chapter.accentColor.withValues(alpha: 0.18),
            onSelected: (_) => setState(() => _selectedUnit = u.unitIndex),
          );
        },
      ),
    );

    final pathNodes = _ChapterUnitPath(
      unit: activeUnit,
      chapter: chapter,
      sessionsCompleted: state.sessionsCompleted,
      dailyMysteryCompleted: state.dailyMysteryCompleted,
      mistakesCount: state.mistakesQueue.length,
      canStart: hasPaused || economy.canStartSession,
      onLaunchTask: launchTask,
      onDailyPuzzle: launchDailyPuzzle,
      onMistakesReview: launchMistakesReview,
      onLockedTap: showHeartsOrLimitSnack,
    );

    // 5. Week Ring & Hearts + 24h Limit Card
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final nextHeartDur = economy.timeUntilNextHeart(now);
    final nextTestDur = economy.timeUntilNextTestSlot(now);
    final tasksToBonusHeart = TryEconomyState.completionsPerBonusHeart -
        (state.sessionsCompleted % TryEconomyState.completionsPerBonusHeart);

    final weekRingCard = KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('This week', style: theme.textTheme.titleMedium),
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
                  'Hearts & 24h Tests',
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
                  '${economy.heartsRemaining}/5 hearts · $tasksToBonusHeart more task(s) for +1 heart',
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
              ),
            ],
          ),
          if (nextHeartDur != null) ...[
            const SizedBox(height: 6),
            Text(
              'Auto-regen: +1 heart in ${nextHeartDur.inHours}h ${nextHeartDur.inMinutes % 60}m (every 5h)',
              style: theme.textTheme.bodySmall?.copyWith(color: c.textSecondary),
            ),
          ],
          if (nextTestDur != null) ...[
            const SizedBox(height: 4),
            Text(
              'Max 3 tests / 24h reached. Next slot unlocks in ${nextTestDur.inHours}h ${nextTestDur.inMinutes % 60}m.',
              style: theme.textTheme.bodySmall?.copyWith(color: c.danger),
            ),
          ],
          if (!hasHearts && canOfferRewarded) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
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
              },
              icon: const Icon(Icons.favorite_border_rounded),
              label: const Text('Refill +1 Heart (Opt-in Ad)'),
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
                Text('Acoustic & Sound IQ Suite',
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
                        'Take the 18-question Starter Check for your free KnowIQ score (beta)',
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

    return ChapterEraBackground(
      chapter: chapter,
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
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.all(pad),
                  children: [
                    KnowEntrance(delayMs: 0, child: topStatus),
                    const SizedBox(height: 12),
                    KnowEntrance(delayMs: 40, child: chapterSelector),
                    const SizedBox(height: 10),
                    KnowEntrance(delayMs: 80, child: unitBanner),
                    const SizedBox(height: 14),
                    if (twoCol)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: Column(
                              children: [
                                heroCard,
                                const SizedBox(height: 12),
                                unitSelector,
                                const SizedBox(height: 12),
                                pathNodes,
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                weekRingCard,
                                const SizedBox(height: 12),
                                triesCard,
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
                      KnowEntrance(delayMs: 110, child: heroCard),
                      const SizedBox(height: 12),
                      KnowEntrance(delayMs: 140, child: unitSelector),
                      const SizedBox(height: 12),
                      KnowEntrance(delayMs: 170, child: pathNodes),
                      const SizedBox(height: 14),
                      KnowEntrance(delayMs: 200, child: soundSuiteCard),
                      const SizedBox(height: 14),
                      KnowEntrance(delayMs: 230, child: triesCard),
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
                ),
              ),
            );
          },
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
  final void Function(CurriculumTaskSpec task) onLaunchTask;
  final VoidCallback onDailyPuzzle;
  final VoidCallback onMistakesReview;
  final VoidCallback onLockedTap;

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    const offsets = [
      0.0,
      -34.0,
      -46.0,
      -18.0,
      26.0,
      44.0,
      24.0,
      -20.0,
      -36.0,
      0.0,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: c.surface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(chapter.badgeIcon, color: chapter.accentColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(unit.title, style: theme.textTheme.titleMedium),
                      Text(
                        '${chapter.title} · ${chapter.competitionTitle}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ActionChip(
                  label: Text(dailyMysteryCompleted ? 'Daily ✓' : 'Daily Puzzle'),
                  onPressed: onDailyPuzzle,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < unit.tasks.length; i++) ...[
            Builder(builder: (_) {
              final task = unit.tasks[i];
              final isCompleted = sessionsCompleted >= task.globalTaskIndex;
              final isCurrent = sessionsCompleted + 1 == task.globalTaskIndex ||
                  (sessionsCompleted < 10 && i == sessionsCompleted);
              final isMega = task.isMegaTask;
              final bg = isCompleted
                  ? c.secondary
                  : (isCurrent
                      ? chapter.accentColor
                      : (isMega ? c.amber : c.primarySoft));
              final lipColor = isCompleted
                  ? const Color(0xFF96BA08)
                  : (isCurrent
                      ? Color.lerp(chapter.accentColor, Colors.black, 0.35)!
                      : (isMega ? const Color(0xFFB45309) : c.borderStrong));
              final fg = isCompleted
                  ? c.secondaryInk
                  : (isCurrent ? Colors.white : c.textPrimary);

              return Transform.translate(
                offset: Offset(offsets[i % offsets.length], 0),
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
                          boxShadow: [
                            BoxShadow(
                              color: chapter.accentColor.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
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
                        if (canStart) {
                          onLaunchTask(task);
                        } else {
                          onLockedTap();
                        }
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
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
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              offset: const Offset(0, 12),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: Icon(
                          isMega
                              ? Icons.emoji_events_rounded
                              : (isCompleted
                                  ? Icons.check_rounded
                                  : task.field.icon),
                          color: fg,
                          size: isMega ? 32 : 27,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.surface.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Start ${task.taskIndex} · Unit ${task.unitIndex} · ${task.competitionName}',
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
            }),
            if (i < unit.tasks.length - 1)
              Container(
                width: 3,
                height: 16,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: chapter.accentColor.withValues(alpha: 0.28),
              ),
          ],
          if (mistakesCount > 0) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onMistakesReview,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Review $mistakesCount Mistake(s)'),
            ),
          ],
        ],
      ),
    );
  }
}
