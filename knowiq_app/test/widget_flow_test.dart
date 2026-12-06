import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:knowiq_app/core/l10n/app_strings.dart';
import 'package:knowiq_app/core/theme/app_theme.dart';
import 'package:knowiq_app/core/widgets/know_components.dart';
import 'package:knowiq_app/core/widgets/know_mascot_loader.dart';
import 'package:knowiq_app/core/widgets/know_motion.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/procedural_generators.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:knowiq_app/features/session/presentation/question_canvas_screen.dart';
import 'package:knowiq_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpAppAtSize(WidgetTester tester, Size size) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });
  SharedPreferences.setMockInitialValues({});

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ],
      child: const KnowIQApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _completeV3Onboarding(WidgetTester tester, int age) async {
  // Step 0: Hero Mascot Welcome
  expect(find.text('GET STARTED'), findsOneWidget);
  await tester.tap(find.text('GET STARTED'));
  await tester.pumpAndSettle();

  // Step 1 (1 / 4): Name & Gender
  expect(find.text('Welcome! Who are you?'), findsOneWidget);
  expect(find.text('1 / 4'), findsOneWidget);
  await tester.enterText(find.byType(TextField).first, 'Aarav');
  await tester.ensureVisible(find.text('Female'));
  await tester.tap(find.text('Female'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('CONTINUE'));
  await tester.tap(find.text('CONTINUE'));
  await tester.pumpAndSettle();

  // Step 2 (2 / 4): Exact Age, Language & World Country (no age-group chips)
  expect(find.text('Age, Language & Country'), findsOneWidget);
  expect(find.text('2 / 4'), findsOneWidget);
  expect(find.text('✨ Level Up Daily!'), findsOneWidget);
  expect(find.text('Adult 18–49'), findsNothing);
  await tester.enterText(find.byType(TextField).first, '$age');
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.text('Select your language'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Select your language'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('English').last);
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.text('Select your country'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Select your country'));
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Afghanistan').last);
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.text('CONTINUE'));
  await tester.tap(find.text('CONTINUE'));
  await tester.pumpAndSettle();

  // Step 3 (3 / 4): Daily Time Goal (1-3, 3-9, 10-30 min/day)
  expect(find.text('3 / 4'), findsOneWidget);
  expect(find.text('1–3 minutes per day'), findsOneWidget);
  expect(find.text('3–9 minutes per day'), findsOneWidget);
  expect(find.text('10–30 minutes per day'), findsOneWidget);
  await tester.ensureVisible(find.text('3–9 minutes per day'));
  await tester.tap(find.text('3–9 minutes per day'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('CONTINUE'));
  await tester.tap(find.text('CONTINUE'));
  await tester.pumpAndSettle();

  // Step 4 (4 / 4): Multi-Domain Practice Check Intro -> enter Level 1 directly for fast flow test
  expect(find.text('Find Your Starting Practice Level'), findsOneWidget);
  expect(find.text('4 / 4'), findsOneWidget);
  await tester.ensureVisible(find.text('Start at Level 1 directly'));
  await tester.tap(find.text('Start at Level 1 directly'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('320px Compact Mobile: v3 Onboarding -> 4-Tab Shell -> Session',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(320, 640));
    await _completeV3Onboarding(tester, 28);

    // 4-tab bottom NavigationBar (Home, Growth, Friends, Me)
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Growth'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('Me'), findsOneWidget);

    // Growth tab shows 9-field strength map & Practice Index (beta)
    await tester.tap(find.text('Growth'));
    await tester.pumpAndSettle();
    expect(find.text('Practice Index (beta)'), findsOneWidget);
    expect(find.text('0/9'), findsOneWidget);

    // Friends tab
    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();
    expect(find.text('Friends & Goals'), findsOneWidget);

    // Me tab -> Privacy Policy & Reset All Data
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Privacy Policy'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Launch Home -> Start 1 · Unit 1 -> Question Canvas
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('START 1 · UNIT 1').first,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('START 1 · UNIT 1').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('START 1 · UNIT 1').first);
    await tester.pumpAndSettle();
    expect(find.text('1/7'), findsOneWidget);
    expect(find.text('CHECK'), findsOneWidget);
  });

  testWidgets('768px Tablet uses NavigationRail cleanly', (tester) async {
    await _pumpAppAtSize(tester, const Size(768, 1024));
    await _completeV3Onboarding(tester, 28);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Daily Puzzle'), findsOneWidget);
  });

  testWidgets('1920px Desktop uses Sidebar and Dark Mode toggle', (tester) async {
    await _pumpAppAtSize(tester, const Size(1920, 1080));
    await _completeV3Onboarding(tester, 28);

    expect(find.text('Dark mode'), findsOneWidget);
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(find.text('Light mode'), findsOneWidget);
  });

  testWidgets('390px Mobile: Under-13 profile locks Friends to Child-Safe Private Mode',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(390, 844));
    await _completeV3Onboarding(tester, 8);

    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();
    expect(find.text('Child-Safe Private Mode'), findsOneWidget);
  });

  testWidgets('QuestionCanvasScreen guards empty items', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
        ],
        child: const MaterialApp(
          home: QuestionCanvasScreen(
            items: [],
            isBaseline: false,
            sessionTitle: 'Empty Guard Test',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No items ready right now.'), findsOneWidget);
  });

  testWidgets('Motion components & Reduced Motion render cleanly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Column(
              children: [
                KnowEmptyState(
                  icon: Icons.inbox_rounded,
                  title: 'All caught up',
                  subtitle: 'Nothing pending right now.',
                ),
                KnowPrimaryButton(
                  label: 'Save',
                  isSuccess: true,
                  successLabel: 'Saved!',
                  onPressed: null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
    expect(find.text('Saved!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Big Text Mode scales MediaQuery textScaler across all tabs',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(360, 780));
    await _completeV3Onboarding(tester, 25);

    // Go to Me tab and toggle Big Text Mode ON
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Big Text Mode'), findsOneWidget);

    final beforeContext = tester.element(find.text('Big Text Mode'));
    final beforeScale = MediaQuery.textScalerOf(beforeContext).scale(16.0);
    expect(beforeScale, 16.0);

    await tester.tap(find.text('Big Text Mode'));
    await tester.pumpAndSettle();

    final afterContext = tester.element(find.text('Big Text Mode'));
    final afterScale = MediaQuery.textScalerOf(afterContext).scale(16.0);
    expect(afterScale, greaterThan(18.0));

    // Verify Growth, Friends, and Home render cleanly with Big Text Mode ON
    await tester.tap(find.text('Growth'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Language switch updates whole app UI & script font (Mukta Vaani)',
      (tester) async {
    expect(AppTheme.fontFamilyForLanguage('gu'), contains('MuktaVaani'));
    expect(AppTheme.fontFamilyForLanguage('hi'), contains('Mukta'));
    expect(AppTheme.fontFamilyForLanguage('en'), contains('PlusJakartaSans'));

    await _pumpAppAtSize(tester, const Size(390, 844));
    await _completeV3Onboarding(tester, 25);

    // Switch language to Gujarati in Me tab
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.text('Profile & Settings')),
    );
    container
        .read(appControllerProvider.notifier)
        .setLanguages(interfaceLang: 'gu', questionLang: 'gu');
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.tr('gu', 'Profile & Settings')), findsOneWidget);
    expect(find.text(AppStrings.tr('gu', 'Display & Sound')), findsOneWidget);
    expect(find.text(AppStrings.tr('gu', 'Big Text Mode')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(AppStrings.navGrowth('gu')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.tr('gu', 'Your Progress')), findsOneWidget);

    await tester.tap(find.text(AppStrings.navFriends('gu')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.tr('gu', 'Friends & Goals')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('KnowMascotInfinityLoader renders cleanly in reduced motion',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: KnowBrandedLoadingCard(message: 'Loading your journey...'),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Loading your journey...'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('QuestionCanvasScreen tactile rotateAndFold updates rotation angle live',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final spatialItem = ProceduralGenerators.generateSpatialRotation(
      tier: 2,
      seed: 123,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
        ],
        child: MaterialApp(
          theme: AppTheme.build(
            brightness: Brightness.light,
            comfortMode: false,
          ),
          home: QuestionCanvasScreen(
            items: [spatialItem],
            isBaseline: false,
            sessionTitle: 'Tactile Rotation Test',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0°'), findsOneWidget);
    await tester.tap(find.text('+90°'));
    await tester.pumpAndSettle();
    expect(find.text('90°'), findsOneWidget);

    await tester.tap(find.text('-90°'));
    await tester.pumpAndSettle();
    expect(find.text('0°'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
