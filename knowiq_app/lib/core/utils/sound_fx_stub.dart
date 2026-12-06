import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const MethodChannel _soundChannel =
    MethodChannel('com.knowiq.knowiq_app/sound_fx');

bool get _supportsNativeChannel =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Plays a crisp tactile tap sound via native AudioTrack on Android.
Future<void> playTapPlatform() async {
  if (_supportsNativeChannel) {
    try {
      await _soundChannel.invokeMethod<void>('playTap');
      return;
    } on MissingPluginException {
      // Headless unit/widget tests do not register platform channels.
    } catch (_) {}
  }
}

/// Plays a 4-level musical pitch sequence (C4, E4, G4, C5) natively on Android.
Future<void> playToneSequencePlatform(List<int> steps) async {
  if (_supportsNativeChannel) {
    try {
      await _soundChannel.invokeMethod<void>('playToneSequence', {
        'steps': steps,
      });
      return;
    } on MissingPluginException {
      // Fallback for unit/widget test bindings.
    } catch (_) {}
  }
  for (var i = 0; i < steps.length; i++) {
    await HapticFeedback.selectionClick();
    await Future<void>.delayed(const Duration(milliseconds: 210));
  }
}

/// Plays a warm two-note chime on correct solves or a gentle wooden tone on misses.
Future<void> playChimePlatform({required bool positive}) async {
  if (_supportsNativeChannel) {
    try {
      await _soundChannel.invokeMethod<void>('playChime', {
        'positive': positive,
      });
      return;
    } on MissingPluginException {
      // Fallback for unit/widget test bindings.
    } catch (_) {}
  }
  if (positive) {
    await HapticFeedback.mediumImpact();
  } else {
    await HapticFeedback.lightImpact();
  }
  await SystemSound.play(SystemSoundType.click);
}

/// Plays a celebratory 3-note arpeggio on session completion or chest unlocks.
Future<void> playCelebrationPlatform() async {
  if (_supportsNativeChannel) {
    try {
      await _soundChannel.invokeMethod<void>('playCelebration');
      return;
    } on MissingPluginException {
      // Fallback for unit/widget test bindings.
    } catch (_) {}
  }
  await HapticFeedback.mediumImpact();
}
