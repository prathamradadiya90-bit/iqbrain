import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Clean, uncluttered Home screen readable for all ages.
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
            sessionTitle:
                '${todayFields[0].shortName} & ${todayFields[1].shortName}',
            untimed: !state.effectiveTimedMode,
          ),
        ),
      );
    }

    final heroCard = KnowInteractiveSurface(
      onTap: economy.canStartSession ? launchDailyWorkout : null,
      color: c.heroBackground,
      hoverColor: Color.lerp(c.heroBackground, c.primary, 0.14),
      border: Border.all(color: c.borderStrong, width: 1.2),
      borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Text(
              '${todayFields[0].shortName} & ${todayFields[1].shortName}',
              style: TextStyle(
                color: c.heroForeground,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Daily Brain Workout',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: c.heroForeground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '10 quick puzzles matched to your level',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: c.heroForeground.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.heroForeground,
              borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
            ),
            child: Text(
              economy.canStartSession ? 'Play Now' : 'No games left today',
              style: TextStyle(
                color: c.heroBackground,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );

    final mysteryCard = KnowSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      onTap: state.dailyMysteryCompleted
          ? null
          : () {
              final mysteryItems =
                  ref.read(itemRepositoryProvider).buildDailyMystery(now);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuestionCanvasScreen(
                    items: mysteryItems,
                    isBaseline: false,
                    countsAsTry: false,
                    isDailyMystery: true,
                    sessionTitle: 'Daily Mystery',
                    untimed: true,
                  ),
                ),
              );
            },
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: state.dailyMysteryCompleted ? c.emeraldSoft : c.amberSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              state.dailyMysteryCompleted
                  ? Icons.check_circle_rounded
                  : Icons.auto_awesome_rounded,
              size: 24,
              color: state.dailyMysteryCompleted ? c.emerald : c.amber,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Mystery', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                if (state.dailyMysteryCompleted &&
                    state.mysteryOutcomes.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    children: state.mysteryOutcomes
                        .map(
                          (ok) => Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: ok ? c.emerald : c.amber,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        )
                        .toList(),
                  )
                else
                  Text(
                    '4 fun riddles • Free',
                    style: theme.textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: state.dailyMysteryCompleted ? c.emeraldSoft : c.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              state.dailyMysteryCompleted ? 'Done' : 'Play',
              style: TextStyle(
                color: state.dailyMysteryCompleted ? c.emerald : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
              ),
            ),
          ),
        ],
      ),
    );

    final weekCard = KnowSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('This Week', style: theme.textTheme.titleMedium),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
              const fullDays = [
                'Monday',
                'Tuesday',
                'Wednesday',
                'Thursday',
                'Friday',
                'Saturday',
                'Sunday',
              ];
              final done = state.weekCompletion[i];
              return KnowInteractiveSurface(
                tooltip: fullDays[i],
                borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
                color: done ? c.amberSoft : c.surfaceSubtle,
                border: Border.all(
                  color: done ? c.amber : c.border,
                  width: done ? 1.5 : 1.0,
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(
                        done
                            ? '${fullDays[i]}: Completed!'
                            : '${fullDays[i]}: Play 1 game to light this up.',
                      ),
                    ),
                  );
                },
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: Text(
                      days[i],
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: done ? c.textPrimary : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Today: ${state.goalProgressCount} of ${state.dailyGoal} ${state.dailyGoal == 1 ? 'game' : 'games'}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (state.sessionsCompletedToday >= state.dailyGoal)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: c.emeraldSoft,
                    borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
                  ),
                  child: Text(
                    'Goal done!',
                    style: TextStyle(
                      color: c.emerald,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (state.goalProgressCount / state.dailyGoal).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: c.surfaceSubtle,
              valueColor: AlwaysStoppedAnimation(c.emerald),
            ),
          ),
          if (canOfferRewarded && economy.totalRemaining == 0) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await ref
                      .read(appControllerProvider.notifier)
                      .claimRewardedExtraTry();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? '+1 extra game unlocked!'
                              : 'No video available right now.',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.ondemand_video_rounded),
                label: const Text('Watch short ad for +1 game'),
              ),
            ),
          ],
        ],
      ),
    );

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final pad = KnowLayout.pagePadding(w);
          final twoCol = w >= 760;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: BrandTokens.maxDesktopContentWidth,
              ),
              child: ListView(
                padding: EdgeInsets.all(pad),
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      KnowStreakPill(
                        days: state.streakDays,
                        freezes: state.streakFreezes,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Play once a day to grow your streak.',
                              ),
                            ),
                          );
                        },
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius:
                              BorderRadius.circular(BrandTokens.radiusMd),
                          border: Border.all(color: c.border),
                        ),
                        child: Text(
                          economy.isPremium
                              ? 'Unlimited games'
                              : '${economy.totalRemaining} ${economy.totalRemaining == 1 ? 'game' : 'games'} left today',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: c.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text("Today's Puzzles",
                      style: theme.textTheme.headlineMedium),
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
                              const SizedBox(height: 14),
                              mysteryCard,
                            ],
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(flex: 5, child: weekCard),
                      ],
                    )
                  else ...[
                    heroCard,
                    const SizedBox(height: 14),
                    mysteryCard,
                    const SizedBox(height: 16),
                    weekCard,
                  ],
                  if (showBannerSlot) const _BannerAdHost(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BannerAdHost extends ConsumerStatefulWidget {
  const _BannerAdHost();

  @override
  ConsumerState<_BannerAdHost> createState() => _BannerAdHostState();
}

class _BannerAdHostState extends ConsumerState<_BannerAdHost> {
  @override
  Widget build(BuildContext context) {
    final widget = ref.read(adGatewayProvider).buildBannerWidget(
      onLoaded: () {
        if (mounted) setState(() {});
      },
    );
    if (widget == null) return const SizedBox.shrink();
    return KnowAdSafeBox(adWidget: widget);
  }
}
