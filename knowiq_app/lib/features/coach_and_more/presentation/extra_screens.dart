import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/emoji_avatar_engine.dart';
import '../../../core/widgets/emoji_avatar_studio_panel.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../cognitive_engine/domain/question_item.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../profile/presentation/cartoon_photo.dart';
import '../../session/presentation/question_canvas_screen.dart';
import '../domain/ai_coach_engine.dart';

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
              KnowStreakWidgetCard(
                streakDays: state.streakDays,
                totalXp: state.totalXp,
                isPinned: state.widgetPromptShown,
                onTogglePin: () => ctrl.requestPinHomeWidget(),
                onQuickStart: () => Navigator.of(context).pop(),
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
  String _cartoonMode = 'emoji'; // 'emoji' (12 Bezier characters + studio), 'presets', or 'custom'
  String _selectedEmojiStarter = 'Aarav';
  String _customTab = 'hair';

  void _randomizeDraft() {
    final rng = math.Random();
    if (_cartoonMode == 'emoji') {
      final gender = rng.nextBool() ? 'm' : 'f';
      final hairPool = gender == 'm'
          ? EmojiAvatarEngine.maleHairStyles
          : EmojiAvatarEngine.femaleHairStyles;
      final hairColorVals = EmojiAvatarEngine.hairColors.values.toList();
      final eyeColorVals = EmojiAvatarEngine.eyeColors.values.toList();
      final exprKeys = EmojiAvatarEngine.expressions.keys.toList();
      const glassList = ['none', 'round', 'square', 'sunglasses'];
      const hatList = ['none', 'cap', 'beanie', 'grad'];
      const facialList = ['none', 'stubble', 'beard', 'mustache'];
      const bgList = ['gradient', 'sparkle', 'rays', 'bokeh'];
      const browList = ['thin', 'normal', 'thick'];
      final bgC2 = EmojiAvatarEngine
          .bgColors[rng.nextInt(EmojiAvatarEngine.bgColors.length)];
      final recipe = EmojiAvatarRecipe(
        gender: gender,
        age: const ['k', 't', 'a'][rng.nextInt(3)],
        skin: EmojiAvatarEngine
            .skinTones[rng.nextInt(EmojiAvatarEngine.skinTones.length)],
        eyeColor: eyeColorVals[rng.nextInt(eyeColorVals.length)],
        eyeStyle: rng.nextBool() ? 'glossy' : 'classic',
        brow: browList[rng.nextInt(browList.length)],
        lashes: gender == 'f' ? rng.nextBool() : false,
        blush: rng.nextBool(),
        freckles: rng.nextInt(4) == 0,
        facialHair:
            gender == 'm' ? facialList[rng.nextInt(facialList.length)] : 'none',
        hairStyle: hairPool[rng.nextInt(hairPool.length)],
        hairColor: hairColorVals[rng.nextInt(hairColorVals.length)],
        outfitType: EmojiAvatarEngine
            .outfits[rng.nextInt(EmojiAvatarEngine.outfits.length)],
        outfitColor: EmojiAvatarEngine
            .outfitColors[rng.nextInt(EmojiAvatarEngine.outfitColors.length)],
        glasses: glassList[rng.nextInt(glassList.length)],
        hat: hatList[rng.nextInt(hatList.length)],
        headphones: rng.nextInt(5) == 0,
        earrings: rng.nextInt(3) == 0,
        flower: gender == 'f' && rng.nextInt(5) == 0,
        necklace: rng.nextInt(4) == 0,
        expression: exprKeys[rng.nextInt(exprKeys.length)],
        bgType: bgList[rng.nextInt(bgList.length)],
        bgC1: '#ffffff',
        bgC2: bgC2,
      );
      setState(() {
        _selectedEmojiStarter = '';
        _draft = _draft.copyWith(
          usePhoto: false,
          genderStyle: gender == 'm' ? 'male' : 'female',
          presetId: '',
          emojiRecipe: recipe,
        );
      });
      return;
    }
    setState(() {
      _draft = _draft.copyWith(
        usePhoto: false,
        bgIndex: rng.nextInt(KnowAvatarConfig.bgPalette.length),
        skinIndex: rng.nextInt(KnowAvatarConfig.skinPalette.length),
        hairIndex: rng.nextInt(KnowAvatarConfig.hairPalette.length),
        hairStyle: rng.nextInt(8),
        outfitIndex: rng.nextInt(KnowAvatarConfig.outfitPalette.length),
        outfitStyle: rng.nextInt(6),
        glassesStyle: rng.nextInt(5),
        glasses: rng.nextBool(),
        eyeColor: rng.nextInt(KnowAvatarConfig.eyePalette.length),
        beardStyle: _draft.genderStyle == 'male' ? rng.nextInt(6) : 0,
        hatStyle: rng.nextInt(5),
        earringStyle: rng.nextInt(4),
        expression: rng.nextInt(5),
        presetId: '',
        clearEmojiRecipe: true,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    final st = ref.read(appControllerProvider);
    _draft = st.avatarConfig;
    if (_draft.emojiRecipe != null) {
      _cartoonMode = 'emoji';
      if (EmojiAvatarEngine.starterRecipes.containsKey(_draft.presetId)) {
        _selectedEmojiStarter = _draft.presetId;
      }
    } else if (_draft.presetId.isNotEmpty) {
      _cartoonMode = 'presets';
    } else {
      _cartoonMode = 'emoji';
    }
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
          final scale = math.min(1.0, 256 / math.max(w, h));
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
    final appState = ref.watch(appControllerProvider);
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
                child: Column(
                  children: [
                    KnowAvatar(
                      config: _draft,
                      displayName: _nameCtrl.text.isEmpty ? 'Player' : _nameCtrl.text,
                      photoBase64: _previewPhotoBase64,
                      size: 118,
                      showCameraBadge: true,
                      onTap: _pickingPhoto ? null : _pickPhoto,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _pickingPhoto
                          ? 'Analyzing & cartoonizing portrait...'
                          : 'Tap portrait or camera icon to upload from device',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '3D Cartoon Studio',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _randomizeDraft,
                            icon: const Icon(Icons.casino_rounded, size: 18),
                            label: const Text('Randomize'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'female',
                            icon: Icon(Icons.female_rounded),
                            label: Text('Female (28)'),
                          ),
                          ButtonSegment(
                            value: 'male',
                            icon: Icon(Icons.male_rounded),
                            label: Text('Male (28)'),
                          ),
                        ],
                        selected: {_draft.genderStyle},
                        onSelectionChanged: (sel) => setState(
                          () => _draft = _draft.copyWith(
                            genderStyle: sel.first,
                            beardStyle: sel.first == 'female' ? 0 : _draft.beardStyle,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'emoji',
                            icon: Icon(Icons.face_retouching_natural_rounded),
                            label: Text('Emoji Studio'),
                          ),
                          ButtonSegment(
                            value: 'presets',
                            icon: Icon(Icons.auto_awesome_rounded),
                            label: Text('Presets'),
                          ),
                          ButtonSegment(
                            value: 'custom',
                            icon: Icon(Icons.tune_rounded),
                            label: Text('Build'),
                          ),
                        ],
                        selected: {_cartoonMode},
                        onSelectionChanged: (sel) {
                          final next = sel.first;
                          setState(() {
                            _cartoonMode = next;
                            if (next == 'emoji' && _draft.emojiRecipe == null) {
                              final starterName = _selectedEmojiStarter.isNotEmpty
                                  ? _selectedEmojiStarter
                                  : 'Aarav';
                              final starter = EmojiAvatarEngine
                                      .starterRecipes[starterName] ??
                                  EmojiAvatarEngine.starterRecipes.values.first;
                              _selectedEmojiStarter = starterName;
                              _draft = _draft.copyWith(
                                usePhoto: false,
                                presetId: starterName,
                                genderStyle:
                                    starter.gender == 'm' ? 'male' : 'female',
                                emojiRecipe: starter,
                              );
                            } else if (next == 'custom' &&
                                _draft.emojiRecipe != null) {
                              _draft = _draft.copyWith(clearEmojiRecipe: true);
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      if (_cartoonMode == 'emoji') ...[
                        EmojiAvatarStudioPanel(
                          recipe: _draft.emojiRecipe ??
                              EmojiAvatarEngine
                                  .starterRecipes[_selectedEmojiStarter] ??
                              EmojiAvatarEngine.starterRecipes.values.first,
                          selectedStarterName: _selectedEmojiStarter,
                          onChanged: (recipe, starterName) {
                            setState(() {
                              _selectedEmojiStarter = starterName;
                              _draft = _draft.copyWith(
                                usePhoto: false,
                                presetId: starterName,
                                genderStyle:
                                    recipe.gender == 'm' ? 'male' : 'female',
                                emojiRecipe: recipe,
                              );
                            });
                          },
                        ),
                      ] else if (_cartoonMode == 'presets') ...[
                        Builder(builder: (context) {
                          final list = _draft.genderStyle == 'male'
                              ? KnowAvatarConfig.malePresets
                              : KnowAvatarConfig.femalePresets;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.78,
                            ),
                            itemBuilder: (_, idx) {
                              final p = list[idx];
                              final selected = _draft.presetId == p.id;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => setState(() => _draft = p.config),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: selected
                                        ? theme.colorScheme.primary
                                            .withValues(alpha: 0.14)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: selected
                                          ? theme.colorScheme.primary
                                          : theme.dividerColor,
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      KnowAvatar(
                                        config: p.config,
                                        displayName: p.name,
                                        size: 52,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        p.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }),
                        const SizedBox(height: 10),
                        Center(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _cartoonMode = 'custom'),
                            icon: const Icon(Icons.edit_rounded, size: 16),
                            label: const Text('Fine-tune selected look →'),
                          ),
                        ),
                      ] else ...[
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final tab in [
                                ('hair', 'Hair'),
                                ('skin', 'Skin & Ears'),
                                ('eyes', 'Eyes & Mood'),
                                ('outfit', 'Outfit'),
                                ('glasses', 'Glasses'),
                                ('beard', 'Facial Hair'),
                                ('hat', 'Headgear'),
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(tab.$2),
                                    selected: _customTab == tab.$1,
                                    onSelected: (_) =>
                                        setState(() => _customTab = tab.$1),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_customTab == 'hair') ...[
                          Text('Hairstyle (8)', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: (_draft.genderStyle == 'male'
                                    ? [
                                        'Textured Quiff',
                                        'Fade Crop',
                                        'Side Part',
                                        'Curly Top',
                                        'Messy Fringe',
                                        'Slick Executive',
                                        'Buzz Fade',
                                        'Top Knot',
                                      ]
                                    : [
                                        'Long Waves',
                                        'High Ponytail',
                                        'Parisian Bob',
                                        'Space Buns',
                                        'Braided Crown',
                                        'Curly Puff',
                                        'Side Glamour',
                                        'Layered Lob',
                                      ])
                                .asMap()
                                .entries
                                .map((e) => ChoiceChip(
                                      label: Text(e.value),
                                      selected: _draft.hairStyle == e.key,
                                      onSelected: (_) => setState(
                                        () => _draft = _draft.copyWith(
                                          hairStyle: e.key,
                                          presetId: '',
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          _PaletteDotPicker(
                            label: 'Hair Color',
                            colors: KnowAvatarConfig.hairPalette,
                            selectedIndex: _draft.hairIndex,
                            onSelect: (idx) => setState(
                              () => _draft =
                                  _draft.copyWith(hairIndex: idx, presetId: ''),
                            ),
                          ),
                        ] else if (_customTab == 'skin') ...[
                          _PaletteDotPicker(
                            label: 'Skin Tone',
                            colors: KnowAvatarConfig.skinPalette,
                            selectedIndex: _draft.skinIndex,
                            onSelect: (idx) => setState(
                              () => _draft =
                                  _draft.copyWith(skinIndex: idx, presetId: ''),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('Earrings', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            children: ['None', 'Gold Studs', 'Silver Hoops', 'Gem Drops']
                                .asMap()
                                .entries
                                .map((e) => ChoiceChip(
                                      label: Text(e.value),
                                      selected: _draft.earringStyle == e.key,
                                      onSelected: (_) => setState(
                                        () => _draft = _draft.copyWith(
                                          earringStyle: e.key,
                                          presetId: '',
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ] else if (_customTab == 'eyes') ...[
                          _PaletteDotPicker(
                            label: 'Eye Iris Color',
                            colors: KnowAvatarConfig.eyePalette,
                            selectedIndex: _draft.eyeColor,
                            onSelect: (idx) => setState(
                              () => _draft =
                                  _draft.copyWith(eyeColor: idx, presetId: ''),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('Expression', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              'Warm Smile',
                              'Big Grin',
                              'Playful Wink',
                              'Smirk',
                              'Scholar Calm',
                            ]
                                .asMap()
                                .entries
                                .map((e) => ChoiceChip(
                                      label: Text(e.value),
                                      selected: _draft.expression == e.key,
                                      onSelected: (_) => setState(
                                        () => _draft = _draft.copyWith(
                                          expression: e.key,
                                          presetId: '',
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ] else if (_customTab == 'outfit') ...[
                          Text('Outfit Style', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              'Hoodie',
                              'Crewneck Tee',
                              'Smart Blazer',
                              'Turtleneck',
                              'Varsity',
                              'Denim Collar',
                            ]
                                .asMap()
                                .entries
                                .map((e) => ChoiceChip(
                                      label: Text(e.value),
                                      selected: _draft.outfitStyle == e.key,
                                      onSelected: (_) => setState(
                                        () => _draft = _draft.copyWith(
                                          outfitStyle: e.key,
                                          presetId: '',
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          _PaletteDotPicker(
                            label: 'Outfit Color',
                            colors: KnowAvatarConfig.outfitPalette,
                            selectedIndex: _draft.outfitIndex,
                            onSelect: (idx) => setState(
                              () => _draft = _draft.copyWith(
                                outfitIndex: idx,
                                presetId: '',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _PaletteDotPicker(
                            label: 'Studio Backdrop',
                            colors: KnowAvatarConfig.bgPalette,
                            selectedIndex: _draft.bgIndex,
                            onSelect: (idx) => setState(
                              () => _draft =
                                  _draft.copyWith(bgIndex: idx, presetId: ''),
                            ),
                          ),
                        ] else if (_customTab == 'glasses') ...[
                          Text('Eyewear Style', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              'None',
                              'Round Scholar',
                              'Wayfarer',
                              'Cat-Eye',
                              'Aviator Shades',
                            ]
                                .asMap()
                                .entries
                                .map((e) => ChoiceChip(
                                      label: Text(e.value),
                                      selected: (!_draft.glasses && e.key == 0) ||
                                          (_draft.glasses &&
                                              _draft.glassesStyle == e.key),
                                      onSelected: (_) => setState(
                                        () => _draft = _draft.copyWith(
                                          glasses: e.key > 0,
                                          glassesStyle: e.key,
                                          presetId: '',
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ] else if (_customTab == 'beard') ...[
                          Text('Facial Hair', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              'Clean Shaven',
                              'Stubble',
                              'Goatee',
                              'Classic Mustache',
                              'Trim Beard',
                              'Executive Beard',
                            ]
                                .asMap()
                                .entries
                                .map((e) => ChoiceChip(
                                      label: Text(e.value),
                                      selected: _draft.beardStyle == e.key,
                                      onSelected: (_) => setState(
                                        () => _draft = _draft.copyWith(
                                          beardStyle: e.key,
                                          presetId: '',
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ] else ...[
                          Text('Headgear & Gear', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              'None',
                              'Cozy Beanie',
                              'Snapback',
                              'Studio Headphones',
                              'Sport Headband',
                            ]
                                .asMap()
                                .entries
                                .map((e) => ChoiceChip(
                                      label: Text(e.value),
                                      selected: _draft.hatStyle == e.key,
                                      onSelected: (_) => setState(
                                        () => _draft = _draft.copyWith(
                                          hatStyle: e.key,
                                          presetId: '',
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Select Color-Graded Frame',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: KnowAvatarConfig.frameSpecs
                            .asMap()
                            .entries
                            .map((e) {
                          final spec = e.value;
                          final unlocked = appState.isFrameUnlocked(e.key);
                          final selected = _draft.photoTintIndex == e.key;
                          return ChoiceChip(
                            avatar: unlocked
                                ? Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient:
                                          LinearGradient(colors: spec.colors),
                                    ),
                                  )
                                : const Icon(Icons.lock_outline_rounded,
                                    size: 16),
                            label: Text(spec.name),
                            selected: selected,
                            onSelected: (_) {
                              if (!unlocked) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Unlock ${spec.name} at Ch.${e.key + 1} or a ${e.key * 3}-day streak.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              setState(
                                () => _draft =
                                    _draft.copyWith(photoTintIndex: e.key),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      if (_photoBase64.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        if (_cartoonPhotoBase64.isNotEmpty)
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Illustrated Cartoon Filter'),
                            subtitle:
                                const Text('Stylize your photo locally on-device'),
                            value: _preferCartoonPhoto,
                            onChanged: (v) =>
                                setState(() => _preferCartoonPhoto = v),
                          ),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (_cartoonPhotoBase64.isNotEmpty)
                              FilledButton.tonalIcon(
                                onPressed: () => setState(() {
                                  _draft = _draft.copyWith(usePhoto: false);
                                }),
                                icon: const Icon(Icons.auto_fix_high_rounded),
                                label: const Text('Use Matched Cartoon'),
                              ),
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
                      ],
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
                          '${state.childDailyCapMinutes} min/day · Used today: ${(state.dailyPlaySecondsUsed / 60).floor()} min'),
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

/// Honest Plan & Practice Limits overview (no unbacked in-app billing or fake prices).
class PremiumPlansScreen extends ConsumerWidget {
  const PremiumPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final testsLeft = state.tryEconomy.testsRemainingIn24Hours();

    return Scaffold(
      appBar: AppBar(title: const Text('Plan & Practice Limits')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const KnowCalloutBanner(
                icon: Icons.verified_user_rounded,
                message:
                    'All 10 chapters, interactive puzzles, and progress insights are included free in this release.',
              ),
              const SizedBox(height: 16),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('Free Practice Plan',
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(color: c.primary)),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: const Text('Active'),
                          backgroundColor: c.lightMint,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• All 9 cognitive skills and 10 themed chapters\n'
                      '• Daily Brain Workout, Daily Mystery & Tactile Puzzles\n'
                      '• Interactive practice tutorials & offline local tracking\n'
                      '• Up to 3 timed/scored tests per 24h ($testsLeft remaining today)\n'
                      '• 5 hearts (regenerates +1 every 5h or +1 every 5 wins)',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              KnowSurfaceCard(
                color: c.surfaceSubtle,
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Note: Paid subscriptions and in-app purchases are not enabled in this release. All data stays locally on this device.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Context-aware, human-like AI Brain Coach chat with 3-questions/day quota,
/// live typing indicator, multi-turn memory, and 9-domain Socratic guidance.
class AiBrainCoachScreen extends ConsumerStatefulWidget {
  final String? initialTopic;
  final QuestionItem? focusItem;
  const AiBrainCoachScreen({super.key, this.initialTopic, this.focusItem});

  @override
  ConsumerState<AiBrainCoachScreen> createState() => _AiBrainCoachScreenState();
}

class _CoachChatMessage {
  final bool isUser;
  final String text;
  final String timeLabel;
  const _CoachChatMessage({
    required this.isUser,
    required this.text,
    required this.timeLabel,
  });
}

class _AiBrainCoachScreenState extends ConsumerState<AiBrainCoachScreen> {
  final List<_CoachChatMessage> _messages = [];
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _isTyping = false;
  String? _lastTopic;
  Timer? _typingTimer;

  String _formatTime(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    final ap = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ap';
  }

  @override
  void initState() {
    super.initState();
    final item = widget.focusItem;
    final nowLbl = _formatTime(DateTime.now());
    if (item != null) {
      _messages.add(_CoachChatMessage(
        isUser: false,
        timeLabel: nowLbl,
        text:
            "Hey! I'm Nova, your AI Brain Coach 🧠\nLet's break down this ${item.field.shortName} puzzle together:\n\n\"${item.prompt}\"\n\nAsk me for a gentle hint or a full step-by-step walkthrough!",
      ));
    } else {
      final topic = widget.initialTopic ?? 'Cognitive & IQ Growth';
      _messages.add(_CoachChatMessage(
        isUser: false,
        timeLabel: nowLbl,
        text:
            "Hey there! I'm Nova, your personal AI Brain Coach 😊\n"
            "You have 3 questions every 24 hours — ask me anything about $topic, paste a tricky math/pattern puzzle, or ask for memory & sound strategies!",
      ));
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _sendPrompt(String prompt) {
    final clean = prompt.trim();
    if (clean.isEmpty || _isTyping) return;
    final now = DateTime.now();
    final state = ref.read(appControllerProvider);
    final leftToday = state.coachQuestionsRemaining24h(now);
    if (leftToday <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Daily limit reached (3/3 Coach questions used today). Check back in a few hours!',
          ),
        ),
      );
      return;
    }

    ref.read(appControllerProvider.notifier).recordCoachQuestion();
    _ctrl.clear();

    setState(() {
      _messages.add(_CoachChatMessage(
        isUser: true,
        text: clean,
        timeLabel: _formatTime(now),
      ));
      _isTyping = true;
    });
    _scrollToBottom();

    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(milliseconds: 720), () {
      if (!mounted) return;
      final latest = ref.read(appControllerProvider);
      final out = AiCoachEngine.generateReply(
        prompt: clean,
        userName: latest.userName ?? 'Explorer',
        iqScore: latest.overallEstimate.practiceIndex,
        iqLevel: latest.currentLevel,
        xp: latest.totalXp,
        streakDays: latest.streakDays,
        heartsRemaining: latest.tryEconomy.heartsRemaining,
        weakestField: latest.weakestField,
        lastTopic: _lastTopic,
        focusItem: widget.focusItem,
      );
      setState(() {
        _lastTopic = out.topic;
        _isTyping = false;
        _messages.add(_CoachChatMessage(
          isUser: false,
          text: out.reply,
          timeLabel: _formatTime(DateTime.now()),
        ));
      });
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final leftToday = state.coachQuestionsRemaining24h(now);
    final unlockDur = state.timeUntilNextCoachSlot(now);

    final quickChips = [
      'Hi Nova!',
      'Solve 14 × 6 − 12',
      '2, 6, 12, 20, ?',
      'How to improve Memory?',
      'Why did I miss that?',
      'How is my Practice Index?',
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                ClipOval(
                  child: Image.asset(
                    BrandTokens.heroMascotAsset,
                    width: 38,
                    height: 38,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => CircleAvatar(
                      radius: 19,
                      backgroundColor: c.primarySoft,
                      child: Icon(Icons.psychology_rounded, color: c.primary),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: c.surface, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nova · AI Brain Coach',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      overflow: TextOverflow.ellipsis),
                  Text(
                    _isTyping
                        ? 'typing...'
                        : 'Online · Personal Cognitive Mentor',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _isTyping ? c.primary : const Color(0xFF10B981),
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: leftToday == 0
                    ? c.danger.withValues(alpha: 0.14)
                    : c.primarySoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$leftToday/3 Today',
                style: TextStyle(
                  color: leftToday == 0 ? c.danger : c.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: c.primarySoft.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Step-by-step puzzle mentor · 3 questions per day ($leftToday left)',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (_isTyping && i == _messages.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ClipOval(
                              child: Image.asset(
                                BrandTokens.heroMascotAsset,
                                width: 28,
                                height: 28,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) =>
                                    Icon(Icons.psychology_rounded, color: c.primary),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(18),
                                  topRight: Radius.circular(18),
                                  bottomRight: Radius.circular(18),
                                  bottomLeft: Radius.circular(4),
                                ),
                                border: Border.all(color: c.border),
                              ),
                              child: const Text(
                                '••• Nova is thinking...',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    final m = _messages[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: m.isUser
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (!m.isUser) ...[
                            ClipOval(
                              child: Image.asset(
                                BrandTokens.heroMascotAsset,
                                width: 28,
                                height: 28,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) =>
                                    Icon(Icons.psychology_rounded, color: c.primary),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 440),
                              padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
                              decoration: BoxDecoration(
                                gradient: m.isUser
                                    ? LinearGradient(
                                        colors: [c.primary, c.orchid],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      )
                                    : null,
                                color: m.isUser ? null : c.surface,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(18),
                                  topRight: const Radius.circular(18),
                                  bottomLeft: Radius.circular(m.isUser ? 18 : 4),
                                  bottomRight: Radius.circular(m.isUser ? 4 : 18),
                                ),
                                border: m.isUser
                                    ? null
                                    : Border.all(color: c.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.text.replaceAll('**', ''),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: m.isUser
                                          ? Colors.white
                                          : c.textPrimary,
                                      height: 1.42,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        m.timeLabel,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: m.isUser
                                              ? Colors.white.withValues(alpha: 0.78)
                                              : c.textSecondary,
                                        ),
                                      ),
                                      if (m.isUser) ...[
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.done_all_rounded,
                                          size: 13,
                                          color: c.secondary,
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (leftToday <= 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: KnowSurfaceCard(
                    color: c.danger.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      unlockDur != null
                          ? 'You used all 3 daily Coach questions! Next chance unlocks in ${unlockDur.inHours}h ${unlockDur.inMinutes % 60}m.'
                          : 'You used all 3 daily Coach questions! Come back tomorrow for 3 more.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: c.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      for (final q in quickChips) ...[
                        ActionChip(
                          label: Text(q, style: const TextStyle(fontSize: 12.5)),
                          onPressed: _isTyping ? null : () => _sendPrompt(q),
                        ),
                        const SizedBox(width: 8),
                      ],
                      ActionChip(
                        avatar: Icon(Icons.play_arrow_rounded,
                            size: 16, color: c.primary),
                        label: const Text('Start recommended practice',
                            style: TextStyle(fontSize: 12.5)),
                        onPressed: state.isChildDailyCapReached
                            ? null
                            : () {
                                final sortedFields = CognitiveField.values.toList()
                            ..sort((a, b) =>
                                (state.fieldEstimates[a]?.thetaHat ?? 0)
                                    .compareTo(
                                        state.fieldEstimates[b]?.thetaHat ?? 0));
                          final targetField = state.sessionsCompleted == 0
                              ? CognitiveField.fluidReasoning
                              : sortedFields.first;
                          final items =
                              ref.read(itemRepositoryProvider).getItemsForField(
                                    field: targetField,
                                    targetTier: state.fieldTiers[targetField] ?? 2,
                                    sessionSeed: SeededRng.hashSeed(
                                        '${DateTime.now().millisecondsSinceEpoch}'),
                                  );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => QuestionCanvasScreen(
                                items: items,
                                isBaseline: false,
                                countsAsTry: false,
                                sessionTitle:
                                    'Coach Practice: ${targetField.shortName}',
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
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        enabled: leftToday > 0 && !_isTyping,
                        onSubmitted: _sendPrompt,
                        decoration: InputDecoration(
                          hintText: leftToday > 0
                              ? 'Message Nova ($leftToday left today)...'
                              : '3/3 daily questions used today',
                          filled: true,
                          fillColor: c.surface,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(14),
                      ),
                      onPressed: (leftToday > 0 && !_isTyping)
                          ? () => _sendPrompt(_ctrl.text)
                          : null,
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
                            value: 'Ad or Privacy Help',
                            child: Text('Ad or Privacy Help')),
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
                      label: _submitted ? 'Saved Locally' : 'Save Feedback Note',
                      isSuccess: _submitted,
                      successLabel: 'Saved on device! (${state.reportedItemIds.length} logged)',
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
