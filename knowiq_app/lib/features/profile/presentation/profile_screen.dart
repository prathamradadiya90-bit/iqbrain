import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../onboarding/presentation/interactive_tutorial_screen.dart';
import '../../rewards/presentation/rewards_screen.dart';

/// Complete Profile, Personal Identity, Accessibility, Family, Premium & Settings Hub.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);

    final profileCard = KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          KnowAvatar(
            config: state.avatarConfig,
            displayName: state.userName ?? 'Explorer',
            photoBase64: state.activePhotoBase64,
            size: 56,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.userName ?? 'KnowIQ? Explorer',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  '${state.userCountry ?? "Global"} · ${state.userGender ?? "Explorer"} · Age ${state.userAge ?? "--"}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Lv.${state.currentLevel} · ⚡ ${state.totalXp} XP · 🔥 ${state.streakDays}d · ❤️ ${state.tryEconomy.heartsRemaining}/5',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              KnowPageRoute(
                builder: (_) => const IdentityEditorScreen(),
              ),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );

    final displayCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Display & Sound'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: Text(
                    '${AppStrings.themeDark(state.interfaceLang)} / ${AppStrings.themeLight(state.interfaceLang)}'),
                subtitle: Text(state.darkMode
                    ? 'Dark Mode active — switch off for White Mode'
                    : 'White Mode active — switch on for Dark Mode'),
                value: state.darkMode,
                onChanged: controller.toggleDarkMode,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Big Text Mode'),
                subtitle: const Text('Larger text and no timer'),
                value: state.comfortMode,
                onChanged: controller.toggleComfortMode,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('High Contrast'),
                subtitle: const Text('Stronger borders and text'),
                value: state.highContrast,
                onChanged: (v) =>
                    controller.updateAccessibility(highContrast: v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Sound Effects'),
                subtitle: const Text('Play tones on taps and answers'),
                value: state.soundEnabled,
                onChanged: controller.toggleSound,
              ),
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Language = ${AppStrings.findLanguage(state.interfaceLang).name}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: AppStrings.supportedLanguages
                              .any((l) => l.code == state.interfaceLang)
                          ? state.interfaceLang
                          : 'en',
                      isExpanded: true,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.translate_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                      ),
                      items: [
                        for (final l in AppStrings.supportedLanguages)
                          DropdownMenuItem(
                            value: l.code,
                            child: Text(
                              l.code == 'en'
                                  ? 'English'
                                  : '${l.native} (${l.name})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (val) {
                        if (val == null) return;
                        controller.setLanguages(
                          interfaceLang: val,
                          questionLang: val,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Text('Daily Goal (Max 3 Tests / 24h)',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Tests to complete each 24-hour cycle',
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 1, label: Text('1 / day')),
                        ButtonSegment(value: 2, label: Text('2 / day')),
                        ButtonSegment(value: 3, label: Text('3 / day')),
                      ],
                      selected: {state.dailyGoal},
                      onSelectionChanged: (sel) =>
                          controller.setDailyGoal(sel.first),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final accountCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Account & Safety'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.emoji_events_outlined, color: c.primary),
                title: const Text('Badges, Streak Calendar & Share Card'),
                subtitle: Text(
                  '${state.achievements.where((a) => a.unlocked).length} badges · ${state.streakFreezes} freezes',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(builder: (_) => const RewardsScreen()),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Holiday / Illness Streak Pause (14 days)'),
                subtitle: Text(state.isStreakPaused
                    ? 'Active: your streak will not break while paused'
                    : 'Protect your streak when taking a break'),
                value: state.isStreakPaused,
                onChanged: (_) => controller.toggleStreakPause(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.notifications_outlined, color: c.primary),
                title: const Text('Notifications & Reminders'),
                subtitle: Text(state.remindersEnabled
                    ? 'Daily at ${state.reminderHour}:00'
                    : 'Paused'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(
                    builder: (_) => const NotificationsCenterScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.family_restroom_rounded, color: c.emerald),
                title: const Text('Family & Parental Controls'),
                subtitle: const Text('Child safety & screen-time cap'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(
                    builder: (_) => const FamilyControlsScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.workspace_premium_outlined, color: c.amber),
                title: const Text('KnowIQ? Plus Subscription'),
                subtitle: Text(state.tryEconomy.isPremium
                    ? 'Active (Plus Plan)'
                    : 'Free plan · 3 daily games'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(
                    builder: (_) => const PremiumPlansScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const KnowSectionHeader(label: 'Help & Privacy'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.play_circle_outline_rounded, color: c.primary),
                title: const Text('How to Use (Replay Tutorial)'),
                subtitle: const Text('Interactive 60-second walkthrough'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(
                    builder: (_) =>
                        const InteractiveTutorialScreen(isReplay: true),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.help_outline_rounded, color: c.textSecondary),
                title: const Text('Help Desk & Support'),
                subtitle: const Text('FAQs, report issues & scoring guide'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(
                    builder: (_) => const HelpDeskScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.policy_outlined, color: c.textSecondary),
                title: const Text('Privacy Policy'),
                subtitle: const Text('Your data stays on this device'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showPrivacyPolicy(context, state.ageBand),
              ),
              if (!state.ageBand.isMinor) ...[
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.privacy_tip_outlined, color: c.textSecondary),
                  title: const Text('Ad Preferences'),
                  subtitle: const Text('Manage ad choices'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await ref.read(adGatewayProvider).openPrivacyOptions();
                    if (context.mounted) {
                      showKnowToast(
                        context,
                        message: 'Privacy preferences checked.',
                        kind: KnowToastKind.success,
                      );
                    }
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(Icons.delete_forever_rounded, color: c.danger),
            title: Text(
              'Reset All Data',
              style: TextStyle(color: c.danger, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Delete all scores, age & streak'),
            onTap: () async {
              final confirm = await showKnowDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset all data?'),
                  content: const Text(
                    'This deletes your scores, streak, and settings from this device.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text(BrandTokens.neutralDismissLabel),
                    ),
                    FilledButton(
                      style:
                          FilledButton.styleFrom(backgroundColor: c.danger),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await controller.deleteAllLocalData();
              }
            },
          ),
        ),
      ],
    );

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
                  Text('Profile & Settings',
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  profileCard,
                  const SizedBox(height: 18),
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: displayCard),
                        const SizedBox(width: 18),
                        Expanded(child: accountCard),
                      ],
                    )
                  else ...[
                    displayCard,
                    const SizedBox(height: 18),
                    accountCard,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context, AgeBand band) {
    showKnowDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: SingleChildScrollView(
          child: Text(
            '1. Stored on your device: Your age band, progress, and settings stay locally on your device (with optional sync when enabled).\n\n'
            '2. Child Safety: Under-13 profiles have no open chat, no public leaderboards, and no share cards. Nicknames are used instead of real names.\n\n'
            '3. Child-Safe Contextual Ads (Current: ${band.label}):\n'
            '• Under 13 & unknown: Child-safe contextual ads only; extra-try ads and any ad links sit behind a Parent Gate (max 2 extra tries/day).\n'
            '• Ages 13–17: Contextual, non-personalised ads only (no behavioural monitoring).\n'
            '• Ages 18+: Contextual by default; optional consent choices.\n'
            '• KnowIQ? Plus removes all ads.\n\n'
            '4. Delete anytime: Tap "Reset All Data" to wipe everything.\n\n'
            '5. Scientific Honesty: ${BrandTokens.clinicalDisclaimer}',
            style: Theme.of(ctx).textTheme.bodyLarge,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
