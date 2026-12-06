import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('AudioContext')
external JSFunction? get _audioContextCtor;

@JS('webkitAudioContext')
external JSFunction? get _webkitAudioContextCtor;

JSObject? _sharedAudioCtx;

JSObject? _getAudioContext() {
  if (_sharedAudioCtx != null) return _sharedAudioCtx;
  final ctor = _audioContextCtor ?? _webkitAudioContextCtor;
  if (ctor == null) return null;
  _sharedAudioCtx = ctor.callAsConstructor<JSObject>();
  return _sharedAudioCtx;
}

void _playFrequencyHz(double freqHz, double durationSec, double gainPeak) {
  try {
    final ctx = _getAudioContext();
    if (ctx == null) return;
    final state = (ctx['state'] as JSString?)?.toDart;
    if (state == 'suspended') {
      ctx.callMethod('resume'.toJS);
    }

    final currentTime = (ctx['currentTime'] as JSNumber).toDartDouble;
    final osc = ctx.callMethod('createOscillator'.toJS) as JSObject;
    final gain = ctx.callMethod('createGain'.toJS) as JSObject;
    final dest = ctx['destination'] as JSObject;

    osc['type'] = 'sine'.toJS;
    final freqParam = osc['frequency'] as JSObject;
    freqParam.callMethod(
      'setValueAtTime'.toJS,
      freqHz.toJS,
      currentTime.toJS,
    );

    final gainParam = gain['gain'] as JSObject;
    gainParam.callMethod('setValueAtTime'.toJS, 0.001.toJS, currentTime.toJS);
    gainParam.callMethod(
      'exponentialRampToValueAtTime'.toJS,
      gainPeak.toJS,
      (currentTime + 0.025).toJS,
    );
    gainParam.callMethod(
      'exponentialRampToValueAtTime'.toJS,
      0.001.toJS,
      (currentTime + durationSec).toJS,
    );

    osc.callMethod('connect'.toJS, gain);
    gain.callMethod('connect'.toJS, dest);
    osc.callMethod('start'.toJS, currentTime.toJS);
    osc.callMethod('stop'.toJS, (currentTime + durationSec + 0.02).toJS);
  } catch (_) {
    // Audio playback must never crash UI flows if blocked by autoplay policy.
  }
}

/// Plays a subtle crisp tap tone via Web Audio.
Future<void> playTapPlatform() async {
  _playFrequencyHz(660.0, 0.04, 0.05);
}

/// Plays a clean 4-level musical pitch sequence (C4, E4, G4, C5) via Web Audio.
Future<void> playToneSequencePlatform(List<int> steps) async {
  const freqs = <int, double>{
    1: 261.63, // C4
    2: 329.63, // E4
    3: 392.00, // G4
    4: 523.25, // C5
  };
  for (final step in steps) {
    _playFrequencyHz(freqs[step] ?? 329.63, 0.24, 0.14);
    await Future<void>.delayed(const Duration(milliseconds: 280));
  }
}

/// Plays an upbeat two-note chime on correct solves or a gentle neutral click on hints.
Future<void> playChimePlatform({required bool positive}) async {
  if (positive) {
    _playFrequencyHz(523.25, 0.14, 0.10);
    await Future<void>.delayed(const Duration(milliseconds: 95));
    _playFrequencyHz(659.25, 0.20, 0.11);
  } else {
    _playFrequencyHz(311.13, 0.14, 0.06);
  }
}

/// Plays a celebratory 3-note arpeggio via Web Audio.
Future<void> playCelebrationPlatform() async {
  _playFrequencyHz(523.25, 0.11, 0.09);
  await Future<void>.delayed(const Duration(milliseconds: 95));
  _playFrequencyHz(659.25, 0.11, 0.10);
  await Future<void>.delayed(const Duration(milliseconds: 95));
  _playFrequencyHz(783.99, 0.20, 0.11);
}
