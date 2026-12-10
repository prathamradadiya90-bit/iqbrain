import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../../core/widgets/know_tab_scaffold.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';
import 'duel_comparison_screen.dart';

/// Hyper-minimalistic, world-class Friends & Weekly Team Quest tab.
/// Protected for under-13/unknown profiles; cooperative by default;
/// optional low-pressure mode hides weekly rankings.
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _inviteCtrl = TextEditingController();
  final _duelCtrl = TextEditingController();

  @override
  void dispose() {
    _inviteCtrl.dispose();
    _duelCtrl.dispose();
    super.dispose();
  }

  void _launchSeededDuel({
    required String opponentName,
    required int seed,
    required int targetScore,
  }) {
    final state = ref.read(appControllerProvider);
    final items = ref.read(itemRepositoryProvider).buildDailyWorkout(
          todayFields: const [
            CognitiveField.fluidReasoning,
            CognitiveField.logicalAbstract,
          ],
          fieldTiers: state.fieldTiers,
          exposureHistory: state.exposureHistory,
          now: DateTime.now(),
          sessionSeed: seed,
          fieldElos: state.fieldElos,
          targetCount: 7,
        );
    final duelItems = items.take(7).toList();
    Navigator.of(context).push(
      KnowPageRoute(
        builder: (_) => QuestionCanvasScreen(
          items: duelItems,
          isBaseline: false,
          countsAsTry: false,
          advancesPath: false,
          duelOpponentName: opponentName,
          duelSeed: seed,
          duelTargetScore: targetScore,
          sessionTitle: 'Mini-Duel vs $opponentName ($targetScore/7 to beat)',
          untimed: !state.effectiveTimedMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);
    final lang = state.interfaceLang;
    final canSocial = AdPolicyGuard.canAccessSocialFeatures(state.ageBand);
    final canLeagues = !state.ageBand.isMinor && state.leaguesEnabled;

    if (!canSocial) {
      return KnowEraTabScaffold(
        sessionsCompleted: state.sessionsCompleted,
        isDark: state.darkMode,
        childrenBuilder: (context, w, twoCol, chapter, unitAccent) => [
          KnowEraHeroBanner(
            unitAccent: unitAccent,
            eyebrow: 'CH.${chapter.chapterIndex} · FAMILY SAFE',
            title: AppStrings.tr(lang, 'Friends & Goals'),
            subtitle: 'Private mode active for younger explorers.',
            icon: Icons.verified_user_rounded,
          ),
          const SizedBox(height: 16),
          KnowEntrance(
            delayMs: 40,
            child: KnowSurfaceCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: c.emeraldSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.verified_user_rounded,
                        size: 28, color: c.emerald),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Child-Safe Private Mode',
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Social sharing, public leagues, and friend nudges are turned off for under-13 profiles so kids can learn calmly without pressure.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final coopSessions = state.weeklyActiveDays +
        state.friendsList.fold<int>(0, (s, f) => s + f.weeklySessions);
    final coopTarget = math.max(15, (state.friendsList.length + 1) * 10);
    final coopLeft = (coopTarget - coopSessions).clamp(0, coopTarget);

    final daysLeftInWeek = 8 - DateTime.now().weekday;
    final leagueEntries = [
      (name: 'Aman', xp: 340, me: false),
      (
        name: state.userName ?? 'You',
        xp: state.totalXp,
        me: true,
      ),
      (name: 'Priya', xp: 215, me: false),
    ]..sort((a, b) => b.xp.compareTo(a.xp));

    return KnowEraTabScaffold(
      sessionsCompleted: state.sessionsCompleted,
      isDark: state.darkMode,
      childrenBuilder: (context, w, twoCol, chapter, unitAccent) {
        final questHero = KnowEntrance(
          delayMs: 0,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [unitAccent, const Color(0xFF1E0B5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          AppStrings.tr(lang, 'Weekly Team Goal'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.secondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$coopSessions / $coopTarget',
                        style: TextStyle(
                          color: c.secondaryInk,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.tr(lang, 'Friends & Goals'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  coopLeft == 0
                      ? 'Weekly goal reached together!'
                      : '$coopLeft more sessions together this week.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 14),
                KnowAnimatedProgressBar(
                  value: (coopSessions / coopTarget).clamp(0.0, 1.0),
                  height: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  color: c.secondary,
                ),
              ],
            ),
          ),
        );

        final inviteCard = KnowEntrance(
          delayMs: 40,
          child: KnowSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.tr(lang, 'Invite a Friend'),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () {
                        Clipboard.setData(
                          ClipboardData(
                            text:
                                'Join me on KnowIQ?! Use my invite code: ${state.inviteCode}',
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Friendly invite link copied!'),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: c.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.inviteCode,
                              style: TextStyle(
                                color: c.primary,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.copy_rounded,
                                size: 14, color: c.primary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inviteCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Friend name or code',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        if (_inviteCtrl.text.trim().isEmpty) return;
                        ctrl.addFriendByCode(_inviteCtrl.text);
                        _inviteCtrl.clear();
                      },
                      child: Text(AppStrings.tr(lang, 'Join')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        final circleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KnowSectionHeader(
              label: AppStrings.tr(lang, 'Friend Streaks'),
              trailing: Text(
                '${state.friendsList.length}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: c.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (state.friendsList.isEmpty)
              const KnowEmptyState(
                icon: Icons.group_outlined,
                title: 'No friends added yet',
                subtitle: 'Share your invite code to practise together.',
              )
            else ...[
              KnowSurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Active Mutual Flames (Top 5)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Both active = +1🔥',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: c.amber,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final topF in (List.of(state.friendsList)
                              ..sort((a, b) => b.sharedStreakDays
                                  .compareTo(a.sharedStreakDays)))
                            .take(5))
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: c.amberSoft,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                  color: c.amber.withValues(alpha: 0.35)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: topF.weeklySessions >= 6 ||
                                            topF.nudgedToday
                                        ? c.emerald
                                        : c.amber,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${topF.nickname.split(' ').first} · ${topF.sharedStreakDays}🔥',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < state.friendsList.length; i++) ...[
                      Builder(builder: (context) {
                        final f = state.friendsList[i];
                        final activeToday =
                            f.weeklySessions >= 6 || f.nudgedToday;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: c.primarySoft,
                                      border: Border.all(
                                        color: activeToday
                                            ? c.emerald.withValues(alpha: 0.6)
                                            : c.primary.withValues(alpha: 0.35),
                                        width: 1.8,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      (f.nickname.trim().isNotEmpty
                                              ? f.nickname.trim()[0]
                                              : '?')
                                          .toUpperCase(),
                                      style: TextStyle(
                                        color: c.primary,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: -1,
                                    bottom: -1,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: activeToday ? c.emerald : c.amber,
                                        border: Border.all(
                                            color: c.surface, width: 1.8),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            f.nickname,
                                            style: theme.textTheme.titleMedium,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        InkWell(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          onTap: () =>
                                              ctrl.blockOrRemoveFriend(f.id),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(Icons.close_rounded,
                                                size: 16,
                                                color: c.textSecondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: c.amberSoft,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            '${f.sharedStreakDays}🔥',
                                            style: TextStyle(
                                              color: c.amber,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${f.weeklySessions}/wk · ${activeToday ? 'Active today' : 'Waiting'}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: activeToday
                                                ? c.emerald
                                                : c.textSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        InkWell(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          onTap: f.nudgedToday
                                              ? null
                                              : () {
                                                  const presets = [
                                                    'Ready for a brain challenge?',
                                                    'Great job!',
                                                    'Up for a rematch?',
                                                    'Incredible reasoning!',
                                                    'Keep learning!',
                                                  ];
                                                  showDialog<void>(
                                                    context: context,
                                                    builder: (ctx) => SimpleDialog(
                                                      title: Text(
                                                          'Send Cheer / Nudge to ${f.nickname.split(' ').first}'),
                                                      children: [
                                                        for (final msg in presets)
                                                          SimpleDialogOption(
                                                            onPressed: () {
                                                              Navigator.of(ctx)
                                                                  .pop();
                                                              ctrl.nudgeFriend(
                                                                  f.id,
                                                                  message: msg);
                                                              ScaffoldMessenger.of(
                                                                      context)
                                                                  .showSnackBar(
                                                                SnackBar(
                                                                  content: Text(
                                                                      'Sent "$msg" (1/day limit)'),
                                                                ),
                                                              );
                                                            },
                                                            child: Text(msg),
                                                          ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: f.nudgedToday
                                                  ? c.emeraldSoft
                                                  : c.primarySoft,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  f.nudgedToday
                                                      ? Icons.check_rounded
                                                      : Icons
                                                          .waving_hand_rounded,
                                                  size: 14,
                                                  color: f.nudgedToday
                                                      ? c.emerald
                                                      : c.primary,
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  f.nudgedToday
                                                      ? 'Cheered'
                                                      : AppStrings.tr(
                                                          lang, 'Cheer'),
                                                  style: TextStyle(
                                                    color: f.nudgedToday
                                                        ? c.emerald
                                                        : c.primary,
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          onTap: () {
                                            final duelSeed = SeededRng.hashSeed(
                                                'duel_${f.id}_${DateTime.now().day}');
                                            final target =
                                                3 + (f.sharedStreakDays % 4);
                                            _launchSeededDuel(
                                              opponentName:
                                                  f.nickname.split(' ').first,
                                              seed: duelSeed,
                                              targetScore: target,
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: c.amberSoft,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.bolt_rounded,
                                                    size: 14, color: c.amber),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Duel',
                                                  style: TextStyle(
                                                    color: c.amber,
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (i < state.friendsList.length - 1) const Divider(),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );

        final leagueSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KnowSectionHeader(
              label: AppStrings.tr(lang, 'Weekly Leagues'),
              trailing: Switch(
                value: state.leaguesEnabled && !state.lowPressureMode,
                onChanged: state.ageBand.isMinor ? null : ctrl.toggleLeagues,
              ),
            ),
            const SizedBox(height: 8),
            if (state.ageBand.isMinor)
              KnowSurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Weekly leagues are reserved for adults 18+ to keep teen play low-pressure.',
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else if (!canLeagues)
              KnowSurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Low-pressure mode is active: weekly rankings are hidden.',
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else
              KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Practice League (Local Demo)',
                                  style: theme.textTheme.titleMedium),
                              Text(
                                'Simulated practice peers · Share DUEL codes below for real friend matches',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: c.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${daysLeftInWeek}d left',
                            style: TextStyle(
                              color: c.primary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var idx = 0; idx < leagueEntries.length; idx++) ...[
                      Builder(builder: (context) {
                        final row = leagueEntries[idx];
                        final rank = idx + 1;
                        return Container(
                          margin: EdgeInsets.only(
                              bottom: idx < leagueEntries.length - 1 ? 8 : 0),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: row.me ? c.primarySoft : c.surfaceSubtle,
                            borderRadius: BorderRadius.circular(14),
                            border: row.me
                                ? Border.all(
                                    color: c.primary.withValues(alpha: 0.35),
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: rank == 1
                                      ? c.amberSoft
                                      : (row.me ? c.primary : c.surface),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$rank',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12.5,
                                    color: rank == 1
                                        ? c.amber
                                        : (row.me
                                            ? Colors.white
                                            : c.textPrimary),
                                  ),
                                ),
                              ),
                              if (row.me) ...[
                                const SizedBox(width: 8),
                                KnowAvatar(
                                  config: state.avatarConfig,
                                  displayName: state.userName ?? 'You',
                                  photoBase64: state.activePhotoBase64,
                                  size: 30,
                                ),
                              ],
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  row.name,
                                  style: theme.textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${row.xp} XP',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: row.me ? c.primary : c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
          ],
        );

        final latestDuel = state.friendDuels.isNotEmpty
            ? state.friendDuels.first
            : null;
        final shareSeed = latestDuel?.seed ??
            ((DateTime.now().millisecondsSinceEpoch % 9000) + 1000);
        final shareScore = latestDuel?.myScore ?? 5;
        final myDuelCode = AppController.buildDuelCode(
          seed: shareSeed,
          myScore: shareScore,
        );

        final duelCard = KnowSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt_rounded, color: c.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '7-Question Mini-Duels (Beat My Score)',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Send your challenge code so a friend plays the exact same 7 questions, or paste theirs below.',
                style: theme.textTheme.bodySmall?.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: myDuelCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Copied Duel Code: $myDuelCode'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.share_rounded, size: 17),
                      label: Text('Copy $myDuelCode'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _duelCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Enter code e.g. DUEL-4829-5',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final parsed = AppController.parseDuelCode(_duelCtrl.text);
                      if (parsed == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Use format DUEL-1234-5'),
                          ),
                        );
                        return;
                      }
                      _duelCtrl.clear();
                      _launchSeededDuel(
                        opponentName: 'Friend #${parsed.seed}',
                        seed: parsed.seed,
                        targetScore: parsed.targetScore,
                      );
                    },
                    child: const Text('Accept Duel'),
                  ),
                ],
              ),
              if (state.friendDuels.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text('Recent Mini-Duels', style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                for (final d in state.friendDuels.take(3))
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(context).push(
                      KnowPageRoute(
                        builder: (_) => DuelComparisonScreen(
                          duel: d,
                          onRematch: () => _launchSeededDuel(
                            opponentName: d.opponentName,
                            seed: (d.seed * 31 + 7) % 9000 + 1000,
                            targetScore: d.friendScore,
                          ),
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'vs ${d.opponentName} · ${d.myScore}/${d.totalQuestions} vs ${d.friendScore}/${d.totalQuestions}',
                              style: theme.textTheme.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: d.isWin
                                  ? c.emeraldSoft
                                  : (d.isTie ? c.primarySoft : c.amberSoft),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              d.isWin ? 'Won · View' : (d.isTie ? 'Tie · View' : 'View'),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: d.isWin
                                    ? c.emerald
                                    : (d.isTie ? c.primary : c.amber),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );

        return [
          questHero,
          const SizedBox(height: 14),
          inviteCard,
          const SizedBox(height: 14),
          duelCard,
          const SizedBox(height: 18),
          if (twoCol)
            KnowEntrance(
              delayMs: 80,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: circleSection),
                  const SizedBox(width: 18),
                  Expanded(child: leagueSection),
                ],
              ),
            )
          else ...[
            KnowEntrance(delayMs: 80, child: circleSection),
            const SizedBox(height: 18),
            KnowEntrance(delayMs: 120, child: leagueSection),
          ],
        ];
      },
    );
  }
}
