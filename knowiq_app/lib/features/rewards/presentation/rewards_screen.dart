import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../growth/presentation/success_story.dart';
import '../../monetization/domain/ad_policy_guard.dart';

/// Dedicated Rewards & Social Sharing Studio tab.
class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  String _shareFormat = '9:16 Story';
  String _selectedMilestone = 'Daily Goal Complete';

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final canShare = AdPolicyGuard.canAccessSocialFeatures(state.ageBand);
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: canPop ? AppBar(title: const Text('Badges & Share Card')) : null,
      body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: BrandTokens.maxDesktopContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rewards & Growth',
                            style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Meaningful milestones without guilt or spam.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  KnowProgressRing(
                    progress: state.levelProgress,
                    size: 58,
                    color: c.primary,
                    center: Text(
                      'L${state.currentLevel}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: c.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c.primary, const Color(0xFF5339C9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
                ),
                child: Row(
                  children: [
                    const KnowLogo(
                      size: 56,
                      variant: KnowLogoVariant.iconOnly,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level ${state.currentLevel} · ${state.totalXp} XP',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${state.xpToNextLevel} XP until Level ${state.currentLevel + 1}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 10),
                          KnowAnimatedProgressBar(
                            value: state.levelProgress,
                            height: 8,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            color: c.secondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const KnowSectionHeader(label: 'Weekly Consistency'),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${state.streakDays}-day streak',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${state.streakFreezes} freeze ready',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: c.emerald,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (i) {
                        final done = state.weekCompletion[i];
                        return Expanded(
                          child: Column(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done ? c.secondary : c.surfaceSubtle,
                                  border: Border.all(
                                    color: done ? c.emerald : c.border,
                                  ),
                                ),
                                child: Icon(
                                  done
                                      ? Icons.check_rounded
                                      : Icons.circle_outlined,
                                  size: 15,
                                  color: done ? c.secondaryInk : c.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                weekDays[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const KnowSectionHeader(label: "Today's Mini-Quests"),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Column(
                  children: [
                    for (var i = 0; i < state.dailyQuests.length; i++) ...[
                      Builder(builder: (_) {
                        final q = state.dailyQuests[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: q.done
                              ? KnowAnimatedCheckmark(
                                  size: 22,
                                  color: c.emerald,
                                  showRing: true,
                                  strokeWidth: 2.2,
                                )
                              : Icon(
                                  Icons.radio_button_unchecked_rounded,
                                  color: c.textSecondary,
                                ),
                          title: Text(
                            q.title,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              decoration: q.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          trailing: Chip(
                            label: Text('+${q.bonusXp} XP'),
                            backgroundColor:
                                q.done ? c.emeraldSoft : c.surfaceSubtle,
                            visualDensity: VisualDensity.compact,
                          ),
                        );
                      }),
                      if (i < state.dailyQuests.length - 1)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const KnowSectionHeader(label: 'Streak Forgiveness & Pause'),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    if (state.canRepairStreak) ...[
                      Row(
                        children: [
                          Icon(Icons.healing_rounded, color: c.amber),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Broken Streak Repair Ready (48h window)',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  state.brokenStreakDays > 0
                                      ? 'Restore your ${state.brokenStreakDays}-day streak right now.'
                                      : 'Repair your missed day right now.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () {
                              ref
                                  .read(appControllerProvider.notifier)
                                  .repairStreak();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Streak repaired! Welcome back.'),
                                ),
                              );
                            },
                            child: const Text('Repair'),
                          ),
                        ],
                      ),
                      const Divider(height: 22),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        state.isStreakPaused
                            ? Icons.pause_circle_filled_rounded
                            : Icons.beach_access_rounded,
                        color: state.isStreakPaused ? c.amber : c.primary,
                      ),
                      title: const Text('Holiday / Illness Pause (up to 14 days)'),
                      subtitle: Text(
                        state.isStreakPaused
                            ? 'Streak safely paused — your progress is waiting whenever you return.'
                            : 'Take a break anytime without losing your streak.',
                      ),
                      value: state.isStreakPaused,
                      onChanged: (_) => ref
                          .read(appControllerProvider.notifier)
                          .toggleStreakPause(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const KnowSectionHeader(label: 'Achievement Badges'),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 680 ? 3 : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.achievements.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: state.comfortMode ? 172 : 146,
                    ),
                    itemBuilder: (_, i) {
                      final b = state.achievements[i];
                      return KnowSurfaceCard(
                        onTap: () {
                          setState(() => _selectedMilestone = b.title);
                          showKnowDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(b.title),
                              content: Text(
                                '${b.subtitle}\n\nStatus: ${b.unlocked ? "Unlocked" : "In progress"}',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                        color: b.unlocked ? c.primarySoft : c.surface,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  b.unlocked
                                      ? Icons.workspace_premium_rounded
                                      : Icons.lock_outline_rounded,
                                  color: b.unlocked ? c.primary : c.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    b.category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  b.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                if (!b.unlocked && b.progressLabel.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: b.progress,
                                      minHeight: 5,
                                      backgroundColor: c.surfaceSubtle,
                                      color: c.primary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 22),
              const KnowSectionHeader(label: 'Share Your Progress'),
              const SizedBox(height: 10),
              if (!canShare)
                KnowSurfaceCard(
                  color: c.emeraldSoft,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.verified_user_rounded, color: c.emerald),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Privacy protection: Social sharing is turned off for under-13 profiles.',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                )
              else
                KnowSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: ['9:16 Story', '1:1 Square', '4:5 Portrait']
                            .map((fmt) => ChoiceChip(
                                  label: Text(fmt.split(' ').last),
                                  selected: _shareFormat == fmt,
                                  onSelected: (_) =>
                                      setState(() => _shareFormat = fmt),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: _shareFormat == '9:16 Story' ? 236 : 272,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [c.primary, const Color(0xFF3E289E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            const KnowLogo(
                              size: 26,
                              variant: KnowLogoVariant.monochromeLight,
                            ),
                            const SizedBox(height: 12),
                            KnowAvatar(
                              config: state.avatarConfig,
                              displayName: state.userName ?? 'Explorer',
                              photoBase64: state.activePhotoBase64,
                              size: 54,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _selectedMilestone,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${state.sessionsCompleted} ${state.sessionsCompleted == 1 ? 'game' : 'games'} · ${state.totalXp} XP',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.86),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: c.secondary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                BrandTokens.tagline,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: c.secondaryInk,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: () => showSuccessStory(
                              context,
                              state,
                              result: _selectedMilestone,
                              activity: '$_shareFormat Card',
                            ),
                            icon: const Icon(Icons.image_outlined),
                            label: const Text('Save / Share Image'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final text =
                                  '$_selectedMilestone on KnowIQ? (${state.sessionsCompleted} games · ${state.totalXp} XP · ${state.streakDays}d streak)';
                              await Clipboard.setData(ClipboardData(text: text));
                              var shared = false;
                              try {
                                final res = await SharePlus.instance.share(
                                  ShareParams(
                                    text: text,
                                    title: 'KnowIQ? Milestone',
                                  ),
                                );
                                shared =
                                    res.status != ShareResultStatus.unavailable;
                              } catch (_) {
                                shared = false;
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      shared
                                          ? 'Shared milestone summary!'
                                          : 'Copied milestone summary to clipboard.',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.ios_share_rounded, size: 18),
                            label: const Text('Copy Summary'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
