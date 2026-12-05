import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../../core/widgets/know_tab_scaffold.dart';
import '../../app_state/app_controller.dart';
import '../../monetization/domain/ad_policy_guard.dart';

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

  @override
  void dispose() {
    _inviteCtrl.dispose();
    super.dispose();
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

    final leagueEntries = [
      (name: 'Aman', xp: 340, me: false),
      (
        name: state.userName ?? 'You',
        xp: state.totalXp.clamp(40, 9999),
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
            else
              KnowSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < state.friendsList.length; i++) ...[
                      Builder(builder: (context) {
                        final f = state.friendsList[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c.primarySoft,
                                  border: Border.all(
                                    color: c.primary.withValues(alpha: 0.35),
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  f.nickname[0].toUpperCase(),
                                  style: TextStyle(
                                    color: c.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      f.nickname,
                                      style: theme.textTheme.titleMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${f.sharedStreakDays}d streak · ${f.weeklySessions}/wk',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: c.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: f.nudgedToday
                                    ? null
                                    : () => ctrl.nudgeFriend(f.id),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: f.nudgedToday
                                        ? c.emeraldSoft
                                        : c.primarySoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        f.nudgedToday
                                            ? Icons.check_rounded
                                            : Icons.waving_hand_rounded,
                                        size: 14,
                                        color: f.nudgedToday
                                            ? c.emerald
                                            : c.primary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        f.nudgedToday
                                            ? 'Cheered'
                                            : AppStrings.tr(lang, 'Cheer'),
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
                              const SizedBox(width: 4),
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () => ctrl.blockOrRemoveFriend(f.id),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(Icons.close_rounded,
                                      size: 16, color: c.textSecondary),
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
                          child: Text('Violet League · Top 10 advance',
                              style: theme.textTheme.titleMedium),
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
                            '3d left',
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
                              const SizedBox(width: 12),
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

        return [
          questHero,
          const SizedBox(height: 14),
          inviteCard,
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
