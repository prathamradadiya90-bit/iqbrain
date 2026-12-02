import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../monetization/domain/ad_policy_guard.dart';

/// Complete Profile, Personal Identity, Accessibility, Family, Premium & Settings Hub.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);

    final profileCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Personal Identity'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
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
                          '${state.ageTier.title} (${state.ageTier.range}) · Level ${state.currentLevel} · ${state.totalXp} XP',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const IdentityEditorScreen(),
                      ),
                    ),
                    child: const Text('Edit'),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.auto_awesome_outlined, size: 20),
                      title: const Text('Learning Style',
                          style: TextStyle(fontSize: 12)),
                      subtitle: Text(
                        state.learningPreference,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.translate_rounded, size: 20),
                      title:
                          const Text('Language', style: TextStyle(fontSize: 12)),
                      subtitle: Text(
                        state.userLanguage ?? 'English',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    final displayCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Appearance & Accessibility'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Deep Ink theme for comfortable viewing'),
                value: state.darkMode,
                onChanged: controller.toggleDarkMode,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Big Text Mode'),
                subtitle: const Text('Larger letters and no timer'),
                value: state.comfortMode,
                onChanged: controller.toggleComfortMode,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('High Contrast'),
                subtitle: const Text('Stronger borders and text emphasis'),
                value: state.highContrast,
                onChanged: (v) =>
                    controller.updateAccessibility(highContrast: v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Reduced Motion'),
                subtitle: const Text('Minimize screen and button animations'),
                value: state.reducedMotion,
                onChanged: (v) =>
                    controller.updateAccessibility(reducedMotion: v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Audio Guidance'),
                subtitle: const Text('Spoken cues for early & 60+ learners'),
                value: state.audioGuidance,
                onChanged: (v) =>
                    controller.updateAccessibility(audioGuidance: v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Sound Effects'),
                subtitle: const Text('Play gentle tones when you tap or answer'),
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
                    Text('Daily Goal', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Games to play each day',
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
        const KnowSectionHeader(label: 'Safety, Support & Extras'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.notifications_outlined, color: c.primary),
                title: const Text('Notifications & Reminders'),
                subtitle: Text(state.remindersEnabled
                    ? 'Daily at ${state.reminderHour}:00'
                    : 'Paused'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationsCenterScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.family_restroom_rounded, color: c.emerald),
                title: const Text('Family & Parental Controls'),
                subtitle: const Text('Child safety defaults & screen-time cap'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const FamilyControlsScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.psychology_alt_outlined, color: c.primary),
                title: const Text('AI Brain Coach'),
                subtitle: const Text('Step-by-step puzzle explanations'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AiBrainCoachScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.workspace_premium_outlined, color: c.amber),
                title: const Text('KnowIQ? Plus Subscription'),
                subtitle: Text(state.tryEconomy.isPremium
                    ? 'Active (Plus Plan)'
                    : 'Free plan · 3 daily games'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PremiumPlansScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.verified_outlined),
                title: const Text('Daily Free Games'),
                subtitle: const Text('3 free games every day'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text('How KnowIQ? works'),
                subtitle: const Text('Quick 3-step training guide'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showKnowGuideSheet(context),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.view_quilt_outlined),
                title: const Text('System States Gallery'),
                subtitle: const Text('Loading, Empty, Error & Offline states'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SystemStatesGalleryScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.policy_outlined),
                title: const Text('Privacy Policy'),
                subtitle: const Text('Your data stays on this device'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showPrivacyPolicy(context, state.ageBand),
              ),
              if (!state.ageBand.isMinor) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Ad Preferences'),
                  subtitle: const Text('Manage ad choices'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await ref.read(adGatewayProvider).openPrivacyOptions();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Privacy preferences checked.'),
                        ),
                      );
                    }
                  },
                ),
              ],
              const Divider(),
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Change Age'),
                subtitle: const Text('Pick a different age profile'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  final ok = AdPolicyGuard.requiresParentalGate(state.ageBand)
                      ? await ParentalGateDialog.verify(
                          context,
                          purpose: 'change age',
                        )
                      : true;
                  if (ok && context.mounted) {
                    await controller.deleteAllLocalData();
                  }
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.delete_forever_rounded, color: c.danger),
                title: Text(
                  'Reset All Data',
                  style: TextStyle(color: c.danger, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Delete all scores and streak'),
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
          final twoCol = w >= 860;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: BrandTokens.maxDesktopContentWidth,
              ),
              child: ListView(
                padding: EdgeInsets.all(pad),
                children: [
                  Row(
                    children: [
                      const KnowLogo(
                        size: 40,
                        variant: KnowLogoVariant.iconOnly,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Profile & Settings',
                                style: theme.textTheme.headlineMedium),
                            Text(
                              'Age ${state.userAge ?? "--"} • ${state.ageTier.title}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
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
            '1. Stored on your device: Your age group, scores, streak, and settings stay locally on your device.\n\n'
            '2. Child Safety: Under-13 profiles have zero ads, no public profiles, and no open messaging.\n\n'
            '3. Ads & Age Rules (Current: ${band.label}):\n'
            '• Under 13: Zero ads.\n'
            '• Ages 13–17: No rewarded video ads; parent consent required for changes.\n'
            '• Ages 18+: Optional ad consent choices.\n\n'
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
