import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/widgets/know_components.dart';
import 'package:knowiq_app/core/widgets/know_motion.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:knowiq_app/features/session/presentation/question_canvas_screen.dart';
import 'package:knowiq_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpAppAtSize(WidgetTester tester, Size size) async {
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

Future<void> _completeV3Onboarding(WidgetTester tester, String agePreset) async {
  // Step 0: Logo Welcome
  expect(find.text('GET STARTED'), findsOneWidget);
  await tester.ensureVisible(find.text('GET STARTED'));
  await tester.tap(find.text('GET STARTED'));
  await tester.pumpAndSettle();

  // Step 1: Name & Gender
  expect(find.text('Welcome! Who are you?'), findsOneWidget);
  await tester.ensureVisible(find.text('CONTINUE'));
  await tester.tap(find.text('CONTINUE'));
  await tester.pumpAndSettle();

  // Step 2: Age, Language & All 195 Countries
  expect(find.text('Age, Language & Country'), findsOneWidget);
  expect(find.text('--'), findsOneWidget);
  await tester.ensureVisible(find.text(agePreset));
  await tester.tap(find.text(agePreset));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('CONTINUE'));
  await tester.tap(find.text('CONTINUE'));
  await tester.pumpAndSettle();

  // Step 3: Multi-Domain IQ Calibration Intro -> enter Level 1 directly for fast flow test
  expect(find.text('Find Your Starting IQ Level'), findsOneWidget);
  await tester.ensureVisible(find.text('Start at Level 1 directly'));
  await tester.tap(find.text('Start at Level 1 directly'));
  await tester.pumpAndSettle();

  // Interactive Tutorial: skip for fast flow tests
  final skipFinder = find.text('Skip Tutorial');
  if (skipFinder.evaluate().isNotEmpty) {
    await tester.tap(skipFinder);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('320px Compact Mobile: v3 Onboarding -> 4-Tab Shell -> Session',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(320, 640));
    await _completeV3Onboarding(tester, 'Adult 18–49');

    // 4-tab bottom NavigationBar (Home, Growth, Friends, Me)
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Growth'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('Me'), findsOneWidget);

    // Growth tab shows 9-field strength map & KnowIQ score (beta)
    await tester.tap(find.text('Growth'));
    await tester.pumpAndSettle();
    expect(find.text('KnowIQ score (beta)'), findsOneWidget);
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
    expect(find.text('1/10'), findsOneWidget);
    expect(find.text('CHECK'), findsOneWidget);
  });

  testWidgets('768px Tablet uses NavigationRail cleanly', (tester) async {
    await _pumpAppAtSize(tester, const Size(768, 1024));
    await _completeV3Onboarding(tester, 'Adult 18–49');

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Daily Puzzle'), findsOneWidget);
  });

  testWidgets('1920px Desktop uses Sidebar and Dark Mode toggle', (tester) async {
    await _pumpAppAtSize(tester, const Size(1920, 1080));
    await _completeV3Onboarding(tester, 'Adult 18–49');

    expect(find.text('Dark mode'), findsOneWidget);
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(find.text('Light mode'), findsOneWidget);
  });

  testWidgets('390px Mobile: Under-13 profile locks Friends to Child-Safe Private Mode',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(390, 844));
    await _completeV3Onboarding(tester, 'Junior 7–9');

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

  testWidgets(
      'Interactive Tutorial completes 5 steps with demo puzzle and replays from Me tab',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(390, 844));
    await tester.ensureVisible(find.text('GET STARTED'));
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('CONTINUE'));
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Adult 18–49'));
    await tester.tap(find.text('Adult 18–49'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('CONTINUE'));
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start at Level 1 directly'));
    await tester.tap(find.text('Start at Level 1 directly'));
    await tester.pumpAndSettle();

    // Step 1: Welcome
    expect(find.text('Welcome to KnowIQ?'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Step 2: Main Features
    expect(find.text('What you can do'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 3: Interactive Demo Puzzle
    expect(find.text('Try one quick puzzle'), findsOneWidget);
    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(
      find.text('Nice! Each step adds +2, so 6 + 2 = 8.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 4: Navigation Guidance
    expect(find.text('Finding your way around'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 5: Completion -> Start Using App
    expect(find.text("You're all set!"), findsOneWidget);
    await tester.tap(find.text('Start Using App'));
    await tester.pumpAndSettle();

    // Replay from Me (Profile) tab
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('How to Use (Replay Tutorial)'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('How to Use (Replay Tutorial)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to Use (Replay Tutorial)'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to KnowIQ?'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('How to Use (Replay Tutorial)'), findsOneWidget);
  });
}
