import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';
import '../../monetization/domain/ad_policy_guard.dart';

/// Clean, easy-to-scan Settings screen with plain words for every age group.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);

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
                title: const Text('Big Text Mode'),
                subtitle: const Text('Larger letters and no timer'),
                value: state.comfortMode,
                onChanged: controller.toggleComfortMode,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Sound Effects'),
                subtitle: const Text('Play sounds when you tap or answer'),
                value: state.soundEnabled,
                onChanged: controller.toggleSound,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Darker screen for night or bright rooms'),
                value: state.darkMode,
                onChanged: controller.toggleDarkMode,
              ),
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Goal',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Games to play each day',
                      style: theme.textTheme.bodyMedium,
                    ),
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
        const KnowSectionHeader(label: 'Privacy & Data'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: _SettingsIcon(
                  icon: Icons.verified_outlined,
                  color: c.emerald,
                  softColor: c.emeraldSoft,
                ),
                title: const Text('Daily Free Games'),
                subtitle: Text(
                  state.ageBand.isMinor
                      ? '3 free games every day • No ads'
                      : '3 free games every day',
                ),
              ),
              const Divider(),
              ListTile(
                leading: _SettingsIcon(
                  icon: Icons.help_outline_rounded,
                  color: c.primary,
                  softColor: c.primarySoft,
                ),
                title: const Text('How to use KnowIQ?'),
                subtitle: const Text('See the quick 3-step guide'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showKnowGuideSheet(context),
              ),
              const Divider(),
              ListTile(
                leading: _SettingsIcon(
                  icon: Icons.widgets_outlined,
                  color: c.amber,
                  softColor: c.amberSoft,
                ),
                title: const Text('Home Screen Widget'),
                subtitle: const Text('See your streak on your home screen'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showWidgetGuide(context),
              ),
              const Divider(),
              ListTile(
                leading: _SettingsIcon(
                  icon: Icons.policy_outlined,
                  color: c.primary,
                  softColor: c.primarySoft,
                ),
                title: const Text('Privacy Policy'),
                subtitle: const Text('Your data stays on this phone'),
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          state.useAlternateIcon
                              ? BrandTokens.altLogoAsset
                              : BrandTokens.primaryLogoAsset,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.psychology_rounded,
                            size: 46,
                            color: c.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Settings',
                                style: theme.textTheme.headlineMedium),
                            const SizedBox(height: 2),
                            Text(
                              'Age ${state.userAge ?? "--"} • ${state.ageBand.label}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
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

  void _showWidgetGuide(BuildContext context) {
    showKnowDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Home Screen Widget'),
        content: const Text(
          '• Android: Long-press the KnowIQ? app icon on your home screen and tap Widgets.\n\n'
          '• iPhone: Long-press your home screen, tap "+", and search for KnowIQ?.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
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
            '1. Stored on your device: Your age group, scores, streak, and settings stay on your phone. Nothing is uploaded to an account.\n\n'
            '2. No personal permissions: KnowIQ? never asks for your camera, mic, location, contacts, or photos.\n\n'
            '3. Ads & Age Rules (Current: ${band.label}):\n'
            '• Under 13: Zero ads.\n'
            '• Ages 13–17: Limited non-personalized settings; no rewarded video ads.\n'
            '• Ages 18+: Optional ad consent choices via Google UMP.\n\n'
            '4. Delete anytime: Tap "Reset All Data" in Settings to wipe everything.\n\n'
            '5. Note: ${BrandTokens.clinicalDisclaimer}',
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

class _SettingsIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color softColor;

  const _SettingsIcon({
    required this.icon,
    required this.color,
    required this.softColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
