import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/quo_companion.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Neutral Age Screen (Mockup 1): starts strictly with empty '--' state
/// and adapts cleanly from 320px mobile to 1920px split desktop.
class AgeGateScreen extends ConsumerStatefulWidget {
  const AgeGateScreen({super.key});

  @override
  ConsumerState<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends ConsumerState<AgeGateScreen> {
  int? _selectedAge; // Strictly null on load -> displays '--'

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
    if (age == null) return 'Select an age to configure safety & puzzle tiers';
    final band = AgeBand.fromAge(age);
    return switch (band) {
      AgeBand.childUnder13 => 'Child-Safe Sandbox • Zero ads • Parent-friendly',
      AgeBand.teen13To17 => 'Teen Privacy Mode • Invite challenges • Non-targeted',
      AgeBand.adult50Plus => 'Comfort Mode Enabled • Large text • Untimed option',
      AgeBand.adult18Plus => 'Full 12-Skill Studio • Optional rewarded tries',
      AgeBand.unknown => 'Select an age',
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final pad = KnowLayout.pagePadding(w);
            final isWide = w >= 860;

            final brandIntro = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        BrandTokens.primaryLogoAsset,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.psychology_rounded,
                          size: 38,
                          color: c.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('KnowIQ?', style: theme.textTheme.titleLarge),
                  ],
                ),
                SizedBox(height: isWide ? 24 : 14),
                Text(
                  'Who is playing today?',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: isWide ? 32 : null,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pick an age. This configures age-appropriate puzzles, privacy safeguards, and ad restrictions.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                if (isWide) ...[
                  const SizedBox(height: 22),
                  const QuoCompanion(
                    mood: QuoMood.curious,
                    message:
                        'Under-13 profiles are strictly ad-free with no public sharing. All settings stay adjustable.',
                  ),
                ],
              ],
            );

            final pickerCard = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KnowSurfaceCard(
                  padding: EdgeInsets.symmetric(
                    vertical: isWide ? 24 : 18,
                    horizontal: w < 360 ? 12 : 18,
                  ),
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _AgeStepButton(
                            label: '-5',
                            onTap: () => _stepAge(-5),
                          ),
                          _AgeStepButton(
                            tooltip: 'Decrease age by 1',
                            icon: Icons.remove_rounded,
                            onTap: () => _stepAge(-1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Semantics(
                              label: _selectedAge == null
                                  ? 'Age not selected'
                                  : 'Selected age $_selectedAge',
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                child: Text(
                                  _selectedAge == null ? '--' : '$_selectedAge',
                                  key: ValueKey(_selectedAge),
                                  style:
                                      theme.textTheme.headlineMedium?.copyWith(
                                    fontSize: 38,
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
                          _AgeStepButton(
                            label: '+5',
                            onTap: () => _stepAge(5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final preset in [8, 15, 25, 42, 62])
                            ChoiceChip(
                              label: Text('$preset'),
                              selected: _selectedAge == preset,
                              onSelected: (_) =>
                                  setState(() => _selectedAge = preset),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Container(
                          key: ValueKey(_previewText(_selectedAge)),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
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
                if (isWide) ...[
                  const SizedBox(height: 16),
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
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: Padding(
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
                    maxWidth: BrandTokens.maxMobileColumnWidth),
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              brandIntro,
                              const SizedBox(height: 16),
                              pickerCard,
                              const SizedBox(height: 14),
                              const QuoCompanion(
                                mood: QuoMood.idle,
                                message:
                                    'Age profiles stay on your device. Under-13 is strictly ad-free; 50+ enables Comfort typography.',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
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

/// Free Starting Snapshot onboarding & result screen (Mockup 3).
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
                  constraints: const BoxConstraints(maxWidth: 560),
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
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.emeraldSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'FREE BASELINE CHECK',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                      color: c.emerald,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Your Starting Snapshot',
                                  style: theme.textTheme.headlineMedium,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Solve a short untimed check across all 12 cognitive skills to calibrate your starting baseline. Results are 100% free — no sign-up or ads.',
                                  style: theme.textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 18),
                                KnowSurfaceCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.verified_user_outlined,
                                              color: c.emerald),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Honest Practice Measurement',
                                              style:
                                                  theme.textTheme.titleMedium,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${BrandTokens.clinicalDisclaimer} Scores display a 95% confidence range rather than a single fixed label.',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                KnowSurfaceCard(
                                  padding: EdgeInsets.zero,
                                  child: Column(
                                    children: [
                                      _ProtocolRow(
                                        index: '01',
                                        title: '12 Cognitive Domains',
                                        subtitle:
                                            '2 quick items per domain (reasoning, memory, spatial, verbal, speed)',
                                      ),
                                      const Divider(height: 1),
                                      _ProtocolRow(
                                        index: '02',
                                        title: 'Untimed Calibration',
                                        subtitle:
                                            'Zero timer pressure or failure penalties during your starting check',
                                      ),
                                      const Divider(height: 1),
                                      _ProtocolRow(
                                        index: '03',
                                        title: 'On-Device Estimation',
                                        subtitle:
                                            '2PL IRT confidence intervals stored privately on your device',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        KnowPrimaryButton(
                          label: 'Start Baseline Check (24 items)',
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
                                  sessionTitle: 'Starting Snapshot',
                                  untimed: true,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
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
                                'Skip for now and jump to daily task'),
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

/// Free Starting Point result screen (Mockup 3) — zero paywall or ad gate.
class StartingPointResultScreen extends ConsumerWidget {
  final VoidCallback onStartFirstTask;
  const StartingPointResultScreen({
    super.key,
    required this.onStartFirstTask,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final overall = state.overallEstimate;

    final sorted = CognitiveField.values.toList()
      ..sort((a, b) => (state.fieldEstimates[b]?.thetaHat ?? 0)
          .compareTo(state.fieldEstimates[a]?.thetaHat ?? 0));
    final top = sorted.take(2).toList();
    final opportunity = sorted.last;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pad = KnowLayout.pagePadding(constraints.maxWidth);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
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
                              Text('Your starting point',
                                  style: theme.textTheme.headlineMedium),
                              const SizedBox(height: 16),
                              KnowSurfaceCard(
                                child: Column(
                                  children: [
                                    Text(
                                      'Estimated practice range (beta)',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${overall.rangeLow}–${overall.rangeHigh}',
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                        fontSize: 38,
                                        color: c.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'A short check cannot give one exact number. ${BrandTokens.clinicalDisclaimer}',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              KnowSurfaceCard(
                                child: Column(
                                  children: [
                                    for (final f in [
                                      ...top,
                                      opportunity
                                    ]) ...[
                                      _SkillQuickRow(
                                        field: f,
                                        progress: state.fieldEstimates[f]
                                                ?.normalizedProgress ??
                                            0.5,
                                        tag: f == opportunity
                                            ? 'Room to grow'
                                            : 'Strength',
                                      ),
                                      if (f != opportunity)
                                        const SizedBox(height: 12),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                '${opportunity.title} is your biggest opportunity. Start there with a calm 2-minute task.',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      KnowPrimaryButton(
                        label: 'Start my first task',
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
              child: Text(field.title,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            Text(tag, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 6),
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
  final String? label;
  final IconData? icon;
  final String? tooltip;
  final VoidCallback onTap;

  const _AgeStepButton({
    this.label,
    this.icon,
    this.tooltip,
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
      borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
      border: Border.all(color: c.borderStrong),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: label != null
              ? Text(
                  label!,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: c.textPrimary,
                  ),
                )
              : Icon(icon, size: 20, color: c.primary),
        ),
      ),
    );
  }
}

class _ProtocolRow extends StatelessWidget {
  final String index;
  final String title;
  final String subtitle;

  const _ProtocolRow({
    required this.index,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            index,
            style: theme.textTheme.labelSmall?.copyWith(color: c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
