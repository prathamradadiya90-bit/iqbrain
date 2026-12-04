import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/constants/motion_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';

/// Short, interactive 5-step onboarding tutorial (<60s) with Skip & Replay support.
class InteractiveTutorialScreen extends ConsumerStatefulWidget {
  final bool isReplay;

  const InteractiveTutorialScreen({
    super.key,
    this.isReplay = false,
  });

  @override
  ConsumerState<InteractiveTutorialScreen> createState() =>
      _InteractiveTutorialScreenState();
}

class _InteractiveTutorialScreenState
    extends ConsumerState<InteractiveTutorialScreen> {
  int _step = 0; // 0..4
  int? _demoChoice;
  bool _demoChecked = false;

  static const _totalSteps = 5;

  Future<void> _finish() async {
    if (widget.isReplay) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    await ref.read(appControllerProvider.notifier).markTutorialSeen();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final progress = (_step + 1) / _totalSteps;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: KnowLogo(
                            size: 28,
                            variant: KnowLogoVariant.compact,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _finish,
                        child: Text(widget.isReplay ? 'Close' : 'Skip Tutorial'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: KnowAnimatedProgressBar(
                          value: progress,
                          height: 6,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${_step + 1}/$_totalSteps',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: AnimatedSwitcher(
                        duration: KnowMotionTokens.duration(
                          context,
                          KnowMotionTokens.card,
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(_step),
                          child: _buildStep(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);

    switch (_step) {
      case 0:
        return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              const KnowLogo(size: 72, variant: KnowLogoVariant.iconOnly),
              const SizedBox(height: 20),
              Text(
                'Welcome to KnowIQ?',
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Build sharper thinking habits with quick 1–3 minute daily puzzles across logic, memory, numbers, and spatial skills.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: c.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          );

      case 1:
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What you can do', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Three simple habits—zero clutter.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              _FeatureTile(
                icon: Icons.bolt_rounded,
                color: c.primary,
                title: 'Daily 1–3 Minute Workouts',
                subtitle:
                    'Play adaptive puzzles matched to your comfort level.',
              ),
              const SizedBox(height: 10),
              _FeatureTile(
                icon: Icons.extension_rounded,
                color: c.emerald,
                title: '10 Thinking Areas',
                subtitle:
                    'Practice Memory, Logic, Numbers, Shapes, and Speed anytime.',
              ),
              const SizedBox(height: 10),
              _FeatureTile(
                icon: Icons.insights_rounded,
                color: c.amber,
                title: 'Honest Progress & Streaks',
                subtitle:
                    'Track real accuracy trends with forgiving streak pauses.',
              ),
            ],
          );

      case 2:
        final solvedCorrectly = _demoChecked && _demoChoice == 8;
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Try one quick puzzle', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Practice demo — does not affect your real stats.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              KnowSurfaceCard(
                color: c.heroBackground,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NUMBER PATTERN',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '2  →  4  →  6  →  ?',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: c.heroForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [7, 8, 9, 10].map((val) {
                  final selected = _demoChoice == val;
                  return ChoiceChip(
                    label: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        '$val',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: selected ? c.primary : c.textPrimary,
                        ),
                      ),
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      _demoChoice = val;
                      _demoChecked = false;
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              if (_demoChoice != null && !_demoChecked)
                OutlinedButton(
                  onPressed: () => setState(() => _demoChecked = true),
                  child: const Text('Check'),
                ),
              if (_demoChecked)
                KnowSurfaceCard(
                  color: solvedCorrectly ? c.emeraldSoft : c.amberSoft,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      if (solvedCorrectly)
                        KnowAnimatedCheckmark(
                          size: 26,
                          color: c.emerald,
                          showRing: true,
                        )
                      else
                        Icon(Icons.lightbulb_outline_rounded, color: c.amber),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          solvedCorrectly
                              ? 'Nice! Each step adds +2, so 6 + 2 = 8.'
                              : 'Not this time. Look at how much each number grows (+2).',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );

      case 3:
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Finding your way around', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Four clear tabs keep everything one tap away.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              const _FeatureTile(
                icon: Icons.home_rounded,
                title: 'Home',
                subtitle: "Today's Workout, Daily Mystery & remaining tries.",
              ),
              const SizedBox(height: 8),
              const _FeatureTile(
                icon: Icons.show_chart_rounded,
                title: 'Growth',
                subtitle: 'Track skill levels, trends, and mistakes notebook.',
              ),
              const SizedBox(height: 8),
              const _FeatureTile(
                icon: Icons.group_rounded,
                title: 'Friends',
                subtitle: 'Shared streaks and cooperative weekly goals.',
              ),
              const SizedBox(height: 8),
              const _FeatureTile(
                icon: Icons.person_rounded,
                title: 'Me',
                subtitle: 'Display settings, goals, privacy & this guide.',
              ),
            ],
          );

      default:
        return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              KnowAnimatedCheckmark(
                size: 56,
                color: c.emerald,
                showRing: true,
                strokeWidth: 3.2,
              ),
              const SizedBox(height: 20),
              Text(
                "You're all set!",
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Start with a quick warm-up on Home or pick any thinking area you like. You can replay this guide anytime in Me.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: c.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          );
    }
  }

  Widget _buildFooter(BuildContext context) {
    if (_step == 0) {
      return KnowPrimaryButton(
        label: 'Get Started',
        icon: Icons.arrow_forward_rounded,
        onPressed: () => setState(() => _step = 1),
      );
    }
    if (_step == _totalSteps - 1) {
      return Row(
        children: [
          OutlinedButton(
            onPressed: () => setState(() => _step--),
            child: const Text('Back'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: KnowPrimaryButton(
              label: widget.isReplay ? 'Done' : 'Start Using App',
              icon: Icons.check_rounded,
              onPressed: _finish,
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        OutlinedButton(
          onPressed: () => setState(() => _step--),
          child: const Text('Back'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: KnowPrimaryButton(
            label: 'Next',
            icon: Icons.arrow_forward_rounded,
            onPressed: () => setState(() => _step++),
          ),
        ),
      ],
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final String title;
  final String subtitle;

  const _FeatureTile({
    required this.icon,
    this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final accent = color ?? c.primary;
    return KnowSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: BrandTokens.minTouchTarget - 8,
            height: BrandTokens.minTouchTarget - 8,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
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
      ),
    );
  }
}
