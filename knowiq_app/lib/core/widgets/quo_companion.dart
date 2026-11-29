import 'package:flutter/material.dart';
import '../constants/brand_tokens.dart';
import '../theme/app_theme.dart';

enum QuoMood { idle, curious, celebrate, encourage }

/// Editorial instrumentation callout with static monogram seal & semantic left bar.
/// Eliminates bouncing floating orb gradients while retaining quiet situational clarity.
class QuoCompanion extends StatelessWidget {
  final QuoMood mood;
  final String message;
  final double size;

  const QuoCompanion({
    super.key,
    required this.mood,
    required this.message,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final accent = switch (mood) {
      QuoMood.celebrate => c.amber,
      QuoMood.encourage => c.emerald,
      _ => c.primary,
    };
    final icon = switch (mood) {
      QuoMood.celebrate => Icons.workspace_premium_outlined,
      QuoMood.encourage => Icons.tune_rounded,
      QuoMood.curious => Icons.psychology_outlined,
      QuoMood.idle => Icons.architecture_rounded,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 3,
            height: size,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
            ),
            child: Icon(icon, size: 19, color: accent),
          ),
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
