import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Polished, skippable Treasure Chest reveal modal.
/// Rewards are already atomically credited before this dialog opens.
class MysteryChestDialog extends StatefulWidget {
  final int bonusXp;
  final int bonusHearts;
  final int bonusFreezes;
  final int bonusHints;
  final String resetLabel;
  final Color accentColor;

  const MysteryChestDialog({
    super.key,
    required this.bonusXp,
    required this.bonusHearts,
    required this.bonusFreezes,
    required this.bonusHints,
    required this.resetLabel,
    required this.accentColor,
  });

  @override
  State<MysteryChestDialog> createState() => _MysteryChestDialogState();
}

class _MysteryChestDialogState extends State<MysteryChestDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _lidOpen;
  late final Animation<double> _rewardPop;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _lidOpen = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    _rewardPop = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _ctrl.value = 1.0;
      } else {
        _ctrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 140,
            height: 112,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(
                painter: _ChestPainter(
                  lidProgress: _lidOpen.value,
                  particleProgress: _rewardPop.value,
                  accent: widget.accentColor,
                  amber: c.amber,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Mystery Chest Opened!',
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _rewardPop,
            builder: (_, child) => Opacity(
              opacity: _rewardPop.value.clamp(0.2, 1.0),
              child: Transform.translate(
                offset: Offset(0, (1 - _rewardPop.value) * 14),
                child: child,
              ),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _rewardChip(c.primary, c.primarySoft, Icons.bolt_rounded,
                    '+${widget.bonusXp} XP'),
                if (widget.bonusHints > 0)
                  _rewardChip(c.amber, c.amberSoft, Icons.lightbulb_rounded,
                      '+${widget.bonusHints} Hints'),
                if (widget.bonusHearts > 0)
                  _rewardChip(c.danger, c.errorSoft, Icons.favorite_rounded,
                      '+${widget.bonusHearts} Heart'),
                if (widget.bonusFreezes > 0)
                  _rewardChip(c.emerald, c.emeraldSoft, Icons.ac_unit_rounded,
                      '+${widget.bonusFreezes} Freeze'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Credited immediately · ${widget.resetLabel}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: c.textSecondary),
          ),
        ],
      ),
      actions: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => _ctrl.isAnimating
              ? TextButton(
                  onPressed: () => _ctrl.value = 1.0,
                  child: const Text('Skip'),
                )
              : const SizedBox.shrink(),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Awesome'),
        ),
      ],
    );
  }

  Widget _rewardChip(Color fg, Color bg, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChestPainter extends CustomPainter {
  final double lidProgress;
  final double particleProgress;
  final Color accent;
  final Color amber;

  const _ChestPainter({
    required this.lidProgress,
    required this.particleProgress,
    required this.accent,
    required this.amber,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.65;

    // Aura glow
    if (particleProgress > 0) {
      final glow = Paint()
        ..color = amber.withValues(alpha: 0.22 * particleProgress)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawCircle(Offset(cx, cy - 10), 42 * particleProgress, glow);
    }

    // Chest base
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 8), width: 76, height: 42),
      const Radius.circular(10),
    );
    canvas.drawRRect(baseRect, Paint()..color = const Color(0xFFB45309));
    canvas.drawRRect(
      baseRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = amber,
    );

    // Chest lid hinged upward
    canvas.save();
    canvas.translate(cx - 38, cy - 13);
    canvas.rotate(-lidProgress * 0.55);
    final lidRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, -18, 76, 22),
      const Radius.circular(9),
    );
    canvas.drawRRect(lidRect, Paint()..color = const Color(0xFFD97706));
    canvas.drawRRect(
      lidRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = amber,
    );
    canvas.restore();

    // Chapter particles bursting upward
    if (particleProgress > 0.05) {
      for (var i = 0; i < 6; i++) {
        final angle = -math.pi * (0.2 + i * 0.12);
        final dist = 16 + particleProgress * 34;
        final px = cx + math.cos(angle) * dist;
        final py = cy - 16 + math.sin(angle) * dist;
        canvas.drawCircle(
          Offset(px, py),
          4.2 * (1.15 - particleProgress * 0.4),
          Paint()
            ..color = (i.isEven ? amber : accent)
                .withValues(alpha: (1 - particleProgress * 0.3).clamp(0.0, 1.0)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChestPainter oldDelegate) =>
      oldDelegate.lidProgress != lidProgress ||
      oldDelegate.particleProgress != particleProgress;
}
