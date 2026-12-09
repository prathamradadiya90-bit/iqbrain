import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/brand_tokens.dart';
import '../constants/motion_tokens.dart';
import '../theme/app_theme.dart';
import 'know_motion.dart';

/// Responsive screen-class helper supporting 320px compact mobile through 1920px+ desktop.
abstract final class KnowLayout {
  static double pagePadding(double width) {
    if (width < 360) return 14.0;
    if (width < BrandTokens.compactBreakpoint) return 18.0;
    if (width < BrandTokens.expandedBreakpoint) return 24.0;
    return 32.0;
  }

  static bool isCompact(double width) => width < BrandTokens.compactBreakpoint;
  static bool isExpanded(double width) =>
      width >= BrandTokens.expandedBreakpoint;
}

/// Flat interactive surface providing hover contrast tint, keyboard focus ring,
/// tactile press micro-scale, and optional tooltip — zero shadows.
class KnowInteractiveSurface extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final Color? color;
  final Color? hoverColor;
  final Border? border;
  final EdgeInsetsGeometry? padding;
  final String? tooltip;
  final bool enableHaptics;

  const KnowInteractiveSurface({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.color,
    this.hoverColor,
    this.border,
    this.padding,
    this.tooltip,
    this.enableHaptics = false,
  });

  @override
  State<KnowInteractiveSurface> createState() => _KnowInteractiveSurfaceState();
}

class _KnowInteractiveSurfaceState extends State<KnowInteractiveSurface> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final reduceMotion = KnowMotionTokens.isReduced(context);
    final interactive = widget.onTap != null;
    final scale = (_pressed && interactive && !reduceMotion) ? 0.97 : 1.0;

    final effectiveBg = _hovered && interactive
        ? (widget.hoverColor ?? c.surfaceSubtle)
        : (widget.color ?? c.surface);

    Widget content = AnimatedScale(
      scale: scale,
      duration: KnowMotionTokens.duration(context, KnowMotionTokens.button),
      curve: KnowMotionTokens.easeOut,
      child: Material(
        color: effectiveBg,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: widget.borderRadius,
          side: BorderSide(
            color: _focused
                ? c.primary
                : (widget.border?.top.color ??
                    (_hovered && interactive ? c.borderStrong : c.border)),
            width: _focused ? 2.0 : (widget.border?.top.width ?? 1.0),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: widget.padding ?? EdgeInsets.zero,
          child: widget.child,
        ),
      ),
    );

    if (interactive) {
      content = FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (widget.enableHaptics) HapticFeedback.selectionClick();
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: () {
            if (widget.enableHaptics) HapticFeedback.selectionClick();
            widget.onTap?.call();
          },
          child: content,
        ),
      );
    }

    if (widget.tooltip != null) {
      content = Tooltip(message: widget.tooltip!, child: content);
    }

    return content;
  }
}

/// Editorial structural container framed by crisp hairline rules instead of heavy shadows.
class KnowSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  final String? tooltip;

  const KnowSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return KnowInteractiveSurface(
      onTap: onTap,
      tooltip: tooltip,
      color: color ?? c.surface,
      padding: padding,
      borderRadius: BorderRadius.circular(BrandTokens.radiusLg),
      child: child,
    );
  }
}

/// Clean section header with larger readable title and optional trailing action.
class KnowSectionHeader extends StatelessWidget {
  final String label;
  final Widget? trailing;

  const KnowSectionHeader({
    super.key,
    required this.label,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
          color: c.textPrimary,
          fontWeight: FontWeight.w700,
        );
    if (trailing == null) {
      return Text(label, style: style);
    }
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(label, style: style),
        trailing!,
      ],
    );
  }
}

/// Primary action button with Duolingo-style physical 3D press-down into its darker lip.
class KnowPrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSuccess;
  final String? successLabel;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const KnowPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isSuccess = false,
    this.successLabel,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  State<KnowPrimaryButton> createState() => _KnowPrimaryButtonState();
}

class _KnowPrimaryButtonState extends State<KnowPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final enabled =
        widget.onPressed != null && !widget.isLoading && !widget.isSuccess;
    final onPrimary =
        widget.foregroundColor ?? Theme.of(context).colorScheme.onPrimary;
    final baseColor =
        widget.isSuccess ? c.emerald : (widget.backgroundColor ?? c.primary);
    final lipColor = Color.lerp(baseColor, Colors.black, 0.28)!;
    final reduce = KnowMotionTokens.isReduced(context);

    Widget inner;
    if (widget.isLoading) {
      inner = SizedBox(
        key: const ValueKey('btn_loading'),
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: onPrimary,
        ),
      );
    } else if (widget.isSuccess) {
      inner = Row(
        key: const ValueKey('btn_success'),
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          KnowAnimatedCheckmark(size: 20, color: onPrimary, strokeWidth: 2.4),
          if (widget.successLabel != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                widget.successLabel!,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: onPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      );
    } else {
      inner = Row(
        key: ValueKey('btn_idle_${widget.label}'),
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 20, color: onPrimary),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: onPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      );
    }

    final hasLip = enabled || widget.isSuccess;
    final lipHeight = (hasLip && !_pressed) ? 4.0 : 0.0;
    final pressOffset = (_pressed && enabled && !reduce) ? 3.5 : 0.0;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        margin: EdgeInsets.only(top: pressOffset),
        decoration: BoxDecoration(
          color: hasLip ? lipColor : Colors.transparent,
          borderRadius: BorderRadius.circular(BrandTokens.radiusMd + 2),
        ),
        padding: EdgeInsets.only(bottom: lipHeight),
        child: KnowInteractiveSurface(
          onTap: enabled ? widget.onPressed : null,
          color: hasLip ? baseColor : baseColor.withValues(alpha: 0.42),
          hoverColor: Color.lerp(baseColor, Colors.white, 0.08),
          border: Border.all(color: Colors.transparent),
          borderRadius: BorderRadius.circular(BrandTokens.radiusMd + 2),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: Center(
              child: AnimatedSwitcher(
                duration:
                    KnowMotionTokens.duration(context, KnowMotionTokens.instant),
                child: inner,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean non-mascot callout banner with an icon badge and concise guidance.
class KnowCalloutBanner extends StatelessWidget {
  final IconData icon;
  final Color? accentColor;
  final String message;
  final Widget? trailing;

  const KnowCalloutBanner({
    super.key,
    this.icon = Icons.auto_awesome_rounded,
    this.accentColor,
    required this.message,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final accent = accentColor ?? c.primary;
    return KnowSurfaceCard(
      color: accent.withValues(alpha: 0.08),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Interactive 3-step guide dialog helping first-time learners understand KnowIQ? in seconds.
Future<void> showKnowGuideSheet(BuildContext context) {
  final c = context.kc;
  return showKnowDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.borderStrong),
      ),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.lightbulb_rounded, color: c.primary, size: 20),
          ),
          const SizedBox(width: 10),
          const Expanded(child: Text('How KnowIQ? works')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GuideStepTile(
            step: '1',
            color: c.primary,
            softColor: c.primarySoft,
            title: "Play Today's Puzzles",
            subtitle: 'Tap Play Now on Home for 10 quick warm-up puzzles.',
          ),
          const SizedBox(height: 12),
          _GuideStepTile(
            step: '2',
            color: c.emerald,
            softColor: c.emeraldSoft,
            title: 'Pick any Skill anytime',
            subtitle: 'Open Skills to play Memory, Logic, Numbers, or Shapes.',
          ),
          const SizedBox(height: 12),
          _GuideStepTile(
            step: '3',
            color: c.amber,
            softColor: c.amberSoft,
            title: 'Build your daily streak',
            subtitle: 'Play 1 short game a day and check Progress to see growth.',
          ),
        ],
      ),
      actions: [
        KnowPrimaryButton(
          label: "Got it, let's play!",
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      ],
    ),
  );
}

class _GuideStepTile extends StatelessWidget {
  final String step;
  final Color color;
  final Color softColor;
  final String title;
  final String subtitle;

  const _GuideStepTile({
    required this.step,
    required this.color,
    required this.softColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: softColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            step,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(subtitle, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

/// Simple readable streak pill adapting cleanly across Light/Dark themes.
class KnowStreakPill extends StatelessWidget {
  final int days;
  final int freezes;
  final VoidCallback? onTap;

  const KnowStreakPill({
    super.key,
    required this.days,
    required this.freezes,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return KnowInteractiveSurface(
      onTap: onTap,
      tooltip: '$days day streak ($freezes streak save${freezes == 1 ? '' : 's'})',
      color: c.amberSoft,
      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
      border: Border.all(color: c.amber.withValues(alpha: 0.45)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded,
              size: 18, color: c.amber),
          const SizedBox(width: 6),
          Text(
            '$days day streak',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lightweight loading skeleton block for hydration/async transitions.
class KnowSkeletonBox extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;

  const KnowSkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 14,
  });

  @override
  State<KnowSkeletonBox> createState() => _KnowSkeletonBoxState();
}

class _KnowSkeletonBoxState extends State<KnowSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => Container(
        width: widget.width ?? double.infinity,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          color: Color.lerp(
            c.surfaceSubtle,
            c.border,
            reduce ? 0.35 : _ctrl.value * 0.55,
          ),
        ),
      ),
    );
  }
}

/// Safe spacing container for Adaptive Banners (>= 16dp vertical clearance).
class KnowAdSafeBox extends StatelessWidget {
  final Widget? adWidget;
  const KnowAdSafeBox({super.key, this.adWidget});

  @override
  Widget build(BuildContext context) {
    if (adWidget == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: BrandTokens.adBannerClearance,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Sponsored',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontSize: 10.5, letterSpacing: 0.4),
          ),
          const SizedBox(height: 4),
          SizedBox(height: 52, child: Center(child: adWidget)),
        ],
      ),
    );
  }
}

/// Smooth fade + subtle scale modal dialog helper respecting Reduce Motion.
Future<T?> showKnowDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduceMotion = KnowMotionTokens.isReduced(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration:
        reduceMotion ? Duration.zero : KnowMotionTokens.modal,
    pageBuilder: (ctx, _, _) => builder(ctx),
    transitionBuilder: (_, anim, _, child) {
      if (reduceMotion) return child;
      final curved =
          CurvedAnimation(parent: anim, curve: KnowMotionTokens.easeOut);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Randomized adult arithmetic gate compliant with Apple Guidelines 1.3 / 3.1.1.
class ParentalGateDialog extends StatefulWidget {
  final String purpose;
  const ParentalGateDialog({super.key, required this.purpose});

  static Future<bool> verify(BuildContext context,
      {required String purpose}) async {
    final result = await showKnowDialog<bool>(
      context: context,
      builder: (_) => ParentalGateDialog(purpose: purpose),
    );
    return result ?? false;
  }

  @override
  State<ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<ParentalGateDialog> {
  late final int _a;
  late final int _b;
  final _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _a = 6 + rng.nextInt(7);
    _b = 4 + rng.nextInt(6);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == _a * _b) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _error = 'Check your calculation and try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Parent / Adult Check'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'To continue to ${widget.purpose}, please solve this quick check:',
          ),
          const SizedBox(height: 12),
          Text(
            'What is $_a × $_b ?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter answer',
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(BrandTokens.neutralDismissLabel),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
