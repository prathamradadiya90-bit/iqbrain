import 'package:flutter/services.dart';

/// Plays gentle synthesized tones or system feedback across non-web platforms.
Future<void> playToneSequencePlatform(List<int> steps) async {
  for (var i = 0; i < steps.length; i++) {
    await HapticFeedback.selectionClick();
    await Future<void>.delayed(const Duration(milliseconds: 210));
  }
}

Future<void> playChimePlatform({required bool positive}) async {
  if (positive) {
    await HapticFeedback.mediumImpact();
  } else {
    await HapticFeedback.lightImpact();
  }
  await SystemSound.play(SystemSoundType.click);
}
