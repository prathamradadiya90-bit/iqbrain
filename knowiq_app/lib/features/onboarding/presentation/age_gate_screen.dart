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
/// 0: Logo Welcome (KnowIQ? 3D emblem, GET STARTED, local-first notice)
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
  String? _gender;
  String? _interfaceLang;
  String? _questionLang;
  String? _countryCode;
  int? _selectedAge;
  int? _dailyGoalOption; // 1: 1-3 min, 2: 3-9 min, 3: 10-30 min
  String? _stepError;
  bool _startWithCalibration = true;
  bool _enableRemindersAndWidget = true;
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _stepAge(int delta) {
    setState(() {
      _stepError = null;
      if (_selectedAge == null) {
        _selectedAge = delta > 0 ? 18 : 11;
      } else {
        _selectedAge = (_selectedAge! + delta).clamp(3, 99);
      }
      _ageCtrl.text = '$_selectedAge';
    });
  }

  Future<void> _finishOnboarding({bool skipCalibration = false}) async {
    final age = _selectedAge ?? 0;
    final lang = _interfaceLang ?? 'en';
    final countryCode = _countryCode ?? 'IN';
    final ctrl = ref.read(appControllerProvider.notifier);
    final countryName = WorldCountries.all
        .firstWhere(
          (c) => c.code == countryCode,
          orElse: () => WorldCountries.all.first,
        )
        .name;

    ctrl.setLanguages(
      interfaceLang: lang,
      questionLang: _questionLang ?? lang,
    );
    ctrl.updateBasicProfile(
      name: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : 'Explorer',
      gender: _gender ?? 'Female',
      country: countryName,
      language: lang,
    );
    ctrl.setMotivation('iq_calibration');
    ctrl.setDailyMinutes(_dailyGoalOption ?? 2);
    ctrl.updateReminderSettings(enabled: _enableRemindersAndWidget);
    if (_enableRemindersAndWidget) {
      ctrl.markWidgetPromptShown();
    }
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
    final lang = _interfaceLang ?? 'en';
    if (age == null) {
      return AppStrings.t(
        lang,
        'Fill in your age, language, and country to personalize your daily quests.',
        'अपनी आयु, भाषा और देश भरें ताकि आपका दैनिक अनुभव तैयार हो सके।',
      );
    }
    return AgeTier.fromAge(age).localizedPreview(lang);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final lang = _interfaceLang ?? 'en';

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
                              width: 184,
                              height: 184,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    c.primary.withValues(alpha: 0.16),
                                    c.secondary.withValues(alpha: 0.10),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  BrandTokens.heroMascotAsset,
                                  width: 176,
                                  height: 176,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const KnowLogo(
                                    size: 132,
                                    variant: KnowLogoVariant.iconOnly,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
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
                              'दिन में 2 मिनट में अपनी सोच और तर्क का अभ्यास करें',
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(
                              lang,
                              BrandTokens.welcomeSubline,
                              'रोज़ पज़ल्स का अभ्यास करें और अपनी प्रगति देखें।',
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w600,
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
                          Text(
                            AppStrings.t(
                              lang,
                              'Local-first · No account needed · Ages 3–99',
                              'ऑफ़लाइन-फ़र्स्ट · कोई खाता आवश्यक नहीं · आयु 3–99',
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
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

    // Steps 1..4: Name & Gender -> Age, Language & World Country -> Daily Time Goal -> Multi-Domain IQ Calibration
    const totalSteps = 4;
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
                        onPressed: () => setState(() {
                          _stepError = null;
                          _step = _step - 1;
                        }),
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
                      3 => _buildDailyTimeGoalStep(theme, c, lang),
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
          Center(
            child: ClipOval(
              child: Image.asset(
                BrandTokens.heroMascotAsset,
                width: 82,
                height: 82,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const KnowLogo(size: 64, variant: KnowLogoVariant.iconOnly),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            AppStrings.t(lang, 'Welcome! Who are you?', 'स्वागत है! आपका नाम क्या है?'),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.t(
              lang,
              'Meet the brain buddy built for you.',
              'अपने पर्सनल 3D ब्रेन बडी से मिलें।',
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_stepError != null) setState(() => _stepError = null);
            },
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
                onTap: () => setState(() {
                  _gender = g.id;
                  _stepError = null;
                }),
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
          if (_stepError != null && _step == 1) ...[
            const SizedBox(height: 6),
            Text(
              _stepError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.danger,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 14),
          KnowPrimaryButton(
            label: AppStrings.continueBtn(lang),
            onPressed: () {
              final hasName = _nameCtrl.text.trim().isNotEmpty;
              final hasGender = _gender != null;
              if (!hasName || !hasGender) {
                setState(() {
                  _stepError = AppStrings.t(
                    lang,
                    'Please enter your name and choose your gender to continue.',
                    'आगे बढ़ने के लिए कृपया अपना नाम और लिंग चुनें।',
                  );
                });
                return;
              }
              setState(() {
                _stepError = null;
                _step = 2;
              });
            },
          ),
        ],
      ),
    );
  }

  /// Page 2: Age (exact entry only), Polished Language & World Country Card
  Widget _buildAgeLangCountryStep(ThemeData theme, KnowColors c, String lang) {
    final validAge = _selectedAge != null && _selectedAge! >= 3 && _selectedAge! <= 99;
    final allThreeFilled = validAge && _interfaceLang != null && _countryCode != null;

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
          // 1. Clean Age Input & Stepper Card (no named age-group chips)
          KnowSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t(lang, 'Your Age (3–99)', 'आपकी आयु (3–99)'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: validAge ? c.primary : c.border,
                      width: validAge ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      _StepperButton(
                        icon: Icons.remove_rounded,
                        tooltip: 'Decrease age',
                        onTap: () => _stepAge(-1),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 2,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.w900,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            hintText: '--',
                            hintStyle: theme.textTheme.headlineMedium?.copyWith(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          onChanged: (raw) {
                            final parsed = int.tryParse(raw.trim());
                            setState(() {
                              _stepError = null;
                              _selectedAge = (parsed != null && parsed >= 3 && parsed <= 99)
                                  ? parsed
                                  : null;
                            });
                          },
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
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 2 & 3. Clean Unified Language & World Country Card
          KnowSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t(lang, 'Language', 'भाषा'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _interfaceLang,
                  isExpanded: true,
                  hint: Text(
                    AppStrings.t(lang, 'Select your language', 'अपनी भाषा चुनें'),
                    overflow: TextOverflow.ellipsis,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.translate_rounded),
                    filled: true,
                    fillColor: c.surfaceSubtle,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                      borderSide: BorderSide(color: c.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                      borderSide: BorderSide(
                        color: _interfaceLang != null ? c.primary : c.border,
                      ),
                    ),
                  ),
                  items: [
                    for (final l in AppStrings.supportedLanguages)
                      DropdownMenuItem(
                        value: l.code,
                        child: Text(
                          l.code == 'en'
                              ? 'English'
                              : '${l.native} (${l.name})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() {
                      _interfaceLang = val;
                      _questionLang = val;
                      _stepError = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.t(lang, 'Country', 'देश'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _countryCode,
                  isExpanded: true,
                  hint: Text(
                    AppStrings.t(lang, 'Select your country', 'अपना देश चुनें'),
                    overflow: TextOverflow.ellipsis,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.public_rounded),
                    filled: true,
                    fillColor: c.surfaceSubtle,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                      borderSide: BorderSide(color: c.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                      borderSide: BorderSide(
                        color: _countryCode != null ? c.primary : c.border,
                      ),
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
                    if (val == null) return;
                    setState(() {
                      _countryCode = val;
                      _stepError = null;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 1-3 word daily excitement hook replacing the spec wall
          Text(
            '✨ ${AppStrings.t(lang, BrandTokens.dailyExcitementHook, "रोज़ जीतें नया स्तर!")}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: c.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
            ),
          ),
          if (_stepError != null && _step == 2) ...[
            const SizedBox(height: 8),
            Text(
              _stepError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.danger,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 14),
          KnowPrimaryButton(
            label: AppStrings.continueBtn(lang),
            onPressed: () {
              if (!allThreeFilled) {
                final missing = <String>[];
                if (!validAge) missing.add(AppStrings.t(lang, 'Age (3–99)', 'आयु'));
                if (_interfaceLang == null) {
                  missing.add(AppStrings.t(lang, 'Language', 'भाषा'));
                }
                if (_countryCode == null) {
                  missing.add(AppStrings.t(lang, 'Country', 'देश'));
                }
                setState(() {
                  _stepError = AppStrings.t(
                    lang,
                    'Please fill ${missing.join(", ")} to continue.',
                    'आगे बढ़ने के लिए कृपया ${missing.join(", ")} भरें।',
                  );
                });
                return;
              }
              setState(() {
                _stepError = null;
                _step = 3;
              });
            },
          ),
        ],
      ),
    );
  }

  /// Page 3: Daily Practice Time Goal (1-3 min, 3-9 min, 10-30 min per day)
  Widget _buildDailyTimeGoalStep(ThemeData theme, KnowColors c, String lang) {
    const timeOptions = [
      (
        id: 1,
        title: '1–3 minutes per day',
        hindi: 'प्रतिदिन 1–3 मिनट',
        encouragement: 'Quick brain sparks that turn spare seconds into smart daily wins!',
        icon: Icons.bolt_rounded,
      ),
      (
        id: 2,
        title: '3–9 minutes per day',
        hindi: 'प्रतिदिन 3–9 मिनट',
        encouragement: 'The sweet spot — sharper memory, focus, and logic every single week!',
        icon: Icons.local_fire_department_rounded,
      ),
      (
        id: 3,
        title: '10–30 minutes per day',
        hindi: 'प्रतिदिन 10–30 मिनट',
        encouragement: 'Deep focus mode — build steady cognitive habits and mastery streaks!',
        icon: Icons.rocket_launch_rounded,
      ),
    ];

    return KnowEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ClipOval(
              child: Image.asset(
                BrandTokens.heroMascotAsset,
                width: 82,
                height: 82,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const KnowLogo(size: 64, variant: KnowLogoVariant.iconOnly),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            AppStrings.t(
              lang,
              'How much time will you invest each day?',
              'आप हर दिन कितना समय देंगे?',
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.t(
              lang,
              'Choose one daily rhythm to power your progress.',
              'अपनी प्रगति के लिए एक दैनिक लक्ष्य चुनें।',
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 18),
          for (final opt in timeOptions) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: KnowInteractiveSurface(
                onTap: () => setState(() {
                  _dailyGoalOption = opt.id;
                  _stepError = null;
                }),
                color: _dailyGoalOption == opt.id ? c.primarySoft : c.surface,
                borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                border: Border.all(
                  color: _dailyGoalOption == opt.id ? c.primary : c.border,
                  width: _dailyGoalOption == opt.id ? 2.2 : 1,
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [c.primary, c.orchid],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(opt.icon, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t(lang, opt.title, opt.hindi),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            opt.encouragement,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: c.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_dailyGoalOption == opt.id)
                      Icon(Icons.check_circle_rounded, color: c.primary),
                  ],
                ),
              ),
            ),
          ],
          if (_stepError != null && _step == 3) ...[
            const SizedBox(height: 4),
            Text(
              _stepError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.danger,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 6),
          KnowSurfaceCard(
            color: c.primarySoft,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _enableRemindersAndWidget,
              onChanged: (v) => setState(() => _enableRemindersAndWidget = v),
              secondary: Icon(Icons.notifications_active_rounded, color: c.primary),
              title: Text(
                AppStrings.t(
                  lang,
                  'Enable streak reminders & Home Widget',
                  'स्ट्रीक रिमाइंडर और होम विजेट चालू करें',
                ),
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                AppStrings.t(
                  lang,
                  'Playful daily alerts + rotating emoji streak widget',
                  'रोज़ाना मज़ेदार रिमाइंडर और इमोजी स्ट्रीक विजेट',
                ),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 12),
          KnowPrimaryButton(
            label: AppStrings.continueBtn(lang),
            onPressed: () {
              if (_dailyGoalOption == null) {
                setState(() {
                  _stepError = AppStrings.t(
                    lang,
                    'Please select one daily time option to continue.',
                    'आगे बढ़ने के लिए कृपया एक दैनिक समय चुनें।',
                  );
                });
                return;
              }
              setState(() {
                _stepError = null;
                _step = 4;
              });
            },
          ),
        ],
      ),
    );
  }

  /// Page 4: Multi-Domain IQ Level Finder (2 questions per field across all 9 fields)
  Widget _buildCalibrationLaunchStep(ThemeData theme, KnowColors c, String lang) {
    return KnowEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: KnowFloatingPulse(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      c.primary.withValues(alpha: 0.16),
                      c.secondary.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/images/trophy_3d_cup.png',
                    width: 102,
                    height: 102,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.emoji_events_rounded, size: 72, color: c.primary),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.t(
              lang,
              'Find Your Starting Practice Level',
              'अपना शुरुआती अभ्यास स्तर जानें',
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.t(
              lang,
              'Nine skills. Two questions each. A clear practice snapshot.',
              'सभी 9 कौशलों से 2-2 प्रश्न — आपकी शुरुआती अभ्यास झलक के लिए।',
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
            label: 'FIND MY PRACTICE LEVEL (9 DOMAINS)',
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
                    'Multi-Domain Practice Check',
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
                    'Explores all 9 cognitive skills: Patterns, Logic, Memory, Speed, Spatial, Verbal, Knowledge, Recall & Arithmetic.',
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
                            sessionTitle: 'Multi-Domain Practice Check',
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
    final dailyLabel = switch (state.dailyMinutes) {
      1 => '1–3 min/day',
      3 => '10–30 min/day',
      _ => '3–9 min/day',
    };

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
                    child: Container(
                      width: 132,
                      height: 132,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            c.primary.withValues(alpha: 0.18),
                            c.secondary.withValues(alpha: 0.12),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          BrandTokens.heroMascotAsset,
                          width: 122,
                          height: 122,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const KnowLogo(size: 84, variant: KnowLogoVariant.iconOnly),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your Starting Practice Profile Is Ready!',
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
                      avatar: Icon(Icons.timer_rounded, color: c.primary, size: 18),
                      label: Text(dailyLabel),
                    ),
                    Chip(
                      avatar:
                          Icon(Icons.favorite_rounded, color: c.danger, size: 18),
                      label: Text('${state.tryEconomy.heartsRemaining}/5 Hearts'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [c.primary, const Color(0xFF1E0B5C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'PRACTICE INDEX (BETA) · LEVEL $levelTier',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.secondary,
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.ageTier.showIqEstimate
                            ? '${overall.practiceIndex}'
                            : overall.betaStageLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.ageTier.showIqEstimate
                            ? '${overall.betaStageLabel} · Band ${overall.rangeLow}–${overall.rangeHigh}'
                            : overall.betaStageLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Practice snapshot across 18 puzzles (2 per cognitive skill).',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                KnowSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '9-Domain Skill Profile',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < sorted.length; i++) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                sorted[i].shortName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${state.fieldEstimates[sorted[i]]?.practiceIndex ?? 100}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: c.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        KnowAnimatedProgressBar(
                          value: state.fieldEstimates[sorted[i]]
                                  ?.normalizedProgress ??
                              0.5,
                          height: 7,
                          color: i < 3 ? c.secondary : c.primary,
                        ),
                        if (i < sorted.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Top focus unlocked: ${opportunity.shortName}. Your $dailyLabel path is ready!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                KnowSurfaceCard(
                  color: c.primarySoft,
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    BrandTokens.clinicalDisclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                KnowPrimaryButton(
                  label: 'START MY DAILY PATH',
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
