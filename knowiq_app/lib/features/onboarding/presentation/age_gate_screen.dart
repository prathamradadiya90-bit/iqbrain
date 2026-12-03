import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/world_countries.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Complete KnowIQ? Onboarding Flow:
/// 0: Logo Welcome (KnowIQ? 3D emblem, GET STARTED / I ALREADY HAVE AN ACCOUNT)
/// 1: Basic Identity — Name & Gender
/// 2: Age, Unified 17-Language Dropdown & World's All 195 Countries Dropdown
/// 3: Multi-Domain IQ Level Calibration Launch (all 9 IQ domains, never math-only)
class AgeGateScreen extends ConsumerStatefulWidget {
  const AgeGateScreen({super.key});

  @override
  ConsumerState<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends ConsumerState<AgeGateScreen> {
  int _step = 0;
  String _gender = 'Female';
  String _interfaceLang = 'en';
  String _questionLang = 'en';
  String _countryCode = 'IN';
  int? _selectedAge;
  bool _startWithCalibration = true;
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _stepAge(int delta) {
    setState(() {
      if (_selectedAge == null) {
        _selectedAge = delta > 0 ? 18 : 11;
      } else {
        _selectedAge = (_selectedAge! + delta).clamp(3, 95);
      }
    });
  }

  Future<void> _finishOnboarding({bool skipCalibration = false}) async {
    final age = _selectedAge ?? 18;
    final ctrl = ref.read(appControllerProvider.notifier);
    final countryName = WorldCountries.all
        .firstWhere(
          (c) => c.code == _countryCode,
          orElse: () => WorldCountries.all.first,
        )
        .name;

    ctrl.setLanguages(
      interfaceLang: _interfaceLang,
      questionLang: _questionLang,
    );
    ctrl.updateBasicProfile(
      name: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : 'Explorer',
      gender: _gender,
      country: countryName,
      language: _interfaceLang,
    );
    ctrl.setMotivation('iq_calibration');
    ctrl.setDailyMinutes(2);
    await ctrl.setAge(age);

    if (!skipCalibration && _startWithCalibration && mounted) {
      final repo = ref.read(itemRepositoryProvider);
      final items = repo.buildPlacementQuiz(
        sessionSeed: DateTime.now().millisecondsSinceEpoch,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        KnowPageRoute(
          builder: (_) => QuestionCanvasScreen(
            items: items,
            isBaseline: true,
            countsAsTry: false,
            sessionTitle: 'Multi-Domain IQ Calibration (9 Domains)',
            untimed: true,
          ),
        ),
      );
    }
  }

  String _previewText(int? age) {
    if (age == null) {
      return AppStrings.t(
        _interfaceLang,
        'Pick an age. This tunes cognitive difficulty and safety controls.',
        'आयु चुनें। इससे सही कठिनाई और सुरक्षा सेटिंग्स तय होती हैं।',
      );
    }
    return AgeTier.fromAge(age).localizedPreview(_interfaceLang);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final lang = _interfaceLang;

    // Step 0: Logo Welcome Showcase
    if (_step == 0) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.primarySoft, c.canvas, c.secondary.withValues(alpha: 0.16)],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      Column(
                        children: [
                          KnowFloatingPulse(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(32),
                                color: c.surface,
                                boxShadow: [
                                  BoxShadow(
                                    color: c.primary.withValues(alpha: 0.22),
                                    blurRadius: 28,
                                    offset: const Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const KnowLogo(
                                      size: 92, variant: KnowLogoVariant.iconOnly),
                                  const SizedBox(width: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.asset(
                                      'assets/images/hero_3d_iq.png',
                                      width: 92,
                                      height: 92,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Icon(
                                        Icons.psychology_rounded,
                                        size: 64,
                                        color: c.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            BrandTokens.brandName,
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: c.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(
                              lang,
                              BrandTokens.welcomeHeadline,
                              'दिन में 2 मिनट में अपनी सोच, तर्क और IQ को निखारें',
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: c.surface.withValues(alpha: 0.9),
                              borderRadius:
                                  BorderRadius.circular(BrandTokens.radiusMd),
                              border: Border.all(
                                color: c.primary.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Text(
                              AppStrings.appOverview(lang),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: c.textPrimary,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KnowPrimaryButton(
                            label: AppStrings.getStarted(lang),
                            onPressed: () => setState(() => _step = 1),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _selectedAge = 24;
                              });
                              _finishOnboarding(skipCalibration: true);
                            },
                            child: Text(AppStrings.haveAccount(lang)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
    }

    // Steps 1..3: Name & Gender -> Age, Language & World Country -> Multi-Domain IQ Calibration
    const totalSteps = 3;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 20, 8),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        onPressed: () => setState(() => _step = _step - 1),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: KnowAnimatedProgressBar(
                          value: _step / totalSteps,
                          height: 10,
                          color: c.primary,
                          backgroundColor: c.surfaceSubtle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$_step / $totalSteps',
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: switch (_step) {
                      1 => _buildNameGenderStep(theme, c, lang),
                      2 => _buildAgeLangCountryStep(theme, c, lang),
                      _ => _buildCalibrationLaunchStep(theme, c, lang),
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Page 1: Basic Profile — Name & Gender only
  Widget _buildNameGenderStep(ThemeData theme, KnowColors c, String lang) {
    const genders = [
      (id: 'Female', icon: Icons.female_rounded, subtitle: '3D Female Cartoon'),
      (id: 'Male', icon: Icons.male_rounded, subtitle: '3D Male Cartoon'),
      (id: 'Other', icon: Icons.auto_awesome_rounded, subtitle: 'Custom Avatar'),
    ];
    return KnowEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.t(lang, 'Welcome! Who are you?', 'स्वागत है! आपका नाम क्या है?'),
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.t(
              lang,
              'Enter your name and gender to personalize your 3D KnowIQ? identity.',
              'अपना नाम और लिंग चुनें ताकि आपका 3D अवतार तैयार हो सके।',
            ),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: AppStrings.t(lang, 'Your Name', 'आपका नाम'),
              hintText: 'e.g. Aarav / Priya',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              filled: true,
              fillColor: c.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            AppStrings.t(lang, 'Gender', 'लिंग'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          for (final g in genders) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: KnowInteractiveSurface(
                onTap: () => setState(() => _gender = g.id),
                color: _gender == g.id ? c.primarySoft : c.surface,
                borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                border: Border.all(
                  color: _gender == g.id ? c.primary : c.border,
                  width: _gender == g.id ? 2 : 1,
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [c.primary, c.orchid],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: c.primary.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(g.icon, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.id, style: theme.textTheme.titleMedium),
                          Text(g.subtitle, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    if (_gender == g.id)
                      Icon(Icons.check_circle_rounded, color: c.primary),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          KnowPrimaryButton(
            label: AppStrings.continueBtn(lang),
            onPressed: () => setState(() => _step = 2),
          ),
        ],
      ),
    );
  }

  /// Page 2: Age, Unified 17-Language Dropdown & World's All Countries Dropdown
  Widget _buildAgeLangCountryStep(ThemeData theme, KnowColors c, String lang) {
    final selectedTier =
        _selectedAge == null ? null : AgeTier.fromAge(_selectedAge);
    final isChildMode = selectedTier?.parentAssisted ?? false;
    const quickAges = [
      (age: 5, label: 'Little 3–6'),
      (age: 8, label: 'Junior 7–9'),
      (age: 11, label: 'Explorer 10–12'),
      (age: 15, label: 'Teen 13–17'),
      (age: 28, label: 'Adult 18–49'),
      (age: 58, label: '50+ Comfort'),
    ];

    return KnowEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.t(lang, 'Age, Language & Country', 'आयु, भाषा और देश'),
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(_previewText(_selectedAge), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          // Age Box
          KnowSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.t(lang, 'Age', 'आयु'),
                        style: theme.textTheme.titleMedium),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isChildMode ? c.emeraldSoft : c.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        selectedTier?.localizedTitle(lang) ??
                            AppStrings.t(lang, 'Neutral check', 'आयु चुनें'),
                        style: TextStyle(
                          color: isChildMode ? c.emerald : c.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: c.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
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
                        child: Text(
                          _selectedAge == null ? '--' : '$_selectedAge yrs',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: _selectedAge == null
                                ? c.textSecondary
                                : c.primary,
                            fontWeight: FontWeight.w900,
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
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in quickAges)
                      ChoiceChip(
                        label: Text(item.label),
                        selected: _selectedAge == item.age,
                        onSelected: (_) =>
                            setState(() => _selectedAge = item.age),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Language Dropdown (World Top 10 + India Top 10)
          DropdownButtonFormField<String>(
            initialValue: _interfaceLang,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Language',
              prefixIcon: const Icon(Icons.translate_rounded),
              filled: true,
              fillColor: c.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
              ),
            ),
            items: [
              for (final l in AppStrings.supportedLanguages)
                DropdownMenuItem(
                  value: l.code,
                  child: Text(
                    l.code == 'en' ? 'English' : '${l.native} (${l.name})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                _interfaceLang = val;
                _questionLang = val;
              });
            },
          ),
          const SizedBox(height: 14),
          // All 195 World Countries Dropdown
          DropdownButtonFormField<String>(
            initialValue: _countryCode,
            isExpanded: true,
            decoration: InputDecoration(
              labelText:
                  'Country (${WorldCountries.all.length} World Countries)',
              prefixIcon: const Icon(Icons.public_rounded),
              filled: true,
              fillColor: c.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
              ),
            ),
            items: [
              for (final country in WorldCountries.all)
                DropdownMenuItem(
                  value: country.code,
                  child: Text(
                    '${WorldCountries.flagEmoji(country.code)}  ${country.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _countryCode = val);
            },
          ),
          const SizedBox(height: 14),
          KnowSurfaceCard(
            color: c.primarySoft,
            padding: const EdgeInsets.all(12),
            child: Text(
              AppStrings.appOverview(lang),
              style: theme.textTheme.bodySmall?.copyWith(color: c.textPrimary),
            ),
          ),
          const SizedBox(height: 18),
          KnowPrimaryButton(
            label: AppStrings.continueBtn(lang),
            onPressed: _selectedAge == null ? null : () => setState(() => _step = 3),
          ),
        ],
      ),
    );
  }

  /// Page 3: Multi-Domain IQ Level Finder (Patterns, Logic, Memory, Speed, Spatial, Verbal & Math)
  Widget _buildCalibrationLaunchStep(ThemeData theme, KnowColors c, String lang) {
    return KnowEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/images/trophy_3d_cup.png',
                width: 112,
                height: 112,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.emoji_events_rounded, size: 72, color: c.primary),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            AppStrings.t(
              lang,
              'Find Your Starting IQ Level',
              'अपना शुरुआती IQ स्तर जानें',
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.t(
              lang,
              'This quick 9-domain check tests Patterns, Logic, Spatial Rotation, Memory, Visual Speed, Verbal Analogies, Reasoning & Arithmetic — not just math — to match your true level.',
              'यह जांच केवल गणित नहीं बल्कि पैटर्न, तर्क, मेमोरी, गति, स्थानिक सोच और भाषा सभी पहलुओं को मापती है।',
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          KnowSurfaceCard(
            color: c.primarySoft,
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final f in CognitiveField.values)
                  Chip(
                    avatar: Icon(f.icon, size: 16, color: c.primary),
                    label: Text(f.localizedShortName(lang)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          KnowPrimaryButton(
            label: 'FIND MY IQ LEVEL (9 DOMAINS)',
            onPressed: () {
              setState(() => _startWithCalibration = true);
              _finishOnboarding();
            },
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              setState(() => _startWithCalibration = false);
              _finishOnboarding(skipCalibration: true);
            },
            child: const Text('Start at Level 1 directly'),
          ),
        ],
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

/// Starter Check introduction (multi-domain calibration across all 9 IQ fields).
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
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.asset(
                        'assets/images/hero_3d_iq.png',
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const KnowLogo(size: 72, variant: KnowLogoVariant.iconOnly),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Multi-Domain IQ Calibration',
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
                    'Tests all 9 IQ pillars: Patterns, Logic, Memory, Speed, Spatial, Verbal, Knowledge, Recall & Arithmetic.',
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
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  KnowPrimaryButton(
                    label: 'START CALIBRATION CHECK',
                    onPressed: () {
                      final items = repo.buildPlacementQuiz(
                        sessionSeed: DateTime.now().millisecondsSinceEpoch,
                      );
                      Navigator.of(context).pushReplacement(
                        KnowPageRoute(
                          builder: (_) => QuestionCanvasScreen(
                            items: items,
                            isBaseline: true,
                            countsAsTry: false,
                            sessionTitle: 'Multi-Domain IQ Calibration',
                            untimed: true,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back'),
                  ),
                  if (state.totalXp > 0) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Current: ${state.totalXp} XP · ${state.streakDays}d streak · ${state.tryEconomy.heartsRemaining}/5 hearts',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Calibrated IQ Level & Starting Point Result Screen with 3D Trophy + XP/Streak/Hearts.
class StartingPointResultScreen extends ConsumerWidget {
  final VoidCallback onStartFirstTask;

  const StartingPointResultScreen({
    super.key,
    required this.onStartFirstTask,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final theme = Theme.of(context);
    final state = ref.watch(appControllerProvider);
    final overall = state.overallEstimate;
    final sorted = List<CognitiveField>.from(CognitiveField.values)
      ..sort((a, b) => (state.fieldEstimates[b]?.thetaHat ?? 0)
          .compareTo(state.fieldEstimates[a]?.thetaHat ?? 0));
    final opportunity = sorted.last;
    final levelTier = (overall.practiceIndex / 25).ceil().clamp(1, 5);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: KnowFloatingPulse(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/images/trophy_3d_cup.png',
                        width: 112,
                        height: 112,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const KnowLogo(size: 72, variant: KnowLogoVariant.iconOnly),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your IQ Calibration Result',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Chip(
                      avatar: Icon(Icons.bolt_rounded, color: c.amber, size: 18),
                      label: Text('${state.totalXp} XP'),
                    ),
                    Chip(
                      avatar: Icon(Icons.local_fire_department_rounded,
                          color: c.amber, size: 18),
                      label: Text('${state.streakDays}d Streak'),
                    ),
                    Chip(
                      avatar:
                          Icon(Icons.favorite_rounded, color: c.danger, size: 18),
                      label: Text('${state.tryEconomy.heartsRemaining}/5 Hearts'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                KnowSurfaceCard(
                  color: c.surface,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'LEVEL $levelTier · ${BrandTokens.betaScoreLabel.toUpperCase()}',
                        style: theme.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.ageTier.showIqEstimate
                            ? '${overall.betaStageLabel} (${overall.practiceIndex}/100)'
                            : overall.betaStageLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Calibrated across all 9 cognitive fields (Patterns, Logic, Memory, Speed, Spatial, Verbal & Arithmetic).',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                KnowSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < 3 && i < sorted.length; i++) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(sorted[i].shortName,
                                style: theme.textTheme.titleMedium),
                            Text(
                              i == 0
                                  ? 'Strength'
                                  : i == 1
                                      ? 'Steady'
                                      : 'Room to grow',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: c.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        KnowAnimatedProgressBar(
                          value: state.fieldEstimates[sorted[i]]
                                  ?.normalizedProgress ??
                              0.5,
                          height: 8,
                          color: c.primary,
                        ),
                        if (i < 2) const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${opportunity.shortName} has the most room to grow. We tuned your starting path accordingly!',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                KnowPrimaryButton(
                  label: 'ENTER KNOWIQ? HOME',
                  onPressed: onStartFirstTask,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
