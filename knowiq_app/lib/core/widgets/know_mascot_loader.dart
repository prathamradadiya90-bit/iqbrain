import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/motion_tokens.dart';
import '../theme/app_theme.dart';
import 'know_brand_widgets.dart';

/// Branded KnowIQ? mascot gliding along a seamless figure-8 infinity path.
/// Adapts to the active chapter's accent color and respects reduced-motion accessibility.
class KnowMascotInfinityLoader extends StatefulWidget {
  final Color? accentColor;
  final String? label;
  final double size;

  const KnowMascotInfinityLoader({
    super.key,
    this.accentColor,
    this.label,
    this.size = 112,
  });

  @override
  State<KnowMascotInfinityLoader> createState() =>
      _KnowMascotInfinityLoaderState();
}

class _KnowMascotInfinityLoaderState extends State<KnowMascotInfinityLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final accent = widget.accentColor ?? c.primary;
    final reduced = KnowMotionTokens.isReduced(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size * 1.45,
          height: widget.size * 0.72,
          child: reduced
              ? CustomPaint(
                  painter: _InfinityPathPainter(
                    progress: 0.15,
                    accent: accent,
                    secondary: c.secondary,
                    trackColor: c.border,
                  ),
                )
              : AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) => CustomPaint(
                    painter: _InfinityPathPainter(
                      progress: _ctrl.value,
                      accent: accent,
                      secondary: c.secondary,
                      trackColor: c.border,
                    ),
                  ),
                ),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 10),
          Text(
            widget.label!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}

class _InfinityPathPainter extends CustomPainter {
  final double progress;
  final Color accent;
  final Color secondary;
  final Color trackColor;

  const _InfinityPathPainter({
    required this.progress,
    required this.accent,
    required this.secondary,
    required this.trackColor,
  });

  Offset _lemniscatePoint(double t, double cx, double cy, double a) {
    final sinT = math.sin(t);
    final cosT = math.cos(t);
    final denom = 1.0 + sinT * sinT;
    final x = cx + (a * cosT) / denom;
    final y = cy + (a * sinT * cosT) / denom;
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final a = size.width * 0.38;

    // 1. Subtle infinity track
    final trackPath = Path();
    const steps = 80;
    for (var i = 0; i <= steps; i++) {
      final t = (i / steps) * math.pi * 2;
      final pt = _lemniscatePoint(t, cx, cy, a);
      if (i == 0) {
        trackPath.moveTo(pt.dx, pt.dy);
      } else {
        trackPath.lineTo(pt.dx, pt.dy);
      }
    }
    trackPath.close();

    canvas.drawPath(
      trackPath,
      Paint()
        ..color = trackColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // 2. Glowing comet trail behind mascot
    final headAngle = progress * math.pi * 2;
    for (var k = 10; k >= 1; k--) {
      final trailT = headAngle - k * 0.11;
      final pt = _lemniscatePoint(trailT, cx, cy, a);
      final alpha = (1.0 - k / 11.0) * 0.42;
      canvas.drawCircle(
        pt,
        3.0 + (1.0 - k / 11.0) * 5.0,
        Paint()..color = accent.withValues(alpha: alpha),
      );
    }

    // 3. Branded mascot orb derived from KnowLogo
    final mascotPt = _lemniscatePoint(headAngle, cx, cy, a);
    canvas.drawCircle(
      mascotPt,
      13,
      Paint()..color = accent,
    );
    canvas.drawCircle(
      mascotPt,
      13,
      Paint()
        ..color = secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Mini '?' spark inside the mascot orb
    final tp = TextPainter(
      text: const TextSpan(
        text: '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w900,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(mascotPt.dx - tp.width / 2, mascotPt.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _InfinityPathPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accent != accent;
}

/// Compact inline branded logo badge with optional infinity loader.
class KnowBrandedLoadingCard extends StatelessWidget {
  final String message;
  final Color? accentColor;

  const KnowBrandedLoadingCard({
    super.key,
    required this.message,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KnowLogo(size: 40, variant: KnowLogoVariant.iconOnly),
            const SizedBox(height: 14),
            KnowMascotInfinityLoader(
              accentColor: accentColor,
              label: message,
            ),
          ],
        ),
      ),
    );
  }
}
