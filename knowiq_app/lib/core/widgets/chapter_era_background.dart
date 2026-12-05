import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/motion_tokens.dart';
import '../../features/cognitive_engine/domain/curriculum_catalog.dart';

/// Full-screen multi-stop color-graded scenic background per Chapter × Unit sub-theme (100 worlds).
/// Supports 60fps scroll-driven depth parallax without triggering widget tree rebuilds.
class ChapterEraBackground extends StatefulWidget {
  const ChapterEraBackground({
    super.key,
    required this.chapter,
    required this.isDark,
    required this.child,
    this.unitIndex = 1,
    this.scrollOffset,
  });

  final ChapterThemeSpec chapter;
  final bool isDark;
  final Widget child;
  final int unitIndex;
  final ValueListenable<double>? scrollOffset;

  @override
  State<ChapterEraBackground> createState() => _ChapterEraBackgroundState();
}

class _ChapterEraBackgroundState extends State<ChapterEraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (KnowMotionTokens.isReduced(context)) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = CurriculumCatalog.unitGradient(
      widget.chapter,
      widget.unitIndex,
      widget.isDark,
    );
    final accent = CurriculumCatalog.unitAccent(
      widget.chapter,
      widget.unitIndex,
    );
    final merged = widget.scrollOffset != null
        ? Listenable.merge([_ambient, widget.scrollOffset!])
        : _ambient;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 580),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: merged,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _EraMotifPainter(
                      scene: widget.chapter.scene,
                      accent: accent,
                      isDark: widget.isDark,
                      phase: _ambient.value,
                      scrollPx: widget.scrollOffset?.value ?? 0.0,
                      unitIndex: widget.unitIndex,
                    ),
                  );
                },
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _EraMotifPainter extends CustomPainter {
  _EraMotifPainter({
    required this.scene,
    required this.accent,
    required this.isDark,
    required this.phase,
    required this.scrollPx,
    required this.unitIndex,
  });

  final ChapterScene scene;
  final Color accent;
  final bool isDark;
  final double phase;
  final double scrollPx;
  final int unitIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final drift = math.sin(phase * math.pi * 2) * 14;
    final parallaxFar = (scrollPx * 0.14) % 160.0;
    final parallaxMid = (scrollPx * 0.28) % 220.0;
    final unitAngle = (unitIndex - 1) * 0.18;

    final glowPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.24 : 0.17)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 54);

    // Dual parallax radial halos
    canvas.drawCircle(
      Offset(
        size.width * 0.84 - math.sin(unitAngle) * 24,
        size.height * 0.14 + drift - parallaxFar * 0.6,
      ),
      size.width * 0.34,
      glowPaint,
    );
    canvas.drawCircle(
      Offset(
        size.width * 0.14 + math.cos(unitAngle) * 20,
        size.height * 0.84 - drift + parallaxFar * 0.4,
      ),
      size.width * 0.28,
      glowPaint,
    );

    final stroke = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.26 : 0.19)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final fillSilhouette = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.15 : 0.11)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(0, -parallaxMid * 0.22);

    switch (scene) {
      case ChapterScene.jungle:
        for (int i = 0; i < 6; i++) {
          final cx = size.width * (0.08 + i * 0.18);
          final cy = size.height * (0.14 + ((i + unitIndex).isEven ? 0.05 : -0.02)) + drift * 0.4;
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, cy), width: 112, height: 48),
            fillSilhouette,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, cy), width: 112, height: 48),
            stroke,
          );
        }
        final hill = Path()
          ..moveTo(0, size.height + 60)
          ..lineTo(0, size.height * 0.88)
          ..quadraticBezierTo(size.width * 0.3, size.height * 0.78, size.width * 0.62, size.height * 0.89)
          ..quadraticBezierTo(size.width * 0.85, size.height * 0.94, size.width, size.height * 0.82)
          ..lineTo(size.width, size.height + 60)
          ..close();
        canvas.drawPath(hill, fillSilhouette);

      case ChapterScene.ancient:
        // Sandstone temple columns & sunburst arc
        canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.22), 54, stroke);
        for (double x = size.width * 0.12; x < size.width; x += size.width * 0.24) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, size.height * 0.72, 26, size.height * 0.28),
              const Radius.circular(4),
            ),
            fillSilhouette,
          );
        }

      case ChapterScene.school:
      case ChapterScene.college:
        // Architectural arches + crisp geometric compasses & notebook rule lines
        for (double y = 90; y < size.height; y += 56) {
          canvas.drawLine(
            Offset(0, y),
            Offset(size.width, y),
            stroke..color = accent.withValues(alpha: isDark ? 0.10 : 0.07),
          );
        }
        for (int i = 0; i < 4; i++) {
          canvas.drawCircle(
            Offset(size.width * 0.86, size.height * 0.64),
            50.0 + i * 32.0,
            stroke..color = accent.withValues(alpha: isDark ? 0.22 : 0.15),
          );
        }

      case ChapterScene.hospital:
        // Diagnostic ECG pulse telemetry & soft medical halo
        final path = Path()..moveTo(0, size.height * 0.24);
        for (double x = 0; x <= size.width; x += 24) {
          final step = (x / 24).round() % 6;
          final dy = step == 2 ? -28.0 : (step == 3 ? 20.0 : (step == 4 ? -10.0 : 0.0));
          path.lineTo(x, size.height * 0.24 + dy);
        }
        canvas.drawPath(path, stroke..strokeWidth = 2.6);
        canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.8), 64, fillSilhouette);

      case ChapterScene.modern:
        // Urban twilight skyscrapers silhouette
        final heights = [0.22, 0.30, 0.18, 0.34, 0.26, 0.29];
        final bw = size.width / heights.length;
        for (int i = 0; i < heights.length; i++) {
          final bh = size.height * heights[i];
          canvas.drawRect(
            Rect.fromLTWH(i * bw + 4, size.height - bh, bw - 8, bh),
            fillSilhouette,
          );
        }

      case ChapterScene.cyber:
        // Perspective cyber neon circuit grid
        for (double x = 0; x < size.width; x += 56) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), stroke);
        }
        for (double y = 0; y < size.height; y += 56) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), stroke);
        }

      case ChapterScene.ocean:
        // Layered ocean swell curves & rising bubbles
        for (int i = 0; i < 4; i++) {
          final y = size.height * (0.24 + i * 0.18) + drift * (i.isEven ? 0.5 : -0.5);
          canvas.drawArc(
            Rect.fromLTWH(-40, y, size.width + 80, 90),
            0,
            math.pi,
            false,
            stroke,
          );
        }
        for (int b = 0; b < 5; b++) {
          canvas.drawCircle(
            Offset(size.width * (0.18 + b * 0.17), size.height * (0.72 - b * 0.1) + drift),
            8.0 + b * 2,
            fillSilhouette,
          );
        }

      case ChapterScene.mountain:
        // Layered alpine peaks silhouette
        final ridge = Path()
          ..moveTo(0, size.height)
          ..lineTo(0, size.height * 0.82)
          ..lineTo(size.width * 0.24, size.height * 0.68)
          ..lineTo(size.width * 0.48, size.height * 0.84)
          ..lineTo(size.width * 0.76, size.height * 0.64)
          ..lineTo(size.width, size.height * 0.80)
          ..lineTo(size.width, size.height)
          ..close();
        canvas.drawPath(ridge, fillSilhouette);

      case ChapterScene.cosmic:
        // Nebula planetary orbits & twinkling constellations
        canvas.drawOval(
          Rect.fromCenter(center: Offset(size.width * 0.82, size.height * 0.2), width: 160, height: 64),
          stroke,
        );
        for (int s = 0; s < 14; s++) {
          final sx = size.width * ((s * 37 % 100) / 100.0);
          final sy = size.height * ((s * 61 % 90) / 100.0);
          canvas.drawCircle(Offset(sx, sy), (s % 3) + 1.5, fillSilhouette);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EraMotifPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.isDark != isDark ||
      oldDelegate.unitIndex != unitIndex ||
      (oldDelegate.scrollPx - scrollPx).abs() > 0.5 ||
      (oldDelegate.phase - phase).abs() > 0.01;
}
