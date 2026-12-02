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
    if (age == null) return 'Pick your age so puzzles fit just right';
    final tier = AgeTier.fromAge(age);
    return switch (tier) {
      AgeTier.preschool ||
      AgeTier.earlyLearner ||
      AgeTier.child =>
        'Kid-safe mode: No ads, no timer & parent controls',
      AgeTier.teen => 'Teen mode: Daily puzzles, streaks & safe sharing',
      AgeTier.youngAdult ||
      AgeTier.adult =>
        'Full brain insights, daily challenges & optional timer',
      AgeTier.olderAdult =>
        'Comfort mode: Larger clear text & relaxed untimed pace',
    };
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

            final isChildMode = selectedTier?.parentAssisted ?? false;
            const quickAges = [
              (age: 8, label: 'Kid'),
              (age: 15, label: 'Teen'),
              (age: 25, label: 'Adult'),
              (age: 42, label: '40s'),
              (age: 65, label: '60+'),
            ];

            final ageCard = KnowSurfaceCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Select age',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isChildMode ? c.emeraldSoft : c.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          selectedTier?.title ?? 'Quick setup',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isChildMode ? c.emerald : c.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      children: [
                        _StepperButton(
                          icon: Icons.remove_rounded,
                          tooltip: 'Decrease age',
                          onTap: () => _stepAge(-1),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedAge == null ? '--' : '$_selectedAge',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  fontSize: 42,
                                  height: 1.05,
                                  color: _selectedAge == null
                                      ? c.textSecondary
                                      : c.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _selectedAge == null
                                    ? 'Tap + / - or pick below'
                                    : 'years old',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12.5,
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _StepperButton(
                          icon: Icons.add_rounded,
                          tooltip: 'Increase age',
                          onTap: () => _stepAge(1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: quickAges.map((preset) {
                      final selected = _selectedAge == preset.age;
                      return KnowInteractiveSurface(
                        onTap: () => setState(() => _selectedAge = preset.age),
                        color: selected ? c.primarySoft : c.surface,
                        hoverColor: c.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? c.primary : c.border,
                          width: selected ? 1.8 : 1.0,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              preset.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: selected ? c.primary : c.textSecondary,
                              ),
                            ),
                            Text(
                              '${preset.age}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: selected ? c.primary : c.textPrimary,
                              ),
                            ),
                          ],
                        ),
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
                      color: isChildMode ? c.emeraldSoft : c.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isChildMode
                              ? Icons.verified_user_rounded
                              : Icons.tune_rounded,
                          size: 18,
                          color: isChildMode ? c.emerald : c.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _previewText(_selectedAge),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: _selectedAge == null ? null : _finishOnboarding,
                    child: const Text('Continue'),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: _selectedAge == null
                        ? null
                        : () => setState(() => _step = 1),
                    child: const Text('Customize goals & avatar'),
                  ),
                ],
              ),
            );

            final stepOneCard = KnowSurfaceCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('What do you enjoy?', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Pick one or more topics',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ('Logic & Puzzles', 'Logic'),
                      ('Mental Math', 'Numbers'),
                      ('Pattern Recognition', 'Patterns'),
                      ('Memory Boost', 'Memory'),
                      ('Word Fluency', 'Words'),
                      ('Spatial Shapes', 'Shapes'),
                    ].map((pair) {
                      final (tag, label) = pair;
                      final active = _selectedInterests.contains(tag);
                      return FilterChip(
                        label: Text(label),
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
                  const SizedBox(height: 18),
                  Text('Daily goal', style: theme.textTheme.titleMedium),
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
                  const SizedBox(height: 18),
                  Text('Preferred style', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ('Mixed Challenges', 'Mixed'),
                      ('Visual', 'Visual'),
                      ('Numbers', 'Numbers'),
                      ('Words', 'Words'),
                      ('Memory', 'Memory'),
                    ].map((pair) {
                      final (pref, label) = pair;
                      return ChoiceChip(
                        label: Text(label),
                        selected: _learningPref == pref,
                        onSelected: (_) => setState(() => _learningPref = pref),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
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
                          child: const Text('Next'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );

            final stepTwoCard = KnowSurfaceCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Pick your look', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Center(
                    child: KnowAvatar(
                      config: _avatar,
                      displayName:
                          _nameCtrl.text.isEmpty ? 'Player' : _nameCtrl.text,
                      size: 84,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Avatar')),
                      ButtonSegment(value: true, label: Text('Initials')),
                    ],
                    selected: {_avatar.usePhoto},
                    onSelectionChanged: (s) => setState(
                      () => _avatar = _avatar.copyWith(usePhoto: s.first),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Your name (optional)',
                      hintText: 'e.g. Maya',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Glasses'),
                        selected: _avatar.glasses,
                        onSelected: (v) => setState(
                          () => _avatar = _avatar.copyWith(glasses: v),
                        ),
                      ),
                      ActionChip(
                        label: const Text('Change hair'),
                        onPressed: () => setState(
                          () => _avatar = _avatar.copyWith(
                            hairStyle: (_avatar.hairStyle + 1) % 4,
                          ),
                        ),
                      ),
                      ActionChip(
                        label: const Text('Change colors'),
                        onPressed: () => setState(
                          () => _avatar = _avatar.copyWith(
                            bgIndex: (_avatar.bgIndex + 1) % 5,
                            outfitIndex: (_avatar.outfitIndex + 1) % 5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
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
