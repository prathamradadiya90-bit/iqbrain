import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../constants/brand_tokens.dart';
import '../constants/motion_tokens.dart';
import '../theme/app_theme.dart';

/// Soft, natural bouncing scroll physics across touch, mouse, and trackpad.
class KnowBouncingScrollBehavior extends MaterialScrollBehavior {
  const KnowBouncingScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}

/// Gentle continuous vertical float animation for active Duolingo-style START badges & nodes.
class KnowFloatingPulse extends StatefulWidget {
  final Widget child;
  final double distance;

  const KnowFloatingPulse({
    super.key,
    required this.child,
    this.distance = 4.0,
  });

  @override
  State<KnowFloatingPulse> createState() => _KnowFloatingPulseState();
}

class _KnowFloatingPulseState extends State<KnowFloatingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (KnowMotionTokens.isReduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final dy = -widget.distance * Curves.easeInOut.transform(_ctrl.value);
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: widget.child,
    );
  }
}

/// Smoothly counts an integer value toward [value] using GPU-friendly interpolation.
class KnowAnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;

  const KnowAnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = KnowMotionTokens.celebration,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = KnowMotionTokens.duration(context, duration);
    if (effectiveDuration == Duration.zero) {
      return Text('$prefix$value$suffix', style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: effectiveDuration,
      curve: KnowMotionTokens.easeOut,
      builder: (_, v, _) => Text('$prefix${v.round()}$suffix', style: style),
    );
  }
}

/// Smoothly animates a horizontal progress bar without layout shifts.
class KnowAnimatedProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? color;
  final Color? backgroundColor;
  final Duration duration;

  const KnowAnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.backgroundColor,
    this.duration = KnowMotionTokens.card,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final clamped = value.clamp(0.0, 1.0);
    final effectiveDuration = KnowMotionTokens.duration(context, duration);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: clamped),
        duration: effectiveDuration,
        curve: KnowMotionTokens.easeOut,
        builder: (_, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          backgroundColor: backgroundColor ?? c.surfaceSubtle,
          color: color ?? c.primary,
        ),
      ),
    );
  }
}

/// Stroke-drawn SVG-style checkmark with optional subtle expanding success ring.
class KnowAnimatedCheckmark extends StatelessWidget {
  final double size;
  final Color? color;
  final bool showRing;
  final double strokeWidth;

  const KnowAnimatedCheckmark({
    super.key,
    this.size = 24,
    this.color,
    this.showRing = false,
    this.strokeWidth = 2.6,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final effectiveColor = color ?? c.emerald;
    final effectiveDuration =
        KnowMotionTokens.duration(context, KnowMotionTokens.celebration);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: effectiveDuration,
        curve: KnowMotionTokens.easeOut,
        builder: (_, progress, _) => CustomPaint(
          painter: _CheckmarkPainter(
            progress: effectiveDuration == Duration.zero ? 1.0 : progress,
            color: effectiveColor,
            strokeWidth: strokeWidth,
            showRing: showRing,
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;
  final bool showRing;

  _CheckmarkPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.showRing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    if (showRing) {
      final ringProgress = (progress * 1.4).clamp(0.0, 1.0);
      final ringPaint = Paint()
        ..color = color.withValues(alpha: 0.18 * (1.0 - ringProgress * 0.4))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(
        center,
        (size.width / 2 - strokeWidth) * (0.7 + 0.3 * ringProgress),
        ringPaint,
      );
    }

    final p1 = Offset(size.width * 0.24, size.height * 0.52);
    final p2 = Offset(size.width * 0.43, size.height * 0.70);
    final p3 = Offset(size.width * 0.76, size.height * 0.32);

    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress <= 0.45) {
      final t = (progress / 0.45).clamp(0.0, 1.0);
      path.lineTo(
        p1.dx + (p2.dx - p1.dx) * t,
        p1.dy + (p2.dy - p1.dy) * t,
      );
    } else {
      path.lineTo(p2.dx, p2.dy);
      final t = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
      path.lineTo(
        p2.dx + (p3.dx - p2.dx) * t,
        p2.dy + (p3.dy - p2.dy) * t,
      );
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = strokeWidth;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckmarkPainter old) =>
      old.progress != progress || old.color != color || old.showRing != showRing;
}

/// Subtle initial-mount fade + 8px vertical slide that never replays on back nav.
class KnowEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final int? delayMs;
  final Duration duration;
  final double offsetY;

  const KnowEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.delayMs,
    this.duration = KnowMotionTokens.card,
    this.offsetY = 8.0,
  });

  @override
  State<KnowEntrance> createState() => _KnowEntranceState();
}

class _KnowEntranceState extends State<KnowEntrance> {
  bool _visible = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final effectiveDelay = widget.delayMs != null
        ? Duration(milliseconds: widget.delayMs!)
        : widget.delay;
    if (effectiveDelay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _visible = true);
      });
    } else {
      _timer = Timer(effectiveDelay, () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = KnowMotionTokens.isReduced(context);
    if (reduced) return widget.child;

    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: widget.duration,
      curve: KnowMotionTokens.easeOut,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : Offset(0, widget.offsetY / 100),
        duration: widget.duration,
        curve: KnowMotionTokens.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Clean, accessible empty state with subtle entrance, clear copy, and next action.
class KnowEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const KnowEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return KnowEntrance(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
          border: Border.all(color: c.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: c.primary, size: 24),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: c.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Smooth fade + 8px vertical slide route transition respecting Reduced Motion.
class KnowPageRoute<T> extends PageRouteBuilder<T> {
  KnowPageRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
          transitionDuration: KnowMotionTokens.page,
          reverseTransitionDuration: KnowMotionTokens.card,
          pageBuilder: (ctx, _, _) => builder(ctx),
          transitionsBuilder: (ctx, animation, _, child) {
            if (KnowMotionTokens.isReduced(ctx)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: KnowMotionTokens.easeOut,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

enum KnowToastKind { success, info, warning, error }

/// Non-intrusive contextual toast with icon, clear contrast, and manual dismiss.
void showKnowToast(
  BuildContext context, {
  required String message,
  KnowToastKind kind = KnowToastKind.info,
  Duration? duration,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final c = context.kc;
  final (icon, accent) = switch (kind) {
    KnowToastKind.success => (Icons.check_circle_rounded, c.emerald),
    KnowToastKind.warning => (Icons.warning_amber_rounded, c.amber),
    KnowToastKind.error => (Icons.error_outline_rounded, c.coral),
    KnowToastKind.info => (Icons.info_outline_rounded, c.primary),
  };

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: duration ??
          Duration(seconds: kind == KnowToastKind.error ? 5 : 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: accent.withValues(alpha: 0.45)),
      ),
      content: Row(
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(label: actionLabel, onPressed: onAction)
          : null,
    ),
  );
}

/// Elastic spring pop-in animation for combo pills, +XP bursts, and solved banners.
class KnowSpringPop extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const KnowSpringPop({
    super.key,
    required this.child,
    this.duration = KnowMotionTokens.celebration,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = KnowMotionTokens.duration(context, duration);
    if (effectiveDuration == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.68, end: 1.0),
      duration: effectiveDuration,
      curve: Curves.easeOutBack,
      builder: (_, scale, inner) => Transform.scale(
        scale: scale,
        child: Opacity(
          opacity: ((scale - 0.68) / 0.32).clamp(0.0, 1.0),
          child: inner,
        ),
      ),
      child: child,
    );
  }
}

/// Subtle damped horizontal micro-shake for wrong-answer tactile feedback.
class KnowMicroShake extends StatelessWidget {
  final Widget child;
  final double distance;

  const KnowMicroShake({
    super.key,
    required this.child,
    this.distance = 6.0,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = KnowMotionTokens.duration(
      context,
      const Duration(milliseconds: 340),
    );
    if (effectiveDuration == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: effectiveDuration,
      curve: Curves.linear,
      builder: (_, t, inner) {
        final dx = math.sin(t * math.pi * 6) * distance * (1.0 - t);
        return Transform.translate(offset: Offset(dx, 0), child: inner);
      },
      child: child,
    );
  }
}
