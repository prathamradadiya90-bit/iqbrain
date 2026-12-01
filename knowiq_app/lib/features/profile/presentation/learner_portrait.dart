import 'dart:convert';

import 'cartoon_photo.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../app_state/app_controller.dart';

class LearnerPortrait extends StatelessWidget {
  final AppState state;
  final double size;
  const LearnerPortrait(this.state, {super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final cartoon = Image.asset(
      'assets/images/portrait_${state.portrait.clamp(1, 3)}.png',
      fit: BoxFit.cover,
    );
    Widget picture = cartoon;
    final custom = state.showPhoto
        ? state.photo
        : state.portrait == 0
        ? state.cartoonPhoto
        : '';
    if (custom.isNotEmpty) {
      picture = Image.memory(
        base64Decode(custom),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => cartoon,
      );
    }
    return Semantics(
      image: true,
      label: 'Your profile picture',
      child: ClipOval(
        child: SizedBox.square(dimension: size, child: picture),
      ),
    );
  }
}

class PortraitSettings extends ConsumerStatefulWidget {
  const PortraitSettings({super.key});
  @override
  ConsumerState<PortraitSettings> createState() => _PortraitSettingsState();
}

class _PortraitSettingsState extends ConsumerState<PortraitSettings> {
  bool busy = false;
  Future<void> pickPhoto() async {
    setState(() => busy = true);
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
          await ref
              .read(appControllerProvider.notifier)
              .setPortrait(
                cartoon: 0,
                cartoonPhoto: illustrated,
                photo: base64Encode(
                  data.buffer.asUint8List(
                    data.offsetInBytes,
                    data.lengthInBytes,
                  ),
                ),
                showPhoto: true,
              );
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
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final c = context.kc;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your portrait', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text(
            'Pick a portrait, or add your photo to create a cartoon of yourself.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 1; i <= 3; i++)
                _PortraitChoice(
                  label: ['Wavy hair', 'Curly hair', 'Silver glasses'][i - 1],
                  selected: !state.showPhoto && state.portrait == i,
                  onTap: busy
                      ? null
                      : () => controller.setPortrait(
                          cartoon: i,
                          showPhoto: false,
                        ),
                  child: Image.asset(
                    'assets/images/portrait_$i.png',
                    fit: BoxFit.cover,
                  ),
                ),
              if (state.cartoonPhoto.isNotEmpty)
                _PortraitChoice(
                  label: 'Cartoon of your photo',
                  selected: !state.showPhoto && state.portrait == 0,
                  onTap: busy
                      ? null
                      : () => controller.setPortrait(
                          cartoon: 0,
                          showPhoto: false,
                        ),
                  child: Image.memory(
                    base64Decode(state.cartoonPhoto),
                    fit: BoxFit.cover,
                  ),
                ),
              if (state.photo.isNotEmpty)
                _PortraitChoice(
                  label: 'Your photo',
                  selected: state.showPhoto,
                  onTap: busy
                      ? null
                      : () => controller.setPortrait(showPhoto: true),
                  child: Image.memory(
                    base64Decode(state.photo),
                    fit: BoxFit.cover,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            children: [
              TextButton.icon(
                onPressed: busy ? null : pickPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  busy
                      ? 'Opening photo…'
                      : state.photo.isEmpty
                      ? 'Add your photo'
                      : 'Replace photo',
                ),
              ),
              if (state.photo.isNotEmpty)
                TextButton(
                  onPressed: busy
                      ? null
                      : () =>
                            controller.setPortrait(photo: '', showPhoto: false),
                  child: const Text('Remove photo'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PortraitChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  const _PortraitChoice({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: IconButton(
      tooltip: label,
      onPressed: onTap,
      style: IconButton.styleFrom(
        padding: const EdgeInsets.all(3),
        side: BorderSide(
          width: 3,
          color: selected ? context.kc.primary : Colors.transparent,
        ),
      ),
      icon: ClipOval(child: SizedBox.square(dimension: 52, child: child)),
    ),
  );
}
