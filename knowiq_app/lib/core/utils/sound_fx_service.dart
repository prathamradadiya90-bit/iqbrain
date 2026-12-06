import 'package:flutter/services.dart';
import 'sound_fx_stub.dart'
    if (dart.library.js_interop) 'sound_fx_web.dart';

/// Unified sound & tactile feedback helper respecting user Sound toggle.
abstract final class SoundFxService {
  static Future<void> tapSelection({bool soundEnabled = true}) async {
    await HapticFeedback.selectionClick();
    if (!soundEnabled) return;
    await playTapPlatform();
  }

  static Future<void> playToneSequence(
    List<int> steps, {
    required bool soundEnabled,
  }) async {
    if (!soundEnabled) return;
    await playToneSequencePlatform(steps);
  }

  static Future<void> playAnswerFeedback({
    required bool isCorrect,
    required bool soundEnabled,
  }) async {
    if (isCorrect) {
      await HapticFeedback.mediumImpact();
    } else {
      await HapticFeedback.lightImpact();
    }
    if (!soundEnabled) return;
    await playChimePlatform(positive: isCorrect);
  }

  static Future<void> playCelebration({required bool soundEnabled}) async {
    await HapticFeedback.mediumImpact();
    if (!soundEnabled) return;
    await playCelebrationPlatform();
  }
}
