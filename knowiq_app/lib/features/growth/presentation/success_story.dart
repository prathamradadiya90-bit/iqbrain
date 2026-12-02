import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/know_brand_widgets.dart';
import '../../app_state/app_controller.dart';

Future<void> showSuccessStory(
  BuildContext context,
  AppState state, {
  String? result,
  String? activity,
}) => showDialog<void>(
  context: context,
  builder: (_) => _StoryDialog(
    state: state,
    result:
        result ??
        '${state.sessionsCompleted} ${state.sessionsCompleted == 1 ? "game" : "games"} completed',
    activity: activity ?? 'My practice journey',
  ),
);

class _StoryDialog extends StatefulWidget {
  final AppState state;
  final String result;
  final String activity;
  const _StoryDialog({
    required this.state,
    required this.result,
    required this.activity,
  });
  @override
  State<_StoryDialog> createState() => _StoryDialogState();
}

class _StoryDialogState extends State<_StoryDialog> {
  final card = GlobalKey();
  bool busy = false;
  String status = '';
  String get caption =>
      '${widget.activity} on KnowIQ? • ${widget.result} • ${widget.state.totalXp} practice points';

  Future<void> export(bool save) async {
    setState(() {
      busy = true;
      status = '';
    });
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final boundary =
          card.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final origin = boundary.localToGlobal(Offset.zero) & boundary.size;
      final image = await boundary.toImage(
        pixelRatio: 1080 / boundary.size.width,
      );
      late final Uint8List bytes;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('PNG unavailable');
        bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        image.dispose();
      }
      if (!mounted) return;
      const filename = 'knowiq-success.png';
      if (save) {
        final uri = await FilePicker.saveFile(
          fileName: filename,
          bytes: bytes,
          mimeType: 'image/png',
        );
        if (uri != null) {
          status = 'Card saved. Attach it to your post or story.';
        }
      } else {
        final result = await SharePlus.instance.share(
          ShareParams(
            files: [XFile.fromData(bytes, mimeType: 'image/png')],
            fileNameOverrides: [filename],
            title: 'My KnowIQ? story',
            sharePositionOrigin: origin,
          ),
        );
        if (result.status == ShareResultStatus.unavailable) {
          status = 'Use Save image to attach your card to a post.';
        }
      }
    } catch (_) {
      status = save
          ? 'Could not save the card. Try Share image or Copy caption.'
          : 'Sharing is unavailable here. Use Save image or Copy caption.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      title: const Text('Your success story'),
      content: SizedBox(
        width: 330,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RepaintBoundary(
              key: card,
              child: Container(
                padding: const EdgeInsets.all(22),
                color: const Color(0xff452b65),
                child: DefaultTextStyle(
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          KnowAvatar(
                            config: state.avatarConfig,
                            displayName: state.userName ?? 'Explorer',
                            photoBase64: state.activePhotoBase64,
                            size: 48,
                          ),
                          const Spacer(),
                          const Text(
                            'KnowIQ?',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(widget.activity),
                      const SizedBox(height: 8),
                      Text(
                        widget.result,
                        style: const TextStyle(
                          color: Color(0xffffdc9a),
                          fontSize: 29,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${state.totalXp} points   •   ${state.streakDays}-day streak',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Choose an installed app, or save the card for WhatsApp, Instagram, Facebook, LinkedIn or X.',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: busy ? null : () => export(false),
              icon: const Icon(Icons.ios_share),
              label: const Text('Share image'),
            ),
            Wrap(
              spacing: 4,
              children: [
                TextButton(
                  onPressed: busy ? null : () => export(true),
                  child: const Text('Save image'),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () async {
                          try {
                            await Clipboard.setData(
                              ClipboardData(text: caption),
                            );
                            status = 'Caption copied.';
                          } catch (_) {
                            status = 'Clipboard unavailable.';
                          }
                          if (mounted) setState(() {});
                        },
                  child: const Text('Copy caption'),
                ),
              ],
            ),
            if (status.isNotEmpty)
              Semantics(liveRegion: true, child: Text(status)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
