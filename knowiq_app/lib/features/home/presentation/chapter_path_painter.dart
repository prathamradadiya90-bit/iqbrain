import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../cognitive_engine/domain/curriculum_catalog.dart';

/// Computes deterministic horizontal offset for each task node based on the
/// chapter's organic [ChapterPathStyle].
double chapterNodeOffsetX(ChapterPathStyle style, int index) {
  switch (style) {
    case ChapterPathStyle.riverCrossing:
      // Sweeping sinusoidal river bend with stepping-stone cadence.
      return math.sin(index * 0.78) * 56.0;
    case ChapterPathStyle.squareLabyrinth:
      // 90-degree square maze switchback (left -> right -> down -> left).
      const pattern = [0.0, 56.0, 56.0, 0.0, -56.0, -56.0];
      return pattern[index % pattern.length];
    case ChapterPathStyle.zigzagSwitchback:
      // Crisp alpine / canyon diagonal switchback.
      const zigzag = [-54.0, -18.0, 18.0, 54.0, 18.0, -18.0];
      return zigzag[index % zigzag.length];
    case ChapterPathStyle.planetOrbit:
      // Elliptical cosmic orbit hopping from planet to planet.
      return math.sin(index * 0.62) * 60.0 + math.cos(index * 1.24) * 14.0;
  }
}

/// CustomPainter that draws chapter-specific organic progression paths
/// (River Crossing, Square Labyrinth, Zigzag Switchback, Planet Orbit)
/// behind the scrollable task nodes.
class ChapterPathPainter extends CustomPainter {
  final ChapterPathStyle style;
  final int taskCount;
  final int completedCount;
  final Color accentColor;
  final Color trackColor;

  const ChapterPathPainter({
    required this.style,
    required this.taskCount,
    required this.completedCount,
    required this.accentColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (taskCount < 2 || size.height <= 0) return;

    final centerX = size.width / 2;
    final stepY = size.height / taskCount;
    final points = <Offset>[
      for (var i = 0; i < taskCount; i++)
        Offset(
          centerX + chapterNodeOffsetX(style, i),
          stepY * i + stepY * 0.42,
        ),
    ];

    final fullPath = _buildPath(points);

    // 1. Background environmental ribbon / track
    switch (style) {
      case ChapterPathStyle.riverCrossing:
        final riverGlow = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 28
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = accentColor.withValues(alpha: 0.12);
        canvas.drawPath(fullPath, riverGlow);
        break;
      case ChapterPathStyle.squareLabyrinth:
        final wallPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.square
          ..strokeJoin = StrokeJoin.miter
          ..color = trackColor.withValues(alpha: 0.35);
        canvas.drawPath(fullPath, wallPaint);
        break;
      case ChapterPathStyle.zigzagSwitchback:
        final ridgePaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = trackColor.withValues(alpha: 0.32);
        canvas.drawPath(fullPath, ridgePaint);
        break;
      case ChapterPathStyle.planetOrbit:
        // Faint orbital rings around every 2nd node
        final ringPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = accentColor.withValues(alpha: 0.20);
        for (var i = 0; i < points.length; i += 2) {
          canvas.drawOval(
            Rect.fromCenter(center: points[i], width: 108, height: 42),
            ringPaint,
          );
        }
        break;
    }

    // 2. Dashed upcoming trail along the full path
    final upcomingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..color = trackColor.withValues(alpha: 0.72);
    _drawDashedPath(canvas, fullPath, upcomingPaint, dash: 9, gap: 7);

    // 3. Completed solid glowing path up to completedCount
    final activeIndex = completedCount.clamp(0, points.length - 1);
    if (activeIndex > 0) {
      final donePath = _buildPath(points.sublist(0, activeIndex + 1));
      final donePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = accentColor.withValues(alpha: 0.85);
      canvas.drawPath(donePath, donePaint);
    }
  }

  Path _buildPath(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final prev = pts[i - 1];
      final curr = pts[i];
      switch (style) {
        case ChapterPathStyle.riverCrossing:
        case ChapterPathStyle.planetOrbit:
          final midY = (prev.dy + curr.dy) / 2;
          path.cubicTo(prev.dx, midY, curr.dx, midY, curr.dx, curr.dy);
          break;
        case ChapterPathStyle.squareLabyrinth:
          // Orthogonal step: horizontal first, then vertical.
          if ((prev.dx - curr.dx).abs() > 1) {
            path.lineTo(curr.dx, prev.dy);
          }
          path.lineTo(curr.dx, curr.dy);
          break;
        case ChapterPathStyle.zigzagSwitchback:
          path.lineTo(curr.dx, curr.dy);
          break;
      }
    }
    return path;
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 8,
    double gap = 6,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant ChapterPathPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.taskCount != taskCount ||
      oldDelegate.completedCount != completedCount ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.trackColor != trackColor;
}
