import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../onboarding/presentation/age_gate_screen.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// KnowIQ? Home Dashboard — clear 2-second hierarchy, daily tries/hearts, and calm focus.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final now = DateTime.now();
    final todayFields = state.todayFields(now);
    final theme = Theme.of(context);
    final economy = state.tryEconomy;

    final canOfferRewarded = AdPolicyGuard.canOfferRewardedAd(
      band: state.ageBand,
      economy: economy,
    );
    final showBannerSlot = AdPolicyGuard.canShowNonGameBanner(
      band: state.ageBand,
      isPremium: economy.isPremium,
      isInsideQuestionFlow: false,
    );

    void launchDailyWorkout() {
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
      if (!economy.canStartSession) return;
      final seed = SeededRng.hashSeed(
        '${now.year}-${now.month}-${now.day}-${economy.freeTriesUsedToday}',
      );
      final items = ref.read(itemRepositoryProvider).buildDailyWorkout(
            todayFields: todayFields,
            fieldTiers: state.fieldTiers,
            exposureHistory: state.exposureHistory,
            now: now,
            sessionSeed: seed,
          );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => QuestionCanvasScreen(
            items: items,
            isBaseline: false,
            sessionTitle: state.pausedSessionTitle ??
                '${todayFields[0].shortName} & ${todayFields[1].shortName}',
            untimed: !state.effectiveTimedMode,
            initialQuestionIndex: state.pausedQuestionIndex ?? 0,
          ),
        ),
      );
    }

    final unreadCount = state.notifications.where((n) => n.unread).length;
    final headerStrip = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              KnowAvatar(
                config: state.avatarConfig,
                displayName: state.userName ?? 'Explorer',
                photoBase64: state.activePhotoBase64,
                size: 44,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const IdentityEditorScreen()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.sessionsCompleted == 0
                          ? 'Welcome to KnowIQ?'
                          : 'Welcome back, ${state.userName ?? 'Explorer'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      '${state.ageTier.title} · Level ${state.currentLevel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: c.coralSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_fire_department_rounded,
                      size: 16, color: c.coral),
                  const SizedBox(width: 4),
                  Text(
                    '${state.streakDays}d',
                    style: TextStyle(
                      color: c.coral,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => Navigator.of(context).push(
                KnowPageRoute(
                  builder: (_) => const NotificationsCenterScreen(),
                ),
              ),
              icon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text('$unreadCount'),
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          ],
        ),
      ],
    );

    final hasPaused = state.pausedSessionTitle != null;
    final pausedTotal = state.pausedWorkout?.items.length ?? 10;
    final pausedStep = ((state.pausedQuestionIndex ?? 0) + 1).clamp(1, pausedTotal);

    final heroCard = KnowInteractiveSurface(
      onTap: (hasPaused || economy.canStartSession) ? launchDailyWorkout : null,
      color: c.heroBackground,
      hoverColor: Color.lerp(c.heroBackground, c.secondary, 0.10),
      border: Border.all(color: c.primary.withValues(alpha: 0.3), width: 1.2),
      borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.secondary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${todayFields[0].shortName} & ${todayFields[1].shortName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.secondaryInk,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasPaused)
                    TextButton(
                      onPressed: () => ref
                          .read(appControllerProvider.notifier)
                          .clearPausedWorkout(),
                      style: TextButton.styleFrom(
                        foregroundColor: c.heroForeground.withValues(alpha: 0.85),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Start fresh'),
                    ),
                  Text(
                    '~1–3 min',
                    style: TextStyle(
                      color: c.heroForeground.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            hasPaused
                ? 'Resume ${state.pausedSessionTitle}'
                : 'Daily Brain Workout',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: c.heroForeground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasPaused
                ? 'Paused at puzzle $pausedStep of $pausedTotal — pick up where you left off'
                : !economy.canStartSession
                    ? 'Great work today. More tries are ready whenever you want them.'
                    : state.goalProgressCount >= state.dailyGoal
                        ? 'Today’s goal complete! Play another round anytime.'
                        : '10 short puzzles matched to your comfort level',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: c.heroForeground.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < TryEconomyState.freeTriesPerDay; i++) ...[
                Icon(
                  Icons.circle,
                  size: 10,
                  color: i < economy.freeRemaining
                      ? c.secondary
                      : c.heroForeground.withValues(alpha: 0.25),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                '${economy.freeRemaining}/${TryEconomyState.freeTriesPerDay} free',
                style: TextStyle(
                  color: c.heroForeground.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (economy.isPremium) ...[
                const SizedBox(width: 12),
                for (var i = 0; i < TryEconomyState.premiumHeartsPerDay; i++) ...[
                  Icon(
                    i < economy.heartsRemaining
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 13,
                    color: i < economy.heartsRemaining
                        ? c.coral
                        : c.heroForeground.withValues(alpha: 0.3),
                  ),
                  const SizedBox(width: 2),
                ],
              ],
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.secondary,
              borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
            ),
            child: Text(
              hasPaused
                  ? 'Resume ($pausedStep/$pausedTotal)'
                  : (economy.canStartSession ? 'Play Now' : 'No games left today'),
              style: TextStyle(
                color: c.secondaryInk,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );

    final dailyGoalAndXpRow = Row(
      children: [
        Expanded(
          child: KnowSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Goal', style: theme.textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(
                  'Today: ${state.goalProgressCount} of ${state.dailyGoal} ${state.dailyGoal == 1 ? 'game' : 'games'}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                KnowAnimatedProgressBar(
                  value: (state.goalProgressCount / state.dailyGoal)
                      .clamp(0.0, 1.0),
                  height: 7,
                  color: c.emerald,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: KnowSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                KnowProgressRing(
                  progress: state.levelProgress,
                  size: 42,
                  color: c.primary,
                  center: Text(
                    'L${state.currentLevel}',
                    style: TextStyle(
                      color: c.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('XP', style: theme.textTheme.labelSmall),
                      Text(
                        '${state.totalXp} XP',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    final dailyMysteryCard = KnowSurfaceCard(
      onTap: () {
        final items = ref.read(itemRepositoryProvider).buildDailyMystery(now);
        Navigator.of(context).push(
          KnowPageRoute(
            builder: (_) => QuestionCanvasScreen(
              items: items,
              isBaseline: false,
              countsAsTry: false,
              isDailyMystery: true,
              sessionTitle: 'Daily Mystery',
              untimed: !state.effectiveTimedMode,
            ),
          ),
        );
      },
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: state.dailyMysteryCompleted ? c.emeraldSoft : c.amberSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              state.dailyMysteryCompleted
                  ? Icons.verified_rounded
                  : Icons.extension_rounded,
              color: state.dailyMysteryCompleted ? c.emerald : c.amber,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Mystery', style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  state.dailyMysteryCompleted
                      ? 'Completed today — tap to replay'
                      : '4 bonus riddles · Free to play',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.textSecondary),
        ],
      ),
    );

    final reviewCard = state.mistakesQueue.isEmpty
        ? null
        : KnowSurfaceCard(
            onTap: () {
              final items =
                  state.mistakesQueue.take(5).map((m) => m.item).toList();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuestionCanvasScreen(
                    items: items,
                    isBaseline: false,
                    countsAsTry: false,
                    isMistakeReview: true,
                    sessionTitle: 'Practice Again',
                    untimed: true,
                  ),
                ),
              );
            },
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.replay_rounded, color: c.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Practice Missed Puzzles',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${state.mistakesQueue.length} puzzles ready to retry',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textSecondary),
              ],
            ),
          );

    final baselineCard = state.hasCompletedBaseline
        ? null
        : KnowSurfaceCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const BaselineIntroAndResultScreen(),
              ),
            ),
            color: c.surfaceSubtle,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.explore_outlined, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Skill Check (Optional)',
                          style: theme.textTheme.titleMedium),
                      Text(
                        'Map your 12 starting strengths anytime',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textSecondary),
              ],
            ),
          );

    final coachCard = KnowSurfaceCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AiBrainCoachScreen()),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.psychology_rounded, color: c.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Brain Coach', style: theme.textTheme.titleMedium),
                Text(
                  'Ask for simpler examples & step-by-step explanations',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.textSecondary),
        ],
      ),
    );

    final rewardedBanner = (!economy.canStartSession && canOfferRewarded)
        ? KnowSurfaceCard(
            color: c.amberSoft,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Need one more game?',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Watch a short video to unlock 1 extra game.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () async {
                    final ok = await ref
                        .read(appControllerProvider.notifier)
                        .claimRewardedExtraTry();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? '1 extra game unlocked!'
                              : 'Video unavailable right now. Please try later.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Unlock'),
                ),
              ],
            ),
          )
        : null;

    return SafeArea(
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
                padding: EdgeInsets.all(pad),
                children: [
                  headerStrip,
                  const SizedBox(height: 16),
                  const KnowSectionHeader(label: "Today's Puzzles"),
                  const SizedBox(height: 10),
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: heroCard),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              dailyGoalAndXpRow,
                              const SizedBox(height: 12),
                              dailyMysteryCard,
                              if (reviewCard != null) ...[
                                const SizedBox(height: 12),
                                reviewCard,
                              ],
                              if (baselineCard != null) ...[
                                const SizedBox(height: 12),
                                baselineCard,
                              ],
                              const SizedBox(height: 12),
                              coachCard,
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    heroCard,
                    const SizedBox(height: 12),
                    dailyGoalAndXpRow,
                    const SizedBox(height: 12),
                    dailyMysteryCard,
                    if (reviewCard != null) ...[
                      const SizedBox(height: 12),
                      reviewCard,
                    ],
                    if (baselineCard != null) ...[
                      const SizedBox(height: 12),
                      baselineCard,
                    ],
                    const SizedBox(height: 12),
                    coachCard,
                  ],
                  const SizedBox(height: 14),
                  KnowCalloutBanner(
                    icon: state.goalProgressCount >= state.dailyGoal
                        ? Icons.verified_rounded
                        : Icons.auto_awesome_rounded,
                    accentColor: state.goalProgressCount >= state.dailyGoal
                        ? c.emerald
                        : c.primary,
                    message: state.goalProgressCount >= state.dailyGoal
                        ? 'Daily goal reached! Your next challenge is ready whenever you are.'
                        : 'Today features ${todayFields[0].title} and ${todayFields[1].title} in a calm 1–3 minute session.',
                  ),
                  if (rewardedBanner != null) ...[
                    const SizedBox(height: 14),
                    rewardedBanner,
                  ],
                  if (showBannerSlot) ...[
                    const SizedBox(height: BrandTokens.adBannerClearance),
                    KnowSurfaceCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const PremiumPlansScreen()),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      color: c.surfaceSubtle,
                      child: Row(
                        children: [
                          Icon(Icons.workspace_premium_outlined,
                              size: 18, color: c.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'KnowIQ? Plus: Unlimited practice, AI Coach & Family Profiles',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Text('View',
                              style: TextStyle(
                                  color: c.primary,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
