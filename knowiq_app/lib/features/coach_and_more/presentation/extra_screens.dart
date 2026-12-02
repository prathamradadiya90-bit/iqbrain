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
import '../../../core/widgets/quo_companion.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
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
              const KnowSectionHeader(label: 'Gentle Reminder Settings'),
              const SizedBox(height: 10),
              KnowSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Daily Practice Reminder'),
                      subtitle: Text(
                        '${state.reminderHour}:00 · Encouraging, zero-guilt nudges',
                      ),
                      value: state.remindersEnabled,
                      onChanged: (v) => ctrl.updateReminderSettings(enabled: v),
                    ),
                    const Divider(),
                    ListTile(
                      title: const Text('Preferred Reminder Time'),
                      trailing: DropdownButton<int>(
                        value: state.reminderHour,
                        underline: const SizedBox.shrink(),
                        items: [8, 12, 17, 20, 21]
                            .map((h) => DropdownMenuItem(
                                  value: h,
                                  child: Text('$h:00'),
                                ))
                            .toList(),
                        onChanged: (h) {
                          if (h != null) ctrl.updateReminderSettings(hour: h);
                        },
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Quiet Hours (10 PM – 7 AM)'),
                      subtitle: const Text('Never send alerts at night'),
                      value: state.quietHoursEnabled,
                      onChanged: (v) =>
                          ctrl.updateReminderSettings(quietHours: v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const KnowSectionHeader(label: 'Inbox'),
              const SizedBox(height: 10),
              for (final item in state.notifications) ...[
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
          final illustrated = await cartoonPhoto(frame.image);
          if (!mounted) return;
          setState(() {
            _photoBase64 = base64Encode(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            );
            _cartoonPhotoBase64 = illustrated;
            _draft = _draft.copyWith(usePhoto: true);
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
                      Text('Customize Cartoon Avatar',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Eyewear / Glasses'),
                        value: _draft.glasses,
                        onChanged: (v) =>
                            setState(() => _draft = _draft.copyWith(glasses: v)),
                      ),
                      const SizedBox(height: 8),
                      Text('Hair Style', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: ['Wavy', 'Short', 'Bob', 'Curls']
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
                      Text('Photo Portrait Identity',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Upload a photo to create an illustrated cartoon portrait, or pick a gradient monogram frame. Child photos stay strictly private on-device.',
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
                                  ? 'Opening photo...'
                                  : _photoBase64.isEmpty
                                      ? 'Add Your Photo'
                                      : 'Replace Photo',
                            ),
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
              const QuoCompanion(
                mood: QuoMood.explaining,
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

/// Optional AI Brain Coach for interactive puzzle explanations & practice suggestions.
class AiBrainCoachScreen extends ConsumerStatefulWidget {
  final String? initialTopic;
  const AiBrainCoachScreen({super.key, this.initialTopic});

  @override
  ConsumerState<AiBrainCoachScreen> createState() => _AiBrainCoachScreenState();
}

class _AiBrainCoachScreenState extends ConsumerState<AiBrainCoachScreen> {
  final List<({bool isUser, String text})> _messages = [];
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final topic = widget.initialTopic ?? 'Spatial & Pattern Thinking';
    _messages.add((
      isUser: false,
      text:
          'Hi! I am your AI Brain Coach. Want a clearer breakdown, a simpler example, or a gentle practice set for $topic?',
    ));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _sendPrompt(String prompt) {
    if (prompt.trim().isEmpty) return;
    setState(() {
      _messages.add((isUser: true, text: prompt.trim()));
      final lower = prompt.toLowerCase();
      String reply;
      if (lower.contains('simpler')) {
        reply =
            'Simpler example: Look at 2 → 4 → 6 → ?. Each step adds +2. Breaking patterns into step-by-step differences works on numbers, shapes, and analogies.';
      } else if (lower.contains('why') || lower.contains('mistake')) {
        reply =
            'When an answer misses, check one rule at a time: first shape count, then rotation direction (clockwise vs counter-clockwise).';
      } else {
        reply =
            'Great curiosity! Try spotting the smallest repeating change first, then test it on the final item before tapping Check.';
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
                      const QuoMascot(mood: QuoMood.explaining, size: 40),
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
                            ? CognitiveField.patternRecognition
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

/// Interactive System States Gallery (Loading, Empty, Error, Offline, Success, Confirm, Permission, Interrupted).
class SystemStatesGalleryScreen extends StatelessWidget {
  const SystemStatesGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final states = [
      ('Loading State', 'Preparing your daily puzzles...', Icons.hourglass_top_rounded, c.primary),
      ('Empty State', 'Finish your first 2-minute workout to unlock charts.', Icons.inbox_rounded, c.mutedBlue),
      ('Error State', 'Something paused. Tap Try Again to reload safely.', Icons.error_outline_rounded, c.danger),
      ('Offline State', 'Cached puzzles work offline; progress syncs later.', Icons.wifi_off_rounded, c.amber),
      ('Success State', 'Preferences saved cleanly across KnowIQ?.', Icons.check_circle_outline_rounded, c.emerald),
      ('Confirmation Dialog', 'Double-checks destructive resets with neutral Cancel.', Icons.help_outline_rounded, c.coral),
      ('Permission Denied', 'Camera off — switch to a custom Cartoon Avatar anytime.', Icons.no_photography_outlined, c.textSecondary),
      ('Session Interrupted', 'Saved at puzzle #3 so you can pick up right where you left off.', Icons.pause_circle_outline_rounded, c.primary),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('System States Gallery')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: states.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final (title, desc, icon, col) = states[i];
              return KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: col.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: col),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(desc, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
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
