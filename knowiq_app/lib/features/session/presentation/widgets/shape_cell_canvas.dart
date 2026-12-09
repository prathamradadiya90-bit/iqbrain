import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../cognitive_engine/domain/question_item.dart';

/// Vector CustomPainter rendering crisp, color-blind-safe geometric tokens
/// adapting seamlessly to Light/Dark KnowColors palettes.
class ShapeCellCanvas extends StatelessWidget {
  final VisualCell cell;
  final double size;

  const ShapeCellCanvas({
    super.key,
    required this.cell,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: List.generate(
        cell.count,
        (_) => Transform.rotate(
          angle: cell.rotationDeg * math.pi / 180.0,
          child: CustomPaint(
            size: Size.square(size),
            painter: _VectorShapePainter(
              shape: cell.shape,
              striped: cell.striped,
              primary: c.primary,
              emerald: c.emerald,
              pipColor: c.surface,
            ),
          ),
        ),
      ),
    );
  }
}

class _VectorShapePainter extends CustomPainter {
  final ShapeKind shape;
  final bool striped;
  final Color primary;
  final Color emerald;
  final Color pipColor;

  _VectorShapePainter({
    required this.shape,
    required this.striped,
    required this.primary,
    required this.emerald,
    required this.pipColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    switch (shape) {
      case ShapeKind.triangle:
        path
          ..moveTo(w * 0.5, h * 0.1)
          ..lineTo(w * 0.9, h * 0.88)
          ..lineTo(w * 0.1, h * 0.88)
          ..close();
      case ShapeKind.square:
        path
          ..moveTo(w * 0.14, h * 0.14)
          ..lineTo(w * 0.68, h * 0.14)
          ..lineTo(w * 0.86, h * 0.32)
          ..lineTo(w * 0.86, h * 0.86)
          ..lineTo(w * 0.14, h * 0.86)
          ..close();
      case ShapeKind.circle:
        path.addOval(Rect.fromCircle(
          center: Offset(w * 0.5, h * 0.5),
          radius: w * 0.38,
        ));
      case ShapeKind.diamond:
        path
          ..moveTo(w * 0.5, h * 0.08)
          ..lineTo(w * 0.92, h * 0.5)
          ..lineTo(w * 0.5, h * 0.92)
          ..lineTo(w * 0.08, h * 0.5)
          ..close();
    }

    final baseColor = striped ? emerald : primary;
    canvas.drawPath(
      path,
      Paint()
        ..color = striped ? baseColor.withValues(alpha: 0.22) : baseColor
        ..style = PaintingStyle.fill,
    );

    if (striped) {
      canvas.save();
      canvas.clipPath(path);
      final stripePaint = Paint()
        ..color = baseColor
        ..strokeWidth = 2.1;
      for (var x = -w; x < w * 2; x += 6) {
        canvas.drawLine(Offset(x, 0), Offset(x + w, h), stripePaint);
      }
      canvas.restore();
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = baseColor
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );

    if (shape == ShapeKind.circle) {
      canvas.drawCircle(
        Offset(w * 0.5, h * 0.24),
        w * 0.09,
        Paint()..color = striped ? primary : pipColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VectorShapePainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.striped != striped ||
      oldDelegate.primary != primary ||
      oldDelegate.emerald != emerald ||
      oldDelegate.pipColor != pipColor;
}
