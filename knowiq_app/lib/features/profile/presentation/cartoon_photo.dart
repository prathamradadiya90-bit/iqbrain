import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Smooths small variations within a color region before quantizing its tones.
/// High-contrast edges keep a dark ink line, preserving the original likeness.
Future<String> cartoonPhoto(ui.Image photo) async {
  final raw = await photo.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  if (raw == null) throw StateError('Photo pixels unavailable');
  final input = raw.buffer.asUint8List(raw.offsetInBytes, raw.lengthInBytes);
  final width = photo.width;
  final height = photo.height;
  final output = Uint8List(input.length);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      final r = input[i], g = input[i + 1], b = input[i + 2];
      var red = 0, green = 0, blue = 0, samples = 0;
      var gradient = 0;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final nx = (x + dx).clamp(0, width - 1);
          final ny = (y + dy).clamp(0, height - 1);
          final j = (ny * width + nx) * 4;
          final difference =
              (input[j] - r).abs() +
              (input[j + 1] - g).abs() +
              (input[j + 2] - b).abs();
          if (dx + dy == 1 && difference > gradient) gradient = difference;
          if (difference < 105) {
            red += input[j];
            green += input[j + 1];
            blue += input[j + 2];
            samples++;
          }
        }
      }
      final ink = gradient > 165;
      int shade(int sum) => ink
          ? (sum / samples * .38).round()
          : ((sum / samples / 28).round() * 28).clamp(0, 255);
      output[i] = shade(red);
      output[i + 1] = shade(green);
      output[i + 2] = shade(blue);
      output[i + 3] = input[i + 3];
    }
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(output);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  try {
    final codec = await descriptor.instantiateCodec();
    try {
      final frame = await codec.getNextFrame();
      try {
        final data = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (data == null) throw StateError('Portrait encoding failed');
        return base64Encode(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  } finally {
    descriptor.dispose();
    buffer.dispose();
  }
}
