import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../cognitive_engine/domain/question_item.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../profile/presentation/cartoon_photo.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Notifications & Reminders Center + Schedule preferences.
class NotificationsCenterScreen extends ConsumerWidget {
  const NotificationsCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications & Reminders'),
        actions: [
          TextButton(
            onPressed: ctrl.markNotificationsRead,
            child: const Text('Mark read'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const KnowSectionHeader(label: 'Notification Controls (Section 12.5)'),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('All Notifications'),
                      subtitle: Text(
                        state.ageBand.isChildOrUnknown
                            ? 'Under-13: reminders go to parent device only'
                            : 'Max 1 per day · 4 per week · Never guilt-tripping',
                      ),
                      value: state.notificationPrefs.masterEnabled,
                      onChanged: (v) => ctrl.updateNotificationPrefs(
                        state.notificationPrefs.copyWith(masterEnabled: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Daily Reminder'),
                      subtitle: Text(
                        '${state.reminderHour}:00 · "Your ${state.dailyMinutes} minutes are ready"',
                      ),
                      value: state.remindersEnabled,
                      onChanged: (v) {
                        ctrl.updateReminderSettings(enabled: v);
                        ctrl.updateNotificationPrefs(
                          state.notificationPrefs.copyWith(dailyReminder: v),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      title: const Text('Preferred Reminder Time'),
                      trailing: DropdownButton<int>(
                        value: [8, 12, 18, 21].contains(state.reminderHour)
                            ? state.reminderHour
                            : 18,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 8, child: Text('8:00 AM')),
                          DropdownMenuItem(value: 12, child: Text('12:00 PM')),
                          DropdownMenuItem(value: 18, child: Text('6:00 PM')),
                          DropdownMenuItem(value: 21, child: Text('9:00 PM')),
                        ],
                        onChanged: (h) {
                          if (h != null) ctrl.updateReminderSettings(hour: h);
                        },
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: Text(
                        state.ageBand == AgeBand.teen13To17
                            ? 'Quiet Hours (9:30 PM – 7:30 AM)'
                            : 'Quiet Hours (10:00 PM – 7:00 AM)',
                      ),
                      subtitle: const Text('Nothing is sent during quiet hours'),
                      value: state.quietHoursEnabled,
                      onChanged: (v) =>
                          ctrl.updateReminderSettings(quietHours: v),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Weekdays only'),
                      subtitle: const Text('Skip weekend reminders'),
                      value: state.notificationPrefs.weekdaysOnly,
                      onChanged: (v) => ctrl.updateNotificationPrefs(
                        state.notificationPrefs.copyWith(weekdaysOnly: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Streak at risk & Freeze updates'),
                      subtitle: const Text('Replaces daily reminder instead of doubling'),
                      value: state.notificationPrefs.streakAtRisk,
                      onChanged: (v) => ctrl.updateNotificationPrefs(
                        state.notificationPrefs.copyWith(streakAtRisk: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Mistakes revision & Weekly summary'),
                      subtitle: const Text('At most 2 revision nudges a week'),
                      value: state.notificationPrefs.mistakesRevision,
                      onChanged: (v) => ctrl.updateNotificationPrefs(
                        state.notificationPrefs.copyWith(
                          mistakesRevision: v,
                          weeklySummary: v,
                        ),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Daily KnowIQ Puzzle alert'),
                      subtitle: const Text('Opt-in alert when today’s shared puzzle goes live'),
                      value: state.notificationPrefs.dailyPuzzle,
                      onChanged: (v) => ctrl.updateNotificationPrefs(
                        state.notificationPrefs.copyWith(dailyPuzzle: v),
                      ),
                    ),
                    if (!state.ageBand.isMinor) ...[
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Offers & news (18+ opt-in)'),
                        subtitle: const Text('Separate opt-in; easy to unsubscribe anytime'),
                        value: state.notificationPrefs.promoOffers,
                        onChanged: (v) => ctrl.updateNotificationPrefs(
                          state.notificationPrefs.copyWith(promoOffers: v),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const KnowSectionHeader(label: 'Inbox'),
              const SizedBox(height: 10),
              if (state.dynamicNotifications.isEmpty)
                const KnowEmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'All caught up',
                  subtitle:
                      'Your gentle reminders and streak updates will appear here.',
                ),
              for (final item in state.dynamicNotifications) ...[
                KnowSurfaceCard(
                  color: item.unread ? c.primarySoft : c.surface,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        item.unread
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_none_rounded,
                        color: item.unread ? c.primary : c.textSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(item.title,
                                      style: theme.textTheme.titleMedium),
                                ),
                                const SizedBox(width: 8),
                                Text(item.timeLabel,
                                    style: theme.textTheme.labelSmall),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(item.body, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive Personal Identity Editor (Cartoon Avatar + Photo Mode).
class IdentityEditorScreen extends ConsumerStatefulWidget {
  const IdentityEditorScreen({super.key});

  @override
  ConsumerState<IdentityEditorScreen> createState() =>
      _IdentityEditorScreenState();
}

class _IdentityEditorScreenState extends ConsumerState<IdentityEditorScreen> {
  late KnowAvatarConfig _draft;
  late TextEditingController _nameCtrl;
  late String _photoBase64;
  late String _cartoonPhotoBase64;
  late bool _preferCartoonPhoto;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    final st = ref.read(appControllerProvider);
    _draft = st.avatarConfig;
    _nameCtrl = TextEditingController(text: st.userName ?? '');
    _photoBase64 = st.photoBase64;
    _cartoonPhotoBase64 = st.cartoonPhotoBase64;
    _preferCartoonPhoto = st.preferCartoonPhoto;
  }

  String get _previewPhotoBase64 => !_draft.usePhoto
      ? ''
      : (_preferCartoonPhoto && _cartoonPhotoBase64.isNotEmpty)
          ? _cartoonPhotoBase64
          : _photoBase64;

  Future<void> _pickPhoto() async {
    setState(() => _pickingPhoto = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (file == null) return;
      if ((await file.length() ?? 0) > 20 * 1024 * 1024) {
        throw const FormatException('Choose a photo smaller than 20 MB.');
      }
      final buffer = await ui.ImmutableBuffer.fromUint8List(
        await file.readAsBytes(),
      );
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (w, h) {
          final scale = math.min(1.0, 512 / math.max(w, h));
          return ui.TargetImageSize(
            width: math.max(1, (w * scale).round()),
            height: math.max(1, (h * scale).round()),
          );
        },
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final data = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (data == null || !mounted) return;
          final analysis = await analyzeAndCartoonPhoto(
            frame.image,
            genderStyle: _draft.genderStyle,
          );
          if (!mounted) return;
          setState(() {
            _photoBase64 = base64Encode(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            );
            _cartoonPhotoBase64 = analysis.cartoonPortraitBase64;
            _draft = analysis.matchedAvatar.copyWith(usePhoto: true);
          });
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is FormatException && error.message.contains('20 MB')
                  ? error.message
                  : 'Could not open that photo. Try a JPG or PNG.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = ref.read(appControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Personal Identity')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: KnowAvatar(
                  config: _draft,
                  displayName: _nameCtrl.text.isEmpty ? 'Player' : _nameCtrl.text,
                  photoBase64: _previewPhotoBase64,
                  size: 104,
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.face_retouching_natural_rounded),
                    label: Text('Cartoon Avatar'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.photo_camera_rounded),
                    label: Text('Photo Identity'),
                  ),
                ],
                selected: {_draft.usePhoto},
                onSelectionChanged: (s) =>
                    setState(() => _draft = _draft.copyWith(usePhoto: s.first)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              if (!_draft.usePhoto)
                KnowSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Customize Male / Female Cartoon Avatar',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'female',
                            icon: Icon(Icons.female_rounded),
                            label: Text('Female Cartoon'),
                          ),
                          ButtonSegment(
                            value: 'male',
                            icon: Icon(Icons.male_rounded),
                            label: Text('Male Cartoon'),
                          ),
                        ],
                        selected: {_draft.genderStyle},
                        onSelectionChanged: (sel) => setState(
                          () => _draft = _draft.copyWith(genderStyle: sel.first),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Quick Presets', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final preset in [
                            (label: 'Scholar', bg: 0, hair: 0, style: 0, outfit: 0, glasses: true, exp: 0),
                            (label: 'Champion', bg: 1, hair: 1, style: 1, outfit: 1, glasses: false, exp: 1),
                            (label: 'Genius', bg: 4, hair: 2, style: 2, outfit: 3, glasses: true, exp: 2),
                            (label: 'Creator', bg: 2, hair: 3, style: 3, outfit: 2, glasses: false, exp: 1),
                          ])
                            ActionChip(
                              label: Text(preset.label),
                              onPressed: () => setState(
                                () => _draft = _draft.copyWith(
                                  bgIndex: preset.bg,
                                  hairIndex: preset.hair,
                                  hairStyle: preset.style,
                                  outfitIndex: preset.outfit,
                                  glasses: preset.glasses,
                                  expression: preset.exp,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Eyewear / Glasses'),
                        value: _draft.glasses,
                        onChanged: (v) =>
                            setState(() => _draft = _draft.copyWith(glasses: v)),
                      ),
                      const SizedBox(height: 6),
                      Text('Expression', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: ['Bright Smile', 'Genius Grin', 'Playful Wink']
                            .asMap()
                            .entries
                            .map((e) => ChoiceChip(
                                  label: Text(e.value),
                                  selected: _draft.expression == e.key,
                                  onSelected: (_) => setState(
                                    () => _draft =
                                        _draft.copyWith(expression: e.key),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      Text('Hair Style', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: (_draft.genderStyle == 'male'
                                ? ['Modern Quiff', 'Spiky Crew', 'Side Part', 'Curly Top']
                                : ['Long Wavy', 'Ponytail', 'Silky Bob', 'Twin Buns'])
                            .asMap()
                            .entries
                            .map((e) => ChoiceChip(
                                  label: Text(e.value),
                                  selected: _draft.hairStyle == e.key,
                                  onSelected: (_) => setState(
                                    () => _draft =
                                        _draft.copyWith(hairStyle: e.key),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      _PaletteDotPicker(
                        label: 'Background Color',
                        colors: KnowAvatarConfig.bgPalette,
                        selectedIndex: _draft.bgIndex,
                        onSelect: (idx) => setState(
                          () => _draft = _draft.copyWith(bgIndex: idx),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PaletteDotPicker(
                        label: 'Hair Color',
                        colors: KnowAvatarConfig.hairPalette,
                        selectedIndex: _draft.hairIndex,
                        onSelect: (idx) => setState(
                          () => _draft = _draft.copyWith(hairIndex: idx),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PaletteDotPicker(
                        label: 'Skin Tone',
                        colors: KnowAvatarConfig.skinPalette,
                        selectedIndex: _draft.skinIndex,
                        onSelect: (idx) => setState(
                          () => _draft = _draft.copyWith(skinIndex: idx),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PaletteDotPicker(
                        label: 'Outfit Color',
                        colors: KnowAvatarConfig.outfitPalette,
                        selectedIndex: _draft.outfitIndex,
                        onSelect: (idx) => setState(
                          () => _draft = _draft.copyWith(outfitIndex: idx),
                        ),
                      ),
                    ],
                  ),
                )
              else
                KnowSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Photo Portrait & Auto-Cartoon',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Upload any photo to generate an illustrated cartoon portrait AND automatically match the closest Male/Female cartoon character from our database — 100% on-device.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _pickingPhoto ? null : _pickPhoto,
                            icon: const Icon(Icons.add_photo_alternate_outlined),
                            label: Text(
                              _pickingPhoto
                                  ? 'Analyzing & Cartoonizing...'
                                  : _photoBase64.isEmpty
                                      ? 'Upload Photo -> Auto Cartoon'
                                      : 'Replace Photo',
                            ),
                          ),
                          if (_cartoonPhotoBase64.isNotEmpty)
                            FilledButton.tonalIcon(
                              onPressed: () => setState(() {
                                _draft = _draft.copyWith(usePhoto: false);
                              }),
                              icon: const Icon(Icons.auto_fix_high_rounded),
                              label: const Text('Use Matched DB Cartoon'),
                            ),
                          if (_photoBase64.isNotEmpty)
                            TextButton(
                              onPressed: _pickingPhoto
                                  ? null
                                  : () => setState(() {
                                        _photoBase64 = '';
                                        _cartoonPhotoBase64 = '';
                                      }),
                              child: const Text('Remove Photo'),
                            ),
                        ],
                      ),
                      if (_cartoonPhotoBase64.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Illustrated Cartoon Filter'),
                          subtitle: const Text('Stylize your photo locally on-device'),
                          value: _preferCartoonPhoto,
                          onChanged: (v) =>
                              setState(() => _preferCartoonPhoto = v),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        children: KnowAvatarConfig.outfitPalette
                            .asMap()
                            .entries
                            .map((e) => ChoiceChip(
                                  label: Text('Frame ${e.key + 1}'),
                                  selected: _draft.photoTintIndex == e.key,
                                  onSelected: (_) => setState(
                                    () => _draft =
                                        _draft.copyWith(photoTintIndex: e.key),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  ctrl.updateAvatarConfig(_draft);
                  ctrl.updateBasicProfile(name: _nameCtrl.text);
                  await ctrl.updateIdentityPhoto(
                    photoBase64: _photoBase64,
                    cartoonPhotoBase64: _cartoonPhotoBase64,
                    preferCartoonPhoto: _preferCartoonPhoto,
                  );
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Save Identity'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Family & Parental Controls Hub (COPPA/DPDP safe by default).
class FamilyControlsScreen extends ConsumerWidget {
  const FamilyControlsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Family & Parental Controls')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              KnowSurfaceCard(
                color: c.emeraldSoft,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.shield_rounded, color: c.emerald, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Child Privacy by Default',
                              style: theme.textTheme.titleMedium),
                          Text(
                            'No open messaging, no public profiles, and zero behavioral ads on child profiles.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('${state.childName} (Age ${state.childAge})',
                              style: theme.textTheme.titleLarge),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(state.parentConsentGranted
                              ? 'Parent Verified'
                              : 'Consent Needed'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Weekly summary: ${state.sessionsCompleted} calm practice sessions · Untimed mode locked On.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const Divider(height: 24),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Guardian Consent Verified'),
                      subtitle: const Text(
                          'Confirm parent permission for child profile settings'),
                      value: state.parentConsentGranted,
                      onChanged: (v) async {
                        final ok = await ParentalGateDialog.verify(
                          context,
                          purpose: 'updating guardian consent',
                        );
                        if (ok) {
                          ctrl.updateFamilySettings(consentGranted: v);
                        }
                      },
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Daily Screen-Time Cap'),
                      subtitle: Text(
                          '${state.childDailyCapMinutes} minutes per day'),
                      trailing: DropdownButton<int>(
                        value: state.childDailyCapMinutes,
                        underline: const SizedBox.shrink(),
                        items: [10, 15, 20, 30]
                            .map((m) => DropdownMenuItem(
                                  value: m,
                                  child: Text('$m min'),
                                ))
                            .toList(),
                        onChanged: (m) async {
                          if (m == null || m == state.childDailyCapMinutes) {
                            return;
                          }
                          final ok = await ParentalGateDialog.verify(
                            context,
                            purpose: 'changing daily screen-time limits',
                          );
                          if (ok) {
                            ctrl.updateFamilySettings(dailyCapMinutes: m);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Transparent Free vs KnowIQ? Plus Subscription screen.
class PremiumPlansScreen extends ConsumerWidget {
  const PremiumPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final theme = Theme.of(context);
    final isPrem = state.tryEconomy.isPremium;

    return Scaffold(
      appBar: AppBar(title: const Text('KnowIQ? Plans')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const KnowCalloutBanner(
                icon: Icons.verified_user_rounded,
                message:
                    'Clear, honest pricing—cancel anytime with zero fake urgency.',
              ),
              const SizedBox(height: 16),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Free Plan', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      '• Daily Brain Workout & Mystery\n• All 12 cognitive practice fields\n• Core accuracy & streak tracking',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              KnowSurfaceCard(
                color: c.primarySoft,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('KnowIQ? Plus',
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(color: c.primary)),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isPrem ? 'Active' : '\$4.16/mo billed yearly',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: c.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Unlimited skill practice sessions\n• AI Brain Coach step-by-step walkthroughs\n• Up to 4 family profiles\n• Zero ads across all screens',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () async {
                        if (AdPolicyGuard.requiresParentalGate(state.ageBand)) {
                          final ok = await ParentalGateDialog.verify(
                            context,
                            purpose: 'changing subscription plans',
                          );
                          if (!ok || !context.mounted) return;
                        }
                        ctrl.setPremium(!isPrem);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              !isPrem
                                  ? 'KnowIQ? Plus activated (demo preview).'
                                  : 'Switched back to Free plan.',
                            ),
                          ),
                        );
                      },
                      child: Text(
                        isPrem ? 'Switch to Free Plan' : 'Activate KnowIQ? Plus',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Context-aware AI Brain Coach for step-by-step puzzle explanations & practice.
class AiBrainCoachScreen extends ConsumerStatefulWidget {
  final String? initialTopic;
  final QuestionItem? focusItem;
  const AiBrainCoachScreen({super.key, this.initialTopic, this.focusItem});

  @override
  ConsumerState<AiBrainCoachScreen> createState() => _AiBrainCoachScreenState();
}

class _AiBrainCoachScreenState extends ConsumerState<AiBrainCoachScreen> {
  final List<({bool isUser, String text})> _messages = [];
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final item = widget.focusItem;
    if (item != null) {
      _messages.add((
        isUser: false,
        text:
            'Let\'s break down this ${item.field.shortName} puzzle together:\n\n"${item.prompt}"\n\nTap a chip below for the hint or full step-by-step solution!',
      ));
    } else {
      final topic = widget.initialTopic ?? 'Spatial & Pattern Thinking';
      _messages.add((
        isUser: false,
        text:
            'Hi! I am your AI Brain Coach. Want a simpler breakdown or a quick practice round for $topic?',
      ));
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _sendPrompt(String prompt) {
    if (prompt.trim().isEmpty) return;
    final item = widget.focusItem;
    setState(() {
      _messages.add((isUser: true, text: prompt.trim()));
      final lower = prompt.toLowerCase();
      String reply;
      if (item != null && (lower.contains('why') || lower.contains('mistake') || lower.contains('explain'))) {
        final correctLabel = item.options
            .firstWhere(
              (o) => o.id == item.correctId,
              orElse: () => QuestionOption(id: item.correctId, label: item.correctId),
            )
            .label;
        reply =
            'Step-by-step solution: ${item.explanation}\n\nCorrect choice: $correctLabel';
      } else if (item != null && (lower.contains('simpler') || lower.contains('hint'))) {
        reply = 'Hint for this puzzle: ${item.hint}';
      } else if (lower.contains('simpler')) {
        reply =
            'Simpler example: Look at 2 → 4 → 6 → ?. Each step adds +2. Breaking patterns into step-by-step differences works on numbers, shapes, and analogies.';
      } else if (lower.contains('why') || lower.contains('mistake')) {
        reply =
            'When an answer misses, check one rule at a time: first count/quantity, then direction or spacing.';
      } else {
        reply = item != null
            ? 'For "${item.prompt}", start with the clue: ${item.hint}'
            : 'Great curiosity! Try spotting the smallest repeating change first, then test it on the final item before tapping Check.';
      }
      _messages.add((isUser: false, text: reply));
    });
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Brain Coach')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: KnowSurfaceCard(
                  color: c.primarySoft,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.psychology_rounded,
                          color: c.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          BrandTokens.coachDisclaimer,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final m = _messages[i];
                    return Align(
                      alignment: m.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 460),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: m.isUser ? c.primary : c.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: m.isUser ? null : Border.all(color: c.border),
                        ),
                        child: Text(
                          m.text,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: m.isUser ? Colors.white : c.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Give a simpler example'),
                      onPressed: () => _sendPrompt('Give a simpler example'),
                    ),
                    ActionChip(
                      label: const Text('Why did I miss that?'),
                      onPressed: () => _sendPrompt('Why did I miss that?'),
                    ),
                    ActionChip(
                      label: const Text('Start recommended practice'),
                      onPressed: () {
                        final sortedFields = CognitiveField.values.toList()
                          ..sort((a, b) =>
                              (state.fieldEstimates[a]?.thetaHat ?? 0)
                                  .compareTo(
                                      state.fieldEstimates[b]?.thetaHat ?? 0));
                        final targetField = state.sessionsCompleted == 0
                            ? CognitiveField.fluidReasoning
                            : sortedFields.first;
                        final items = ref.read(itemRepositoryProvider).getItemsForField(
                              field: targetField,
                              targetTier: state.fieldTiers[targetField] ?? 2,
                              sessionSeed: SeededRng.hashSeed('${DateTime.now().millisecondsSinceEpoch}'),
                            );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => QuestionCanvasScreen(
                              items: items,
                              isBaseline: false,
                              countsAsTry: false,
                              sessionTitle: 'Coach Practice: ${targetField.shortName}',
                              untimed: !state.effectiveTimedMode,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        onSubmitted: _sendPrompt,
                        decoration: const InputDecoration(
                          hintText: 'Ask how to solve a puzzle...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => _sendPrompt(_ctrl.text),
                      child: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteDotPicker extends StatelessWidget {
  final String label;
  final List<Color> colors;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _PaletteDotPicker({
    required this.label,
    required this.colors,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: colors.asMap().entries.map((e) {
            final selected = selectedIndex == e.key;
            final iconColor = e.value.computeLuminance() > 0.5
                ? c.primary
                : Colors.white;
            return GestureDetector(
              onTap: () => onSelect(e.key),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: e.value,
                  border: Border.all(
                    color: selected ? c.primary : c.borderStrong,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check, size: 16, color: iconColor)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Help Desk & Support Centre (Section 16 E.10): FAQs, Scoring/Elo guide,
/// Child-safe ad transparency, Issue Reporting, and Support Ticket submission.
class HelpDeskScreen extends ConsumerStatefulWidget {
  const HelpDeskScreen({super.key});

  @override
  ConsumerState<HelpDeskScreen> createState() => _HelpDeskScreenState();
}

class _HelpDeskScreenState extends ConsumerState<HelpDeskScreen> {
  final _issueCtrl = TextEditingController();
  String _category = 'Question or Logic Error';
  bool _submitted = false;

  @override
  void dispose() {
    _issueCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);

    final faqs = [
      (
        q: 'How does KnowIQ? pick my arithmetic and IQ questions?',
        a: 'Each session follows a structured sequence: Memory Anchor → Warm-up → Adaptive Core → Complex Challenge. Our hidden Elo engine targets ~80% accuracy and unlocks harder multi-step Mega Tasks after you complete multiple rounds.'
      ),
      (
        q: 'Why is there a Mega Task every 4–5 steps on the path?',
        a: 'Mega Tasks test deep multi-step calculations, coupled equations, and 3-rule logic patterns so you can prove mastery of each unit before moving deeper along the endless path.'
      ),
      (
        q: 'How do streaks, freezes, and 14-day pause work?',
        a: 'Finish 1 session a day to extend your streak. You earn 1 freeze every 7 days (up to 2) and can enable a 14-day pause or repair a broken streak within 48 hours.'
      ),
      (
        q: 'Are ads safe for children and teens?',
        a: 'Yes. KnowIQ? uses child-safe contextual ads only. For under-13 profiles, rewarded extra-try ads and any ad links sit behind a Parent Gate and are capped at 2 per day.'
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Help Desk & Support')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const KnowSectionHeader(label: 'Frequently Asked Questions'),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < faqs.length; i++) ...[
                      ExpansionTile(
                        title: Text(faqs[i].q, style: theme.textTheme.titleMedium),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        children: [
                          Text(faqs[i].a, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                      if (i < faqs.length - 1) const Divider(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const KnowSectionHeader(label: 'Contact Support / Report Issue'),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Topic'),
                      items: const [
                        DropdownMenuItem(
                            value: 'Question or Logic Error',
                            child: Text('Question or Logic Error')),
                        DropdownMenuItem(
                            value: 'Avatar or Photo Issue',
                            child: Text('Avatar or Photo Issue')),
                        DropdownMenuItem(
                            value: 'Ad or Subscription Help',
                            child: Text('Ad or Subscription Help')),
                        DropdownMenuItem(
                            value: 'Other Feedback',
                            child: Text('Other Feedback')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _issueCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Describe your question or issue',
                        hintText: 'Tell us what happened...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    KnowPrimaryButton(
                      label: _submitted ? 'Ticket Sent' : 'Send to Help Desk',
                      isSuccess: _submitted,
                      successLabel: 'Saved! (${state.reportedItemIds.length} reports)',
                      onPressed: () {
                        if (_issueCtrl.text.trim().isEmpty) return;
                        ref.read(appControllerProvider.notifier).reportItem(
                              'helpdesk_${DateTime.now().millisecondsSinceEpoch}',
                              reason: '$_category: ${_issueCtrl.text.trim()}',
                            );
                        _issueCtrl.clear();
                        setState(() => _submitted = true);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              KnowSurfaceCard(
                color: c.primarySoft,
                padding: const EdgeInsets.all(14),
                child: Text(
                  BrandTokens.clinicalDisclaimer,
                  style: theme.textTheme.bodyMedium?.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
