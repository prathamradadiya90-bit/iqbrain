import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../../core/widgets/know_tab_scaffold.dart';
import '../../app_state/app_controller.dart';
import '../../monetization/domain/ad_policy_guard.dart';

/// KnowIQ? v3.0 Friends & Optional Weekly Leagues tab (Section 11.5).
/// Disabled/protected for under-13 and unknown age profiles; cooperative by default;
/// offers a switch to turn off weekly leagues (low-pressure mode).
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
            title: 'Friends & Goals',
            subtitle: 'Private mode active for younger explorers.',
            icon: Icons.verified_user_rounded,
          ),
          const SizedBox(height: 16),
          KnowEntrance(
            delayMs: 40,
            child: KnowSurfaceCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_user_rounded,
                      size: 48, color: c.emerald),
                  const SizedBox(height: 12),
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

    return KnowEraTabScaffold(
      sessionsCompleted: state.sessionsCompleted,
      isDark: state.darkMode,
      childrenBuilder: (context, w, twoCol, chapter, unitAccent) {
        return [
          KnowEraHeroBanner(
            unitAccent: unitAccent,
            eyebrow: 'CH.${chapter.chapterIndex} · SOCIAL & GOALS',
            title: 'Friends & Goals',
            subtitle: 'Grow smarter together with calm shared goals.',
            icon: Icons.group_rounded,
          ),
          const SizedBox(height: 16),

          // Cooperative Weekly Goal
          KnowEntrance(
            delayMs: 40,
            child: KnowSurfaceCard(
              color: c.heroBackground,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                            'Weekly Team Goal',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(color: c.heroForeground),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: c.secondary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$coopSessions / $coopTarget sessions',
                            style: TextStyle(
                              color: c.secondaryInk,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    KnowAnimatedProgressBar(
                      value: (coopSessions / coopTarget).clamp(0.0, 1.0),
                      height: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      color: c.secondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      coopLeft == 0
                          ? 'Weekly goal reached together! Keep the streak alive.'
                          : '$coopLeft more sessions together to complete this week\'s goal.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: c.heroForeground.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

              // Invite Friend Card (friendly & simple)
              KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invite a Friend', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Share this simple code so friends can practice alongside you.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            state.inviteCode,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: c.primary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text: 'Join me on KnowIQ?! Use my invite code: ${state.inviteCode}',
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Friendly invite link copied!'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.share_rounded, size: 16),
                            label: const Text('Copy Invite'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inviteCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Friend name or code',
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
                          child: const Text('Join'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              const KnowSectionHeader(label: 'Friend Streaks'),
              const SizedBox(height: 10),
              if (state.friendsList.isEmpty)
                const KnowEmptyState(
                  icon: Icons.group_outlined,
                  title: 'No friends added yet',
                  subtitle: 'Share your invite code to practise together.',
                )
              else
                for (final f in state.friendsList)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: KnowSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: c.primarySoft,
                            child: Text(
                              f.nickname[0].toUpperCase(),
                              style: TextStyle(
                                color: c.primary,
                                fontWeight: FontWeight.w800,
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
                                  '${f.sharedStreakDays}🔥  ·  ${f.weeklySessions} this week',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: c.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: f.nudgedToday
                                ? null
                                : () => ctrl.nudgeFriend(f.id),
                            child: Text(f.nudgedToday ? 'Cheered' : 'Cheer'),
                          ),
                          IconButton(
                            tooltip: 'Remove',
                            onPressed: () => ctrl.blockOrRemoveFriend(f.id),
                            icon: Icon(Icons.more_vert_rounded,
                                color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),

              const SizedBox(height: 18),
              KnowSectionHeader(
                label: 'Optional Weekly League',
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
                          Text('3d left',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: c.primary)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final row in [
                        (rank: 1, name: 'Aman', xp: 340, me: false),
                        (
                          rank: 2,
                          name: state.userName ?? 'You',
                          xp: state.totalXp.clamp(40, 9999),
                          me: true
                        ),
                        (rank: 3, name: 'Priya', xp: 215, me: false),
                      ])
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: row.me ? c.primarySoft : c.surfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text('#${row.rank}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: row.me ? c.primary : c.textPrimary,
                                  )),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  row.name,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              Text('${row.xp} XP',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  )),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
        ];
      },
    );
  }
}
