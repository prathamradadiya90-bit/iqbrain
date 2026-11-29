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

    // 1. Neutral Age Screen starts empty '--' (zero adult default)
    expect(find.text('Who is playing today?'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);

    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // 2. Baseline Intro screen -> Skip
    expect(find.text('Your Starting Snapshot'), findsOneWidget);
    await tester.tap(find.text('Skip for now and jump to daily task'));
    await tester.pumpAndSettle();

    // 3. Compact mobile uses bottom NavigationBar
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's 2-minute task"), findsOneWidget);

    // 4. Growth tab + Radar toggle + Milestones
    await tester.tap(find.text('Growth'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Practice Insight'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Practice Insight'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Radar'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Radar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Radar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Milestones'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('First Spark'), findsOneWidget);

    // 5. Train tab + search & filter chips
    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    expect(find.text('12 Cognitive Fields'), findsOneWidget);
    await tester.ensureVisible(find.text('Memory'));
    await tester.tap(find.text('Memory'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Working Memory'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Working Memory'), findsOneWidget);

    // 6. Profile tab + In-App Privacy Policy & Local Data Erasure
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Plan & Try Economy'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Plan & Try Economy'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Privacy Policy & Data Disclosures'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Privacy Policy & Data Disclosures'));
    await tester.pumpAndSettle();
    expect(find.text('Privacy Policy & Disclosures'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Erase All Local Profile Data'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Erase All Local Profile Data'), findsOneWidget);

    // 7. Launch active Question Canvas
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play now'));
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
    await tester.tap(find.text('Skip for now and jump to daily task'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Daily Mystery Puzzle'), findsOneWidget);
  });

  testWidgets('1920px Desktop uses Sidebar, Dark Mode toggle, and Search',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(1920, 1080));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip for now and jump to daily task'));
    await tester.pumpAndSettle();

    // Persistent sidebar renders with Light/Dark mode toggle (starts Dark)
    expect(find.text('Light mode'), findsOneWidget);
    await tester.tap(find.text('Light mode'));
    await tester.pumpAndSettle();
    expect(find.text('Dark mode'), findsOneWidget);

    // Train search works cleanly
    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Spatial');
    await tester.pumpAndSettle();
    expect(find.text('Visual-Spatial Reasoning'), findsOneWidget);
  });

  testWidgets('390px Mobile: Under-13 profile hides social and shows zero-ad mode',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(390, 844));

    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip for now and jump to daily task'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Child-safe mode: zero ads shown.'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Child-safe mode: zero ads shown.'), findsOneWidget);
    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    expect(find.text('Invite-Code Friend Challenges (13+)'), findsNothing);
    expect(
      find.text('Locked untimed for Comfort 50+ and youth protection'),
      findsOneWidget,
    );
  });

  testWidgets(
      '390px Mobile: Daily Goal customization & Gentle Pacing Spatial Rotation',
      (tester) async {
    await _pumpAppAtSize(tester, const Size(390, 844));

    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip for now and jump to daily task'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Daily Goal: 0 / 1 session'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Daily Goal: 0 / 1 session'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('2 / day'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('2 / day'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Daily Goal: 0 / 2 sessions'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Daily Goal: 0 / 2 sessions'), findsOneWidget);

    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Gentle Pacing: 25s guide active'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Visual-Spatial Reasoning'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Visual-Spatial Reasoning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Visual-Spatial Reasoning'));
    await tester.pumpAndSettle();
    expect(find.text('1/5'), findsOneWidget);
    expect(find.textContaining('Pace '), findsOneWidget);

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
}
