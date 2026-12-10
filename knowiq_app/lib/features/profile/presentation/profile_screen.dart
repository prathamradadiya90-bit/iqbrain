import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sound_fx_service.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../../core/widgets/know_tab_scaffold.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../gamification/presentation/collection_screen.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../onboarding/presentation/interactive_tutorial_screen.dart';
import '../../rewards/presentation/rewards_screen.dart';

/// World-class Bento-style Profile, Personal Identity, Accessibility & Settings Hub.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);
    final lang = state.interfaceLang;
    final unlockedBadges = state.achievements.where((a) => a.unlocked).length;

    Widget iconBadge(IconData icon, Color fg, Color bg) {
      return Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: fg, size: 20),
      );
    }

    Widget bentoStatTile({
      required IconData icon,
      required Color fg,
      required Color bg,
      required String value,
      required String label,
      VoidCallback? onTap,
    }) {
      return KnowInteractiveSurface(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            iconBadge(icon, fg, bg),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget quickToggleTile({
      required IconData icon,
      required Color accent,
      required Color accentSoft,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) {
      final activeInk =
          accent.computeLuminance() > 0.179 ? c.secondaryInk : Colors.white;
      return KnowInteractiveSurface(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(18),
        color: value ? accentSoft.withValues(alpha: 0.45) : c.surface,
        border: Border.all(
          color: value ? accent.withValues(alpha: 0.55) : c.border,
          width: value ? 1.5 : 1.0,
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                iconBadge(
                  icon,
                  value ? activeInk : accent,
                  value ? accent : accentSoft,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: value ? accent : c.surfaceSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        value ? 'ON' : 'OFF',
                        style: TextStyle(
                          color: value ? activeInk : c.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    final displayCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KnowSectionHeader(label: AppStrings.tr(lang, 'Display & Sound')),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: quickToggleTile(
                  icon: state.darkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  accent: c.primary,
                  accentSoft: c.primarySoft,
                  title:
                      '${AppStrings.themeDark(lang)} / ${AppStrings.themeLight(lang)}',
                  subtitle: state.darkMode ? 'Dark' : 'Light',
                  value: state.darkMode,
                  onChanged: controller.toggleDarkMode,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: quickToggleTile(
                  icon: Icons.text_fields_rounded,
                  accent: c.orchid,
                  accentSoft: c.orchidSoft,
                  title: AppStrings.tr(lang, 'Big Text Mode'),
                  subtitle: AppStrings.tr(lang, 'Larger text and no timer'),
                  value: state.comfortMode,
                  onChanged: controller.toggleComfortMode,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: quickToggleTile(
                  icon: Icons.contrast_rounded,
                  accent: c.emerald,
                  accentSoft: c.emeraldSoft,
                  title: AppStrings.tr(lang, 'High Contrast'),
                  subtitle: AppStrings.tr(lang, 'Stronger borders and text'),
                  value: state.highContrast,
                  onChanged: (v) =>
                      controller.updateAccessibility(highContrast: v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: quickToggleTile(
                  icon: state.soundEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  accent: c.amber,
                  accentSoft: c.amberSoft,
                  title: AppStrings.tr(lang, 'Sound Effects'),
                  subtitle:
                      AppStrings.tr(lang, 'Play tones on taps and answers'),
                  value: state.soundEnabled,
                  onChanged: (v) {
                    controller.toggleSound(v);
                    if (v) {
                      SoundFxService.playAnswerFeedback(
                        isCorrect: true,
                        soundEnabled: true,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: quickToggleTile(
                  icon: Icons.vibration_rounded,
                  accent: c.primary,
                  accentSoft: c.primarySoft,
                  title: AppStrings.tr(lang, 'Haptic Feedback'),
                  subtitle: AppStrings.tr(lang, 'Subtle tactile tap response'),
                  value: state.hapticsEnabled,
                  onChanged: (v) {
                    controller.updateAccessibility(hapticsEnabled: v);
                    if (v) SoundFxService.tapSelection(soundEnabled: false);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: quickToggleTile(
                  icon: Icons.celebration_rounded,
                  accent: c.emerald,
                  accentSoft: c.emeraldSoft,
                  title: AppStrings.tr(lang, 'Celebrations'),
                  subtitle: AppStrings.tr(lang, 'Confetti & milestone bursts'),
                  value: state.celebrationEffectsEnabled,
                  onChanged: (v) => controller.updateAccessibility(
                    celebrationEffectsEnabled: v,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            secondary: iconBadge(
              Icons.motion_photos_off_rounded,
              c.primary,
              c.primarySoft,
            ),
            title: Text(AppStrings.tr(lang, 'Reduced Motion')),
            subtitle: Text(
              AppStrings.tr(lang, 'Minimize transitions and particle effects'),
            ),
            value: state.reducedMotion,
            onChanged: (v) =>
                controller.updateAccessibility(reducedMotion: v),
          ),
        ),
        const SizedBox(height: 12),
        KnowSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  iconBadge(Icons.translate_rounded, c.primary, c.primarySoft),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${AppStrings.tr(lang, 'Language')} · ${AppStrings.findLanguage(lang).native}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: AppStrings.supportedLanguages
                        .any((l) => l.code == state.interfaceLang)
                    ? state.interfaceLang
                    : 'en',
                isExpanded: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    questionLang: val == 'hi' ? 'hi' : 'en',
                  );
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question Bank Language',
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          'Puzzles are translated in English & हिन्दी (other UI languages use English questions).',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'hi', label: Text('हिन्दी')),
                ],
                selected: {state.questionLang == 'hi' ? 'hi' : 'en'},
                onSelectionChanged: (sel) =>
                    controller.setLanguages(questionLang: sel.first),
              ),
              const SizedBox(height: 18),
              Text(
                AppStrings.tr(lang, 'Daily Goal (Max 3 Tests / 24h)'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 3),
              Text(
                AppStrings.tr(lang, 'Tests to complete each 24-hour cycle'),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('1 / day')),
                    ButtonSegment(value: 2, label: Text('2 / day')),
                    ButtonSegment(value: 3, label: Text('3 / day')),
                  ],
                  selected: {state.dailyGoal},
                  onSelectionChanged: (sel) =>
                      controller.setDailyGoal(sel.first),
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
        KnowSectionHeader(label: AppStrings.tr(lang, 'Account & Safety')),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.notifications_outlined, c.primary, c.primarySoft),
                title: Text(AppStrings.tr(lang, 'Notifications & Reminders')),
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
              if (state.ageBand.isMinor) ...[
                const Divider(),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(Icons.family_restroom_rounded, c.emerald,
                      c.emeraldSoft),
                  title: const Text('Family & Parental Controls'),
                  subtitle: const Text('Child safety & screen-time cap'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FamilyControlsScreen(),
                    ),
                  ),
                ),
              ],
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.military_tech_rounded, c.primary, c.primarySoft),
                title: const Text('Collectibles, Frames & Themes'),
                subtitle: Text(
                    'Ch.${state.highestUnlockedChapter}/10 crests · Equip avatar frames & palettes'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(builder: (_) => const CollectionScreen()),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.workspace_premium_outlined, c.amber, c.amberSoft),
                title: const Text('Plan & Practice Limits'),
                subtitle: const Text('Free plan · All practice modes included'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PremiumPlansScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.explore_outlined, c.orchid, c.orchidSoft),
                title: Text(AppStrings.tr(lang, 'How KnowIQ? works')),
                subtitle: const Text('Quick 3-step guide'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showKnowGuideSheet(context),
              ),
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.school_outlined, c.primary, c.primarySoft),
                title: const Text('Replay Interactive Tutorial'),
                subtitle: const Text('5-step hands-on practice walkthrough'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  KnowPageRoute(
                    builder: (_) =>
                        const InteractiveTutorialScreen(isReplay: true),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.tips_and_updates_outlined, c.primary, c.primarySoft),
                title: Text(AppStrings.resetExerciseTipsTitle(lang)),
                subtitle: Text(AppStrings.resetExerciseTipsSub(lang)),
                trailing: const Icon(Icons.refresh_rounded),
                onTap: () {
                  ref.read(appControllerProvider.notifier).resetMechanicTips();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.resetExerciseTipsSub(lang)),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.policy_outlined, c.textPrimary, c.surfaceSubtle),
                title: Text(AppStrings.tr(lang, 'Privacy Policy')),
                subtitle: const Text('Your data stays on this device'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showPrivacyPolicy(context, state.ageBand),
              ),
              if (!state.ageBand.isMinor) ...[
                const Divider(),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(Icons.privacy_tip_outlined, c.textPrimary,
                      c.surfaceSubtle),
                  title: Text(AppStrings.tr(lang, 'Ad Preferences')),
                  subtitle: const Text('Manage UMP privacy & ad choices'),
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
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.backup_outlined, c.primary, c.primarySoft),
                title: const Text('Export Progress Backup'),
                subtitle: const Text(
                    'Save a portable backup file before switching phones'),
                trailing: const Icon(Icons.download_rounded),
                onTap: () async {
                  final jsonStr = controller.exportProfileBackupJson();
                  final bytes = Uint8List.fromList(utf8.encode(jsonStr));
                  try {
                    final saved = await FilePicker.saveFile(
                      fileName: 'knowiq-backup.json',
                      bytes: bytes,
                      mimeType: 'application/json',
                    );
                    if (!context.mounted) return;
                    if (saved != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Backup saved as knowiq-backup.json.'),
                        ),
                      );
                    }
                  } catch (_) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not export backup file.'),
                      ),
                    );
                  }
                },
              ),
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.restore_page_outlined, c.emerald, c.emeraldSoft),
                title: const Text('Restore Progress Backup'),
                subtitle: const Text('Import a saved knowiq-backup.json file'),
                trailing: const Icon(Icons.upload_file_rounded),
                onTap: () async {
                  try {
                    final file = await FilePicker.pickFile(
                      type: FileType.custom,
                      allowedExtensions: ['json'],
                    );
                    if (file == null) return;
                    final raw = utf8.decode(await file.readAsBytes());
                    final ok = await controller.importProfileBackupJson(raw);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Progress restored from backup!'
                              : 'Invalid KnowIQ? backup file.',
                        ),
                      ),
                    );
                  } catch (_) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not read backup file.'),
                      ),
                    );
                  }
                },
              ),
              const Divider(),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: iconBadge(
                    Icons.delete_forever_rounded, c.danger, c.errorSoft),
                title: Text(
                  AppStrings.tr(lang, 'Reset All Data'),
                  style: TextStyle(color: c.danger, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                    'Erase scores, skill progress, streak, mistakes & local settings'),
                onTap: () async {
                  final confirm = await showKnowDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Reset all local data?'),
                      content: const Text(
                        'This permanently erases your local profile, practice history, skill estimates, streaks, achievements, mistakes queue, and preferences from this device. This cannot be undone.',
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
                          child: const Text('Delete Local Data'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await controller.deleteAllLocalData();
                  }
                },
              ),
              const Divider(),
              const ListTile(
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Text('App Version'),
                subtitle: Text('KnowIQ? v1.0.0+2 · Local-First Edition'),
              ),
            ],
          ),
        ),
      ],
    );

    return KnowEraTabScaffold(
      sessionsCompleted: state.sessionsCompleted,
      isDark: state.darkMode,
      childrenBuilder: (context, w, twoCol, chapter, unitAccent) {
        final identityHero = KnowEntrance(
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
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        AppStrings.tr(lang, 'Profile & Settings'),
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
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const IdentityEditorScreen(),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_rounded,
                                size: 14, color: Colors.white),
                            const SizedBox(width: 5),
                            Text(
                              AppStrings.tr(lang, 'Edit'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                      child: KnowAvatar(
                        config: state.avatarConfig,
                        displayName: state.userName ?? 'Explorer',
                        photoBase64: state.activePhotoBase64,
                        size: 64,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.userName ?? 'KnowIQ? Explorer',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${state.userCountry ?? "Global"} · ${state.userGender ?? "Explorer"} · Age ${state.userAge ?? "--"}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: c.secondary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              state.tryEconomy.isPremium
                                  ? 'Lv.${state.currentLevel} · KnowIQ? Plus'
                                  : 'Lv.${state.currentLevel} · ${KnowAvatarConfig.frameSpecs[state.avatarConfig.photoTintIndex % KnowAvatarConfig.frameSpecs.length].name}',
                              style: TextStyle(
                                color: c.secondaryInk,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                              ),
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
        );

        final bentoStats = KnowEntrance(
          delayMs: 40,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: bentoStatTile(
                      icon: Icons.local_fire_department_rounded,
                      fg: c.amber,
                      bg: c.amberSoft,
                      value: '${state.streakDays}d',
                      label: AppStrings.tr(lang, 'Streak'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const RewardsScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: bentoStatTile(
                      icon: Icons.bolt_rounded,
                      fg: c.primary,
                      bg: c.primarySoft,
                      value: '${state.totalXp}',
                      label: 'XP',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: bentoStatTile(
                      icon: Icons.emoji_events_rounded,
                      fg: c.emerald,
                      bg: c.emeraldSoft,
                      value: '$unlockedBadges/${state.achievements.length}',
                      label: AppStrings.tr(lang, 'Badges & Streak Calendar'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const RewardsScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: bentoStatTile(
                      icon: Icons.favorite_rounded,
                      fg: c.danger,
                      bg: c.errorSoft,
                      value: '${state.tryEconomy.heartsRemaining}/5',
                      label: 'Hearts',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        return [
          identityHero,
          const SizedBox(height: 14),
          bentoStats,
          const SizedBox(height: 20),
          if (twoCol)
            KnowEntrance(
              delayMs: 80,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: displayCard),
                  const SizedBox(width: 18),
                  Expanded(child: accountCard),
                ],
              ),
            )
          else ...[
            KnowEntrance(delayMs: 80, child: displayCard),
            const SizedBox(height: 18),
            KnowEntrance(delayMs: 120, child: accountCard),
          ],
        ];
      },
    );
  }

  void _showPrivacyPolicy(BuildContext context, AgeBand band) {
    showKnowDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: SingleChildScrollView(
          child: Text(
            '1. Local-First Storage: Your age band, practice scores, streaks, mistakes queue, and settings stay strictly on this device. No account or cloud sync is required.\n\n'
            '2. Child Safety: Under-13 and unknown-age profiles have no open chat, no public leaderboards, and no share cards.\n\n'
            '3. Advertising & Consent (Current: ${band.label}):\n'
            '• Unknown age: Ad requests remain paused until age preferences are confirmed.\n'
            '• Under 13: Strictly contextual child-safe ad configuration behind a Parent Gate (max 2 rewarded heart refills/day).\n'
            '• Ages 13–17: Contextual, non-personalised ads only (no behavioural profiling).\n'
            '• Ages 18+: Contextual by default; optional UMP privacy choices under Ad Preferences.\n\n'
            '4. Delete Anytime: Tap "Reset All Data" in Profile & Settings to permanently erase all local data from this device.\n\n'
            '5. Practice Framing: ${BrandTokens.clinicalDisclaimer}',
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
