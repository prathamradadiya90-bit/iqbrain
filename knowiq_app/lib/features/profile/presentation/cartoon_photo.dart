import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/widgets/know_brand_widgets.dart';

/// Combined result of on-device photo cartoonization + database trait matching.
class CartoonPhotoResult {
  const CartoonPhotoResult({
    required this.cartoonPortraitBase64,
    required this.matchedAvatar,
  });

  final String cartoonPortraitBase64;
  final KnowAvatarConfig matchedAvatar;
}

int _nearestPaletteIndex(List<Color> palette, int r, int g, int b) {
  var bestIdx = 0;
  var bestDist = 1 << 30;
  for (var i = 0; i < palette.length; i++) {
    final c = palette[i];
    final cr = (c.r * 255).round();
    final cg = (c.g * 255).round();
    final cb = (c.b * 255).round();
    final dr = cr - r;
    final dg = cg - g;
    final db = cb - b;
    final dist = dr * dr + dg * dg + db * db;
    if (dist < bestDist) {
      bestDist = dist;
      bestIdx = i;
    }
  }
  return bestIdx;
}

({int r, int g, int b}) _sampleBox(
  Uint8List rgba,
  int width,
  int height,
  double x0,
  double y0,
  double x1,
  double y1,
) {
  final minX = (width * x0).round().clamp(0, width - 1);
  final maxX = (width * x1).round().clamp(minX + 1, width);
  final minY = (height * y0).round().clamp(0, height - 1);
  final maxY = (height * y1).round().clamp(minY + 1, height);
  var r = 0, g = 0, b = 0, count = 0;
  for (var y = minY; y < maxY; y += 2) {
    for (var x = minX; x < maxX; x += 2) {
      final i = (y * width + x) * 4;
      r += rgba[i];
      g += rgba[i + 1];
      b += rgba[i + 2];
      count++;
    }
  }
  if (count == 0) return (r: 128, g: 128, b: 128);
  return (r: r ~/ count, g: g ~/ count, b: b ~/ count);
}

({
  Uint8List output,
  int hairR,
  int hairG,
  int hairB,
  int skinR,
  int skinG,
  int skinB,
  int outfitR,
  int outfitG,
  int outfitB,
  int bgR,
  int bgG,
  int bgB,
}) _processCartoonAndSample(Uint8List input, int width, int height) {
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
          final difference = (input[j] - r).abs() +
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

  final hairRgb = _sampleBox(input, width, height, 0.30, 0.08, 0.70, 0.25);
  final skinRgb = _sampleBox(input, width, height, 0.35, 0.32, 0.65, 0.56);
  final outfitRgb = _sampleBox(input, width, height, 0.25, 0.72, 0.75, 0.94);
  final bgRgb = _sampleBox(input, width, height, 0.04, 0.05, 0.20, 0.25);
  return (
    output: output,
    hairR: hairRgb.r,
    hairG: hairRgb.g,
    hairB: hairRgb.b,
    skinR: skinRgb.r,
    skinG: skinRgb.g,
    skinB: skinRgb.b,
    outfitR: outfitRgb.r,
    outfitG: outfitRgb.g,
    outfitB: outfitRgb.b,
    bgR: bgRgb.r,
    bgG: bgRgb.g,
    bgB: bgRgb.b,
  );
}

/// On-device photo-to-cartoon pipeline:
/// 1. Bilateral smoothing + ink contours for crisp cartoon portrait output.
/// 2. Region sampling (hair/face/outfit/background) matching the closest Male or
///    Female Cartoon Avatar profile from KnowIQ's on-device trait database.
Future<CartoonPhotoResult> analyzeAndCartoonPhoto(
  ui.Image photo, {
  String genderStyle = 'female',
}) async {
  final raw = await photo.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  if (raw == null) throw StateError('Photo pixels unavailable');
  final input = Uint8List.fromList(
    raw.buffer.asUint8List(raw.offsetInBytes, raw.lengthInBytes),
  );
  final width = photo.width;
  final height = photo.height;
  final processed = await Isolate.run(
    () => _processCartoonAndSample(input, width, height),
  );
  final output = processed.output;

  final hairIdx = _nearestPaletteIndex(
    KnowAvatarConfig.hairPalette,
    processed.hairR,
    processed.hairG,
    processed.hairB,
  );
  final skinIdx = _nearestPaletteIndex(
    KnowAvatarConfig.skinPalette,
    processed.skinR,
    processed.skinG,
    processed.skinB,
  );
  final outfitIdx = _nearestPaletteIndex(
    KnowAvatarConfig.outfitPalette,
    processed.outfitR,
    processed.outfitG,
    processed.outfitB,
  );
  final bgIdx = _nearestPaletteIndex(
    KnowAvatarConfig.bgPalette,
    processed.bgR,
    processed.bgG,
    processed.bgB,
  );

  final matched = KnowAvatarConfig(
    usePhoto: false,
    bgIndex: bgIdx,
    skinIndex: skinIdx,
    hairIndex: hairIdx,
    hairStyle: (processed.hairR + processed.outfitB) % 4,
    outfitIndex: outfitIdx,
    glasses: (processed.hairG - processed.skinG).abs() < 36,
    genderStyle: genderStyle,
    expression: 0,
  );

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
        final b64 = base64Encode(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        return CartoonPhotoResult(
          cartoonPortraitBase64: b64,
          matchedAvatar: matched,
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

/// Backward-compatible wrapper returning only the cel-shaded PNG base64 portrait.
Future<String> cartoonPhoto(ui.Image photo) async {
  final res = await analyzeAndCartoonPhoto(photo);
  return res.cartoonPortraitBase64;
}
