import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';
import '../../monetization/domain/ad_policy_guard.dart';

/// Responsive Profile, Accessibility, In-App Privacy Policy & Local Data Governance.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);

    final accessibilityCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Preferences & Accessibility'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Comfort Mode (50+ / Large Text)'),
                subtitle: const Text(
                  'Larger typography, high contrast borders, and untimed sessions.',
                ),
                value: state.comfortMode,
                onChanged: controller.toggleComfortMode,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Sound Chimes & Tones'),
                subtitle: const Text(
                  'Plays audio tones & gentle solve chimes (visuals always active).',
                ),
                value: state.soundEnabled,
                onChanged: controller.toggleSound,
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Night Dark Theme'),
                value: state.darkMode,
                onChanged: controller.toggleDarkMode,
              ),
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Session Goal',
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose how many short workouts count toward your daily habit bar.',
                      style:
                          theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 10),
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
              const Divider(),
              SwitchListTile(
                title: const Text('Glowing Brain Icon (Milestone Skin)'),
                subtitle: const Text('Preview alternate purple/gold icon'),
                value: state.useAlternateIcon,
                onChanged: controller.toggleAlternateIcon,
              ),
            ],
          ),
        ),
      ],
    );

    final widgetPreviewCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Home-Screen Widget Preview'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.heroBackground,
                  borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KnowIQ? Widget',
                        style: TextStyle(
                          color: c.heroForeground.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${state.streakDays} day streak',
                        style: TextStyle(
                          color: c.amber,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Tap to start today’s 2-min workout',
                        style: TextStyle(
                          color: c.heroForeground,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Icon(Icons.widgets_rounded, color: c.heroForeground, size: 28),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showWidgetGuide(context),
              icon: const Icon(Icons.add_to_home_screen_rounded, size: 18),
              label: const Text('Add widget guide (iOS / Android)'),
            ),
          ),
        ],
      ),
        ),
      ],
    );

    final planCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Session Allowance'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(Icons.verified_outlined, color: c.emerald),
            title: const Text('Plan & Try Economy'),
            subtitle: Text(
              state.ageBand.isMinor
                  ? 'Free Tier • 3 daily sessions • Strictly ad-free for minors'
                  : 'Free Tier • 3 daily sessions • Optional 18+ rewarded tries (${state.tryEconomy.rewardedTriesGrantedToday}/${TryEconomyState.maxRewardedExtraPerDay} used today)',
            ),
          ),
        ),
      ],
    );

    final privacyCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Privacy & Device Data'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
          ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: const Text('Privacy Policy & Data Disclosures'),
            subtitle: const Text(
              'View local storage details, SDK behavior, and age protections.',
            ),
            onTap: () => _showPrivacyPolicy(context, state.ageBand),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Ad Consent & Privacy Options'),
            subtitle: const Text(
              'Manage EEA GDPR / US State UMP consent preferences (18+ only).',
            ),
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
          const Divider(),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Change Age / Profile Band'),
            onTap: () async {
              final ok = AdPolicyGuard.requiresParentalGate(state.ageBand)
                  ? await ParentalGateDialog.verify(
                      context,
                      purpose: 'profile age settings',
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
              'Erase All Local Profile Data',
              style: TextStyle(color: c.danger, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'No remote account exists; permanently wipes local scores & streak.',
            ),
            onTap: () async {
              final confirm = await showKnowDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Erase all local data?'),
                  content: const Text(
                    'This permanently erases your local scores, streak, baseline, and age preferences from this device.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text(BrandTokens.neutralDismissLabel),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: c.danger),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Erase Everything'),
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
                            Text('Profile & Settings',
                                style: theme.textTheme.headlineMedium),
                            Text(
                              'Mode: ${state.ageBand.label} (Age ${state.userAge ?? "--"})',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              accessibilityCard,
                              const SizedBox(height: 14),
                              widgetPreviewCard,
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                              planCard,
                              const SizedBox(height: 14),
                              privacyCard,
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    accessibilityCard,
                    const SizedBox(height: 12),
                    widgetPreviewCard,
                    const SizedBox(height: 12),
                    planCard,
                    const SizedBox(height: 12),
                    privacyCard,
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
        title: const Text('Keep your streak in view'),
        content: const Text(
          '• Android 8.0+: Long-press the KnowIQ? app icon or tap Pin Widget when prompted.\n\n'
          '• iPhone / iPad: Long-press your Home Screen, tap "+", and search "KnowIQ?" (Small or Medium).',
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
        title: const Text('Privacy Policy & Disclosures'),
        content: SingleChildScrollView(
          child: Text(
            '1. On-Device Storage: Your age band, practice scores, streak, and accessibility preferences are stored locally on your device via SharedPreferences. KnowIQ? does not upload your cognitive results to a remote server.\n\n'
            '2. Permissions: KnowIQ? does NOT request location, camera, microphone, contacts, or photo permissions.\n\n'
            '3. Advertising & Age Routing (Current mode: ${band.label}):\n'
            '• Under-13 / unknown age: Google Mobile Ads SDK is never initialized; zero ads or ad identifiers are used.\n'
            '• Ages 13–17: Restricted non-personalized configuration; zero rewarded ads.\n'
            '• Ages 18+: Google UMP Consent runs before AdMob initialization for optional Rewarded Ads & non-game Banners.\n\n'
            '4. Data Erasure: Use "Erase All Local Profile Data" in Settings at any time to clear all stored data.\n\n'
            '5. Measurement Notice: ${BrandTokens.clinicalDisclaimer}',
            style: Theme.of(ctx).textTheme.bodyMedium,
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
