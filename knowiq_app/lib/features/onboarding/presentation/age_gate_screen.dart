import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';
import '../../profile/presentation/learner_portrait.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Clean, simple age picker starting blank ('--') so any age group can get started easily.
class AgeGateScreen extends ConsumerStatefulWidget {
  const AgeGateScreen({super.key});

  @override
  ConsumerState<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends ConsumerState<AgeGateScreen> {
  int? _selectedAge;

  void _stepAge(int delta) {
    setState(() {
      if (_selectedAge == null) {
        _selectedAge = delta > 0 ? 18 : 12;
      } else {
        _selectedAge = (_selectedAge! + delta).clamp(3, 95);
      }
    });
  }

  Future<void> _continue() async {
    final age = _selectedAge;
    if (age == null) return;
    await ref.read(appControllerProvider.notifier).setAge(age);
  }

  String _previewText(int? age) {
    if (age == null) return 'Tap an age or use - and +';
    final band = AgeBand.fromAge(age);
    return switch (band) {
      AgeBand.childUnder13 => 'Kid mode: No ads and calm pace',
      AgeBand.teen13To17 => 'Teen mode: Safe privacy, no ad tracking',
      AgeBand.adult50Plus => '50+ mode: Bigger text and no timer',
      AgeBand.adult18Plus => 'Adult mode: All puzzles unlocked',
      AgeBand.unknown => 'Tap an age',
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final dark = ref.watch(appControllerProvider).darkMode;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final pad = KnowLayout.pagePadding(w);
            final isWide = w >= 860;

            final brandIntro = Container(
              padding: EdgeInsets.all(isWide ? 26 : 14),
              decoration: BoxDecoration(
                color: c.heroBackground,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.psychology_alt_rounded,
                        color: c.heroForeground,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'KnowIQ?',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: c.heroForeground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: dark ? 'Use light mode' : 'Use dark mode',
                        color: c.heroForeground,
                        icon: Icon(
                          dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                        onPressed: () => ref
                            .read(appControllerProvider.notifier)
                            .toggleDarkMode(!dark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/puzzle_garden.png',
                      height: isWide ? 220 : (w < 360 ? 80 : 132),
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                  if (isWide) ...[
                    const SizedBox(height: 22),
                    Text(
                      'A daily workout for your mind.',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: c.heroForeground,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore 12 skills through puzzles that adapt as you play.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: c.heroForeground,
                      ),
                    ),
                  ],
                ],
              ),
            );
            final pickerCard = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Step 1 of 2',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.primary),
                ),
                const SizedBox(height: 6),
                Text('How old are you?', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Choose your age to set the puzzle pace and privacy options.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                KnowSurfaceCard(
                  padding: EdgeInsets.symmetric(
                    vertical: isWide ? 28 : 22,
                    horizontal: w < 360 ? 14 : 20,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _AgeStepButton(
                            tooltip: 'Decrease age by 1',
                            icon: Icons.remove_rounded,
                            onTap: () => _stepAge(-1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Semantics(
                              label: _selectedAge == null
                                  ? 'Age not selected'
                                  : 'Selected age $_selectedAge',
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                child: Text(
                                  _selectedAge == null ? '--' : '$_selectedAge',
                                  key: ValueKey(_selectedAge),
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        fontSize: 44,
                                        color: _selectedAge == null
                                            ? c.textSecondary
                                            : c.primary,
                                        letterSpacing: 1.5,
                                      ),
                                ),
                              ),
                            ),
                          ),
                          _AgeStepButton(
                            tooltip: 'Increase age by 1',
                            icon: Icons.add_rounded,
                            onTap: () => _stepAge(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final preset in [8, 15, 25, 42, 62])
                            ChoiceChip(
                              label: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Text('$preset'),
                              ),
                              selected: _selectedAge == preset,
                              onSelected: (_) =>
                                  setState(() => _selectedAge = preset),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Container(
                          key: ValueKey(_previewText(_selectedAge)),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: c.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _previewText(_selectedAge),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Saved only on this device. Kids under 13 never see ads.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                if (isWide) ...[
                  const SizedBox(height: 20),
                  KnowPrimaryButton(
                    label: 'Continue',
                    onPressed: _selectedAge == null ? null : _continue,
                  ),
                ],
              ],
            );

            if (isWide) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 940),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(pad),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 5, child: brandIntro),
                        const SizedBox(width: 40),
                        Expanded(flex: 6, child: pickerCard),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: BrandTokens.maxMobileColumnWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              brandIntro,
                              const SizedBox(height: 22),
                              pickerCard,
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      KnowPrimaryButton(
                        label: 'Continue',
                        onPressed: _selectedAge == null ? null : _continue,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Simple, friendly onboarding screen for the optional starting skill check.
class BaselineIntroAndResultScreen extends ConsumerWidget {
  const BaselineIntroAndResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);

    if (!state.hasCompletedBaseline) {
      return Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pad = KnowLayout.pagePadding(constraints.maxWidth);
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: EdgeInsets.all(pad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.emeraldSoft,
                                    borderRadius: BorderRadius.circular(
                                      BrandTokens.radiusSm,
                                    ),
                                  ),
                                  child: Text(
                                    'Step 2 of 2 • Free Check',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: c.emerald,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Quick Skill Check',
                                  style: theme.textTheme.headlineMedium,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Try 24 simple puzzles with no timer so we can pick the right level for you.',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                KnowSurfaceCard(
                                  padding: EdgeInsets.zero,
                                  child: Column(
                                    children: [
                                      _SimpleFeatureRow(
                                        step: '1',
                                        accent: c.primary,
                                        softAccent: c.primarySoft,
                                        title: 'No timer or pressure',
                                        subtitle:
                                            'Take your time on every question.',
                                      ),
                                      const Divider(height: 1),
                                      _SimpleFeatureRow(
                                        step: '2',
                                        accent: c.emerald,
                                        softAccent: c.emeraldSoft,
                                        title: 'Find your best skills',
                                        subtitle: 'Covers logic, memory, math, and words.',
                                      ),
                                      const Divider(height: 1),
                                      _SimpleFeatureRow(
                                        step: '3',
                                        accent: c.amber,
                                        softAccent: c.amberSoft,
                                        title: 'Saved only on this phone',
                                        subtitle:
                                            'Or skip now and play right away.',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        KnowPrimaryButton(
                          label: 'Start Quick Check',
                          icon: Icons.play_arrow_rounded,
                          onPressed: () {
                            final items = ref
                                .read(itemRepositoryProvider)
                                .buildBaselineCheck(sessionSeed: 20261129);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => QuestionCanvasScreen(
                                  items: items,
                                  isBaseline: true,
                                  sessionTitle: 'Quick Skill Check',
                                  untimed: true,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: TextButton(
                            onPressed: () {
                              ref
                                  .read(appControllerProvider.notifier)
                                  .recordSessionCompletion(
                                    isBaseline: true,
                                    resultsByField: const {},
                                    missedItems: const [],
                                  );
                            },
                            child: const Text(
                              'Skip and play now',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return StartingPointResultScreen(
      onStartFirstTask: () => Navigator.of(context).pop(),
    );
  }
}

/// Plain-language result summary after completing the quick check.
class StartingPointResultScreen extends ConsumerWidget {
  final VoidCallback onStartFirstTask;
  const StartingPointResultScreen({super.key, required this.onStartFirstTask});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final overall = state.overallEstimate;

    final sorted = CognitiveField.values.toList()
      ..sort(
        (a, b) => (state.fieldEstimates[b]?.thetaHat ?? 0).compareTo(
          state.fieldEstimates[a]?.thetaHat ?? 0,
        ),
      );
    final top = sorted.take(2).toList();
    final opportunity = sorted.last;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pad = KnowLayout.pagePadding(constraints.maxWidth);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              LearnerPortrait(state, size: 64),
                              const SizedBox(height: 12),
                              Text(
                                'You are all set!',
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 18),
                              KnowSurfaceCard(
                                child: Column(
                                  children: [
                                    Text(
                                      'Your starting level',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${overall.rangeLow}–${overall.rangeHigh}',
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontSize: 40,
                                            color: c.primary,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      BrandTokens.clinicalDisclaimer,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              KnowSurfaceCard(
                                child: Column(
                                  children: [
                                    for (final f in [...top, opportunity]) ...[
                                      _SkillQuickRow(
                                        field: f,
                                        progress:
                                            state
                                                .fieldEstimates[f]
                                                ?.normalizedProgress ??
                                            0.5,
                                        tag: f == opportunity
                                            ? 'Practice next'
                                            : 'Strong skill',
                                      ),
                                      if (f != opportunity)
                                        const SizedBox(height: 14),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      KnowPrimaryButton(
                        label: 'Go to Home',
                        onPressed: onStartFirstTask,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SkillQuickRow extends StatelessWidget {
  final CognitiveField field;
  final double progress;
  final String tag;

  const _SkillQuickRow({
    required this.field,
    required this.progress,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                field.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(tag, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: c.primarySoft,
            valueColor: AlwaysStoppedAnimation(c.primary),
          ),
        ),
      ],
    );
  }
}

class _AgeStepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _AgeStepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return KnowInteractiveSurface(
      onTap: onTap,
      tooltip: tooltip,
      color: c.surfaceSubtle,
      hoverColor: c.primarySoft,
      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
      border: Border.all(color: c.borderStrong),
      child: SizedBox(
        width: 52,
        height: 52,
        child: Center(child: Icon(icon, size: 24, color: c.primary)),
      ),
    );
  }
}

class _SimpleFeatureRow extends StatelessWidget {
  final String step;
  final Color accent;
  final Color softAccent;
  final String title;
  final String subtitle;

  const _SimpleFeatureRow({
    required this.step,
    required this.accent,
    required this.softAccent,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: softAccent,
              borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
            ),
            child: Text(
              step,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 14),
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
