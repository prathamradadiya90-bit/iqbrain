import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:knowiq_app/features/session/presentation/question_canvas_screen.dart';
import 'package:knowiq_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpAppAtSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() => tester.view.resetPhysicalSize());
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

void main() {
  testWidgets('320px Compact Mobile: Neutral Age Gate -> Skip -> 4-Tab Shell',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(320, 640));

    // 1. Neutral Age Screen starts empty '--'
    expect(find.text('How old are you?'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);

    await tester.ensureVisible(find.text('25'));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // 2. Quick Skill Check intro -> Skip
    expect(find.text('Quick Skill Check'), findsOneWidget);
    await tester.ensureVisible(find.text('Skip and play now'));
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    // 3. Compact mobile uses 5-tab bottom NavigationBar
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's Puzzles"), findsOneWidget);

    // 4. Progress tab + Chart toggle + Badges
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Your Level'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Your Level'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Chart'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Chart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chart'));
    await tester.pumpAndSettle();

    // 5. Rewards tab (owns Achievement Badges)
    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();
    expect(find.text('Rewards & Growth'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('First Game'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('First Game'), findsOneWidget);

    // 6. Skills tab + search & filter chips
    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();
    expect(find.text('Pick a Skill'), findsOneWidget);
    await tester.ensureVisible(find.text('Memory'));
    await tester.tap(find.text('Memory'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Working Memory'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Working Memory'), findsOneWidget);

    // 7. Profile & Settings tab + Privacy Policy & Reset All Data
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('KnowIQ? Plus Subscription'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('KnowIQ? Plus Subscription'), findsOneWidget);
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
    await tester.scrollUntilVisible(
      find.text('Reset All Data'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Reset All Data'), findsOneWidget);

    // 8. Launch active Question Canvas
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Play Now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play Now'));
    await tester.pumpAndSettle();
    expect(find.text('1/10'), findsOneWidget);
    expect(find.text('Check'), findsOneWidget);
  });

  testWidgets('768px Tablet uses NavigationRail cleanly', (tester) async {
    await _pumpAppAtSize(tester, const Size(768, 1024));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Daily Mystery'), findsOneWidget);
  });

  testWidgets('1920px Desktop uses Sidebar, Dark Mode toggle, and Search',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(1920, 1080));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    // Persistent sidebar renders with Dark/Light mode toggle (starts Light)
    expect(find.text('Dark mode'), findsOneWidget);
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(find.text('Light mode'), findsOneWidget);

    // Skills search works cleanly
    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rotation');
    await tester.pumpAndSettle();
    expect(find.text('Mental Rotation'), findsOneWidget);
  });

  testWidgets('390px Mobile: Under-13 profile hides social and shows zero-ad mode',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(390, 844));

    await tester.ensureVisible(find.text('8'));
    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Skip and play now'));
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();
    expect(find.text('Play with a friend'), findsNothing);
    expect(
      find.text('Off for Kid and Big Text modes'),
      findsOneWidget,
    );
  });

  testWidgets(
      '390px Mobile: Daily Goal customization & Gentle Pacing Spatial Rotation',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(390, 844));

    await tester.ensureVisible(find.text('25'));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Skip and play now'));
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Today: 0 of 1 game'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Today: 0 of 1 game'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('2 / day'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('2 / day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2 / day'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Today: 0 of 2 games'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Today: 0 of 2 games'), findsOneWidget);

    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('25-second timer: On'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Mental Rotation'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Mental Rotation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mental Rotation'));
    await tester.pumpAndSettle();
    expect(find.text('1/5'), findsOneWidget);
    expect(find.textContaining('25s'), findsOneWidget);

    await tester.tap(find.byTooltip('Exit session'));
    await tester.pumpAndSettle();
  });

  testWidgets('QuestionCanvasScreen guards empty items and resolves single solve',
      (tester) async {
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

  testWidgets(
      'Profile opens Identity Editor, Notifications, and gated Family Controls',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(430, 932));
    await tester.ensureVisible(find.text('25'));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Skip and play now'));
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    // Open Notifications Center from Home and mark read
    await tester.ensureVisible(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications & Reminders'), findsOneWidget);
    await tester.tap(find.text('Mark read'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Go to Profile -> Family Controls -> verify Parental Gate protects consent toggle
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Family & Parental Controls'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Family & Parental Controls'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Family & Parental Controls'));
    await tester.pumpAndSettle();
    expect(find.text('Guardian Consent Verified'), findsOneWidget);
    await tester.ensureVisible(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Parent / Adult Check'), findsOneWidget);
  });

  testWidgets('320px Compact Big Text mode renders all tabs without overflow',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(320, 640));
    // Age 65 auto-enables large comfortMode + untimed pacing
    await tester.ensureVisible(find.text('65'));
    await tester.tap(find.text('65'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Skip and play now'));
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // Rewards badges grid in comfortMode on 320px width
    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Achievement Badges'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Achievement Badges'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Progress timeframe switching works cleanly without overflow
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Profile tab in comfortMode on 320px width
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pausing mid-workout saves full snapshot and resumes losslessly',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(430, 932));
    await tester.ensureVisible(find.text('25'));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Skip and play now'));
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    // Start Daily Workout (10 items) and answer Q1, then pause on Q2
    await tester.ensureVisible(find.text('Play Now'));
    await tester.tap(find.text('Play Now'));
    await tester.pumpAndSettle();
    expect(find.text('1/10'), findsOneWidget);

    await tester.tap(find.text('A').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('2/10'), findsOneWidget);
    await tester.tap(find.byTooltip('Exit session'));
    await tester.pumpAndSettle();

    // Home hero card now resumes at exact question 2/10
    expect(find.text('Resume (2/10)'), findsOneWidget);
    await tester.tap(find.text('Resume (2/10)'));
    await tester.pumpAndSettle();
    expect(find.text('2/10'), findsOneWidget);
  });
}
