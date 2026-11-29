import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/quo_companion.dart';
import '../../app_state/app_controller.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Responsive Bento Home Dashboard adapting cleanly from 320px phone to 1920px desktop.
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
                '${todayFields[0].shortName} + ${todayFields[1].shortName}',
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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final f in todayFields)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Text(
                    f.shortName.toUpperCase(),
                    style: TextStyle(
                      color: c.heroForeground,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      fontSize: 10.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${todayFields[0].shortName} + ${todayFields[1].shortName}',
            style: theme.textTheme.titleLarge?.copyWith(
              color: c.heroForeground,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '10 adaptive items  •  anchored recall included',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: c.heroForeground.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.heroForeground,
              borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
            ),
            child: Text(
              economy.canStartSession ? 'Play now' : 'Daily free tries used',
              style: TextStyle(
                color: c.heroBackground,
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
              ),
            ),
          ),
        ],
      ),
    );

    final mysteryCard = KnowSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                    sessionTitle: 'Daily Mystery Puzzle',
                    untimed: true,
                  ),
                ),
              );
            },
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: state.dailyMysteryCompleted ? c.emeraldSoft : c.amberSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              state.dailyMysteryCompleted
                  ? Icons.check_circle_rounded
                  : Icons.auto_awesome_rounded,
              color: state.dailyMysteryCompleted ? c.emerald : c.amber,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Mystery Puzzle', style: theme.textTheme.titleMedium),
                const SizedBox(height: 3),
                if (state.dailyMysteryCompleted &&
                    state.mysteryOutcomes.isNotEmpty)
                  Wrap(
                    spacing: 5,
                    children: state.mysteryOutcomes
                        .map(
                          (ok) => Container(
                            width: 16,
                            height: 16,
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
                    '4 shared cross-skill riddles • Free',
                    style: theme.textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: state.dailyMysteryCompleted ? c.emeraldSoft : c.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              state.dailyMysteryCompleted ? 'Solved' : 'Solve',
              style: TextStyle(
                color: state.dailyMysteryCompleted ? c.emerald : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );

    final habitLedgerCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Weekly Habit & Allowance'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This week', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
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
                          borderRadius:
                              BorderRadius.circular(BrandTokens.radiusSm),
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
                                      ? '${fullDays[i]}: completed!'
                                      : '${fullDays[i]}: 1 short session lights up this day.',
                                ),
                              ),
                            );
                          },
                          child: SizedBox(
                            width: 34,
                            height: 34,
                            child: Center(
                              child: Text(
                                days[i],
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                  color: done ? c.textPrimary : c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Daily Goal: ${state.goalProgressCount} / ${state.dailyGoal} ${state.dailyGoal == 1 ? 'session' : 'sessions'}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        if (state.sessionsCompletedToday >= state.dailyGoal)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: c.emeraldSoft,
                              borderRadius:
                                  BorderRadius.circular(BrandTokens.radiusSm),
                            ),
                            child: Text(
                              'Goal met',
                              style: TextStyle(
                                color: c.emerald,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (state.goalProgressCount / state.dailyGoal)
                            .clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: c.surfaceSubtle,
                        valueColor: AlwaysStoppedAnimation(c.emerald),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      economy.isPremium
                          ? 'Unlimited sessions (Premium)'
                          : 'Tries left today',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (!economy.isPremium) ...[
                          for (var i = 0; i < TryEconomyState.freeTriesPerDay; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.circle,
                                size: 11,
                                color: i < economy.freeRemaining
                                    ? c.primary
                                    : c.border,
                              ),
                            ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            state.ageBand.isMinor
                                ? 'Child-safe mode: zero ads shown.'
                                : economy.isPremium
                                    ? 'Ad-free across all 12 cognitive fields.'
                                    : 'Extra tries: optional rewarded ad (18+, max 5/day)',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    if (canOfferRewarded && economy.totalRemaining == 0) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await ref
                              .read(appControllerProvider.notifier)
                              .claimRewardedExtraTry();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? '+1 extra try unlocked!'
                                      : 'No ad available right now — your streak stays safe.',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.ondemand_video_rounded),
                        label: const Text('Watch optional ad for +1 extra try'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: KnowStreakPill(
                          days: state.streakDays,
                          freezes: state.streakFreezes,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Earn 1 Streak Freeze every 7 completed days (up to 2 stored).',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: c.border),
                        ),
                        child: Text(
                          '${state.totalXp} XP',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: c.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  QuoCompanion(
                    mood: state.streakDays > 0 ? QuoMood.curious : QuoMood.idle,
                    message: state.sessionsCompleted == 0
                        ? 'Ready for a calm 2-minute brain warm-up? Tap Play now below.'
                        : 'Nice momentum! Today spotlights ${todayFields[0].shortName} & ${todayFields[1].shortName}.',
                  ),
                  const SizedBox(height: 18),
                  Text("Today's 2-minute task",
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 12),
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
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 5,
                          child: habitLedgerCard,
                        ),
                      ],
                    )
                  else ...[
                    heroCard,
                    const SizedBox(height: 12),
                    mysteryCard,
                    const SizedBox(height: 18),
                    habitLedgerCard,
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
