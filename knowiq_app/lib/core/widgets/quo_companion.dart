import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/brand_tokens.dart';
import '../theme/app_theme.dart';

enum QuoMood {
  idle,
  welcome,
  curious,
  thinking,
  happy,
  celebrate,
  encourage,
  surprised,
  explaining,
  resting,
}

enum QuoAccessory {
  none('Classic Quo', 0),
  gradCap('Scholar Cap', 50),
  headphones('Focus Phones', 150),
  scarf('Cozy Scarf', 300),
  crown('Thinker Crown', 500);

  final String label;
  final int requiredXp;
  const QuoAccessory(this.label, this.requiredXp);
}

/// Original vector KnowIQ? mascot ("Quo") supporting all 8+ emotional expressions.
class QuoMascot extends StatelessWidget {
  final QuoMood mood;
  final double size;
  final QuoAccessory accessory;

  const QuoMascot({
    super.key,
    required this.mood,
    this.size = 64,
    this.accessory = QuoAccessory.none,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _QuoPainter(
          mood: mood,
          accessory: accessory,
          primary: c.primary,
          lime: c.secondary,
          coral: c.coral,
          blue: c.mutedBlue,
          yellow: c.warmYellow,
          ink: const Color(0xFF171725),
          visor: const Color(0xFFFAF9F5),
        ),
      ),
    );
  }
}

class _QuoPainter extends CustomPainter {
  final QuoMood mood;
  final QuoAccessory accessory;
  final Color primary;
  final Color lime;
  final Color coral;
  final Color blue;
  final Color yellow;
  final Color ink;
  final Color visor;

  _QuoPainter({
    required this.mood,
    required this.accessory,
    required this.primary,
    required this.lime,
    required this.coral,
    required this.blue,
    required this.yellow,
    required this.ink,
    required this.visor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 80.0;
    canvas.save();
    canvas.scale(s, s);

    final tilt = switch (mood) {
      QuoMood.thinking || QuoMood.curious => -0.05,
      QuoMood.happy => 0.04,
      QuoMood.surprised => -0.04,
      _ => 0.0,
    };
    canvas.translate(40, 40);
    canvas.rotate(tilt);
    canvas.translate(-40, -40);

    final badgeColor = switch (mood) {
      QuoMood.celebrate => yellow,
      QuoMood.encourage || QuoMood.surprised => coral,
      QuoMood.thinking || QuoMood.curious => blue,
      QuoMood.explaining => primary,
      _ => lime,
    };

    // Antenna question-spark curl
    final antPaint = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    final antPath = Path()
      ..moveTo(40, 16)
      ..cubicTo(40, 11, 45, 8, 48, 11)
      ..cubicTo(50, 13, 48, 16, 45, 16);
    canvas.drawPath(antPath, antPaint);
    canvas.drawCircle(const Offset(40, 7), 3.6, Paint()..color = badgeColor);

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, 16, 48, 50),
        const Radius.circular(24),
      ),
      Paint()..color = primary,
    );

    // Arms
    final armPaint = Paint()
      ..color = Color.lerp(primary, ink, 0.22)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(16, 42)
        ..quadraticBezierTo(10, 41, 14, 50),
      armPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(64, 42)
        ..quadraticBezierTo(70, 41, 66, 50),
      armPaint,
    );

    // Visor face
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(21, 24, 38, 32),
        const Radius.circular(16),
      ),
      Paint()..color = visor,
    );

    // Rosy cheeks
    final cheekPaint = Paint()..color = coral.withValues(alpha: 0.42);
    canvas.drawCircle(const Offset(26, 42), 3.0, cheekPaint);
    canvas.drawCircle(const Offset(54, 42), 3.0, cheekPaint);

    // Eyes
    final eyeFill = Paint()..color = ink;
    final eyeLine = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    final sparkle = Paint()..color = Colors.white;

    switch (mood) {
      case QuoMood.happy:
      case QuoMood.celebrate:
        canvas.drawArc(
          const Rect.fromLTWH(26.5, 33, 10, 7),
          math.pi,
          math.pi,
          false,
          eyeLine,
        );
        canvas.drawArc(
          const Rect.fromLTWH(43.5, 33, 10, 7),
          math.pi,
          math.pi,
          false,
          eyeLine,
        );
      case QuoMood.resting:
        canvas.drawArc(
          const Rect.fromLTWH(26.5, 33, 10, 6),
          0,
          math.pi,
          false,
          eyeLine,
        );
        canvas.drawArc(
          const Rect.fromLTWH(43.5, 33, 10, 6),
          0,
          math.pi,
          false,
          eyeLine,
        );
      case QuoMood.thinking:
      case QuoMood.curious:
        canvas.drawCircle(const Offset(32, 36), 4.6, eyeFill);
        canvas.drawCircle(const Offset(48, 34.5), 5.3, eyeFill);
        canvas.drawCircle(const Offset(33.4, 34.4), 1.5, sparkle);
        canvas.drawCircle(const Offset(49.5, 33.0), 1.7, sparkle);
        canvas.drawLine(
          const Offset(43, 27),
          const Offset(53, 25),
          eyeLine..strokeWidth = 2.2,
        );
      case QuoMood.surprised:
        canvas.drawCircle(const Offset(32, 36), 5.8, eyeFill);
        canvas.drawCircle(const Offset(48, 36), 5.8, eyeFill);
        canvas.drawCircle(const Offset(33.8, 34.0), 2.1, sparkle);
        canvas.drawCircle(const Offset(49.8, 34.0), 2.1, sparkle);
      default:
        canvas.drawCircle(const Offset(32, 36), 4.8, eyeFill);
        canvas.drawCircle(const Offset(48, 36), 4.8, eyeFill);
        canvas.drawCircle(const Offset(33.5, 34.3), 1.7, sparkle);
        canvas.drawCircle(const Offset(49.5, 34.3), 1.7, sparkle);
    }

    // Mouth
    final mouthStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round;

    switch (mood) {
      case QuoMood.celebrate:
      case QuoMood.happy:
        final p = Path()
          ..moveTo(34, 45)
          ..quadraticBezierTo(40, 52, 46, 45)
          ..close();
        canvas.drawPath(p, Paint()..color = coral);
        canvas.drawPath(p, mouthStroke..strokeWidth = 2.0);
      case QuoMood.thinking:
        canvas.drawLine(const Offset(36, 47), const Offset(44, 47), mouthStroke);
      case QuoMood.surprised:
        canvas.drawCircle(const Offset(40, 47), 3.2, Paint()..color = coral);
        canvas.drawCircle(const Offset(40, 47), 3.2, mouthStroke..strokeWidth = 2.0);
      default:
        canvas.drawPath(
          Path()
            ..moveTo(35, 45.5)
            ..quadraticBezierTo(40, 49.5, 45, 45.5),
          mouthStroke,
        );
    }

    // Optional XP-unlocked accessory
    switch (accessory) {
      case QuoAccessory.none:
        break;
      case QuoAccessory.gradCap:
        final cap = Path()
          ..moveTo(40, 6)
          ..lineTo(60, 14)
          ..lineTo(40, 21)
          ..lineTo(20, 14)
          ..close();
        canvas.drawPath(cap, Paint()..color = ink);
        canvas.drawLine(
          const Offset(56, 15),
          const Offset(56, 25),
          Paint()
            ..color = yellow
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
      case QuoAccessory.headphones:
        final band = Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2;
        canvas.drawArc(
          const Rect.fromLTWH(13, 12, 54, 42),
          math.pi,
          math.pi,
          false,
          band,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 29, 7, 16),
            const Radius.circular(4),
          ),
          Paint()..color = coral,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(63, 29, 7, 16),
            const Radius.circular(4),
          ),
          Paint()..color = coral,
        );
      case QuoAccessory.scarf:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(18, 56, 44, 9),
            const Radius.circular(4.5),
          ),
          Paint()..color = coral,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(46, 58, 10, 14),
            const Radius.circular(3.5),
          ),
          Paint()..color = coral,
        );
      case QuoAccessory.crown:
        final crown = Path()
          ..moveTo(26, 17)
          ..lineTo(29, 7)
          ..lineTo(35, 13)
          ..lineTo(40, 5)
          ..lineTo(45, 13)
          ..lineTo(51, 7)
          ..lineTo(54, 17)
          ..close();
        canvas.drawPath(crown, Paint()..color = yellow);
        canvas.drawPath(
          crown,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _QuoPainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.accessory != accessory ||
      oldDelegate.primary != primary;
}

/// Friendly KnowIQ? companion callout banner pairing QuoMascot with concise message.
class QuoCompanion extends StatelessWidget {
  final QuoMood mood;
  final String message;
  final double size;
  final QuoAccessory accessory;

  const QuoCompanion({
    super.key,
    required this.mood,
    required this.message,
    this.size = 44,
    this.accessory = QuoAccessory.none,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final accent = switch (mood) {
      QuoMood.celebrate => c.amber,
      QuoMood.encourage => c.emerald,
      QuoMood.surprised => c.coral,
      _ => c.primary,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: size,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          QuoMascot(mood: mood, size: size, accessory: accessory),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
