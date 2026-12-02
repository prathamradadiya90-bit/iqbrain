import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/quo_companion.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Complete KnowIQ? Age-Adaptive Onboarding & Neutral Age Gate.
/// Preserves fast 1-tap age selection while supporting interests, daily goals,
/// learning preferences, account/guest options, and avatar/photo setup.
class AgeGateScreen extends ConsumerStatefulWidget {
  const AgeGateScreen({super.key});

  @override
  ConsumerState<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends ConsumerState<AgeGateScreen> {
  int? _selectedAge;
  int _step = 0; // 0: Welcome + Age Gate, 1: Interests & Goal, 2: Identity & Account
  final _nameCtrl = TextEditingController();
  final Set<String> _selectedInterests = {
    'Logic & Puzzles',
    'Pattern Recognition',
    'Memory Boost',
  };
  int _dailyGoal = 1;
  String _learningPref = 'Mixed Challenges';
  KnowAvatarConfig _avatar = const KnowAvatarConfig();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _stepAge(int delta) {
    setState(() {
      if (_selectedAge == null) {
        _selectedAge = delta > 0 ? 18 : 12;
      } else {
        _selectedAge = (_selectedAge! + delta).clamp(3, 95);
      }
    });
  }

  Future<void> _finishOnboarding() async {
    final age = _selectedAge;
    if (age == null) return;
    final ctrl = ref.read(appControllerProvider.notifier);
    ctrl.updateOnboardingPreferences(
      interests: _selectedInterests.toList(),
      learningPreference: _learningPref,
      dailyGoal: _dailyGoal,
    );
    ctrl.updateAvatarConfig(_avatar);
    if (_nameCtrl.text.trim().isNotEmpty) {
      ctrl.updateBasicProfile(name: _nameCtrl.text.trim());
    }
    await ctrl.setAge(age);
  }

  String _previewText(int? age) {
    if (age == null) return 'Tap an age group or use - and +';
    final tier = AgeTier.fromAge(age);
    return '${tier.title} (${tier.range}): ${tier.guidance}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final selectedTier =
        _selectedAge == null ? null : AgeTier.fromAge(_selectedAge);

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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    KnowLogo(
                      size: isWide ? 40 : 30,
                      variant: isWide
                          ? KnowLogoVariant.full
                          : KnowLogoVariant.compact,
                    ),
                    if (!isWide) const QuoMascot(mood: QuoMood.welcome, size: 42),
                  ],
                ),
                SizedBox(height: isWide ? 24 : 10),
                if (isWide) ...[
                  Row(
                    children: [
                      const QuoMascot(mood: QuoMood.welcome, size: 64),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              BrandTokens.welcomeHeadline,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: c.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              BrandTokens.tagline,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                ],
                Text(
                  _step == 0
                      ? 'How old are you?'
                      : _step == 1
                          ? 'Personalize your practice'
                          : 'Choose your KnowIQ? identity',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: isWide ? 32 : 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _step == 0
                      ? 'KnowIQ? adapts text size, challenge pacing, and privacy safety for every age group.'
                      : _step == 1
                          ? 'Pick topics you enjoy and a gentle 1–3 minute daily goal.'
                          : 'Represent yourself with a custom avatar or your own photo.',
                  style: (isWide ? theme.textTheme.bodyLarge : theme.textTheme.bodyMedium)
                      ?.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (_step + 1) / 3,
                    minHeight: 6,
                    backgroundColor: c.surfaceSubtle,
                    color: c.primary,
                  ),
                ),
              ],
            );

            final ageCard = KnowSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text('Your age',
                            style: theme.textTheme.titleMedium),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: c.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            selectedTier?.title ?? 'Select',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _StepperButton(
                        icon: Icons.remove_rounded,
                        tooltip: 'Decrease age',
                        onTap: () => _stepAge(-1),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            _selectedAge == null ? '--' : '$_selectedAge',
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontSize: 40,
                              color: _selectedAge == null
                                  ? c.textSecondary
                                  : c.primary,
                            ),
                          ),
                        ),
                      ),
                      _StepperButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Increase age',
                        onTap: () => _stepAge(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [4, 6, 8, 15, 25, 42, 65].map((age) {
                      final selected = _selectedAge == age;
                      return ChoiceChip(
                        label: Text('$age'),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedAge = age),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      _previewText(_selectedAge),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selectedTier != null && selectedTier.parentAssisted) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.emeraldSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.emerald.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        'Parent-assisted safety mode: No ads, no public profiles, and untimed puzzles.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.emerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _selectedAge == null ? null : _finishOnboarding,
                    child: const Text('Continue'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _selectedAge == null
                        ? null
                        : () => setState(() => _step = 1),
                    child: const Text('Customize goals & avatar first'),
                  ),
                ],
              ),
            );

            final stepOneCard = KnowSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Interests', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Logic & Puzzles',
                      'Mental Math',
                      'Pattern Recognition',
                      'Memory Boost',
                      'Word Fluency',
                      'Spatial Shapes',
                    ].map((tag) {
                      final active = _selectedInterests.contains(tag);
                      return FilterChip(
                        label: Text(tag),
                        selected: active,
                        onSelected: (v) => setState(() {
                          if (v) {
                            _selectedInterests.add(tag);
                          } else if (_selectedInterests.length > 1) {
                            _selectedInterests.remove(tag);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text('Daily Practice Goal', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 1, label: Text('1–2 min')),
                      ButtonSegment(value: 2, label: Text('3 min')),
                      ButtonSegment(value: 3, label: Text('5 min')),
                    ],
                    selected: {_dailyGoal},
                    onSelectionChanged: (s) =>
                        setState(() => _dailyGoal = s.first),
                  ),
                  const SizedBox(height: 16),
                  Text('Learning Style', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Mixed Challenges',
                      'Visual',
                      'Numbers',
                      'Words',
                      'Memory',
                    ].map((pref) {
                      return ChoiceChip(
                        label: Text(pref),
                        selected: _learningPref == pref,
                        onSelected: (_) =>
                            setState(() => _learningPref = pref),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step = 0),
                          child: const Text('Back'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => _step = 2),
                          child: const Text('Next: Identity'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );

            final stepTwoCard = KnowSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: KnowAvatar(
                      config: _avatar,
                      displayName:
                          _nameCtrl.text.isEmpty ? 'Player' : _nameCtrl.text,
                      size: 80,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Cartoon Avatar')),
                      ButtonSegment(value: true, label: Text('Photo Badge')),
                    ],
                    selected: {_avatar.usePhoto},
                    onSelectionChanged: (s) => setState(
                      () => _avatar = _avatar.copyWith(usePhoto: s.first),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'First name or nickname (optional)',
                      hintText: 'e.g., Maya',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Glasses'),
                        selected: _avatar.glasses,
                        onSelected: (v) => setState(
                          () => _avatar = _avatar.copyWith(glasses: v),
                        ),
                      ),
                      ActionChip(
                        label: const Text('Cycle Hair'),
                        onPressed: () => setState(
                          () => _avatar = _avatar.copyWith(
                            hairStyle: (_avatar.hairStyle + 1) % 4,
                          ),
                        ),
                      ),
                      ActionChip(
                        label: const Text('Cycle Color'),
                        onPressed: () => setState(
                          () => _avatar = _avatar.copyWith(
                            bgIndex: (_avatar.bgIndex + 1) % 5,
                            outfitIndex: (_avatar.outfitIndex + 1) % 5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step = 1),
                          child: const Text('Back'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _finishOnboarding,
                          child: const Text('Start KnowIQ?'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );

            final activePanel = switch (_step) {
              1 => stepOneCard,
              2 => stepTwoCard,
              _ => ageCard,
            };

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(pad),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: brandIntro),
                            const SizedBox(width: 40),
                            SizedBox(width: 440, child: activePanel),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            brandIntro,
                            const SizedBox(height: 18),
                            activePanel,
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

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return Tooltip(
      message: tooltip,
      child: KnowInteractiveSurface(
        onTap: onTap,
        color: c.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        padding: const EdgeInsets.all(14),
        child: Icon(icon, size: 24, color: c.textPrimary),
      ),
    );
  }
}

/// Honest Starting Snapshot (Baseline) introduction & completion screen.
class BaselineIntroAndResultScreen extends ConsumerWidget {
  const BaselineIntroAndResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final theme = Theme.of(context);
    final repo = ref.read(itemRepositoryProvider);
    final state = ref.watch(appControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: KnowLogo(size: 32, variant: KnowLogoVariant.compact),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: QuoMascot(mood: QuoMood.explaining, size: 76),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Quick Skill Check',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    BrandTokens.baselineTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try a short 24-item Starting Snapshot across all thinking skills so KnowIQ? can match challenge difficulty to you.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  KnowSurfaceCard(
                    color: c.primarySoft,
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      BrandTokens.clinicalDisclaimer,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Included practice fields (${CognitiveField.values.length})',
                    style: theme.textTheme.labelSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CognitiveField.values
                        .map((f) => Chip(label: Text(f.shortName)))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final items = repo.buildBaselineCheck(
                        sessionSeed: DateTime.now().millisecondsSinceEpoch,
                      );
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => QuestionCanvasScreen(
                            items: items,
                            isBaseline: true,
                            countsAsTry: false,
                            sessionTitle: 'Starting Snapshot',
                            untimed: state.ageTier.untimedDefault ||
                                state.comfortMode ||
                                state.ageBand.isChildOrUnknown,
                          ),
                        ),
                      );
                    },
                    child: const Text('Start Snapshot'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () {
                      ref
                          .read(appControllerProvider.notifier)
                          .markBaselineSkipped();
                    },
                    child: const Text('Skip and play now'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Honest Starting Snapshot Results screen shown after completing the baseline check.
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
    final sorted = CognitiveField.values.toList()
      ..sort((a, b) => (state.fieldEstimates[b]?.thetaHat ?? 0)
          .compareTo(state.fieldEstimates[a]?.thetaHat ?? 0));
    final strongest = sorted.first;
    final explore = sorted.last;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Center(
                  child: QuoMascot(mood: QuoMood.celebrate, size: 84),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your Starting Snapshot',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'We calibrated your initial difficulty tiers across all thinking fields.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                KnowSurfaceCard(
                  color: c.primarySoft,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Practice Strength',
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: c.primary)),
                      const SizedBox(height: 4),
                      Text(strongest.title, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Text('Great Field to Explore Next',
                          style: theme.textTheme.labelSmall),
                      const SizedBox(height: 4),
                      Text(explore.title, style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                KnowSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    BrandTokens.clinicalDisclaimer,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: onStartFirstTask,
                  child: const Text('Go to Home Dashboard'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
