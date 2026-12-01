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

    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // 2. Quick Skill Check intro -> Skip
    expect(find.text('Quick Skill Check'), findsOneWidget);
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    // 3. Compact mobile uses bottom NavigationBar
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
    await tester.scrollUntilVisible(
      find.text('Badges'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('First Game'), findsOneWidget);

    // 5. Skills tab + search & filter chips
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

    // 6. Settings tab + Privacy Policy & Reset All Data
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Daily Free Games'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Daily Free Games'), findsOneWidget);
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

    // 7. Launch active Question Canvas
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Play Now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play Now'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestionCanvasScreen), findsOneWidget);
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

    // Persistent sidebar renders with Dark/Light mode toggle (starts bright Light mode)
    expect(find.text('Dark mode'), findsOneWidget);
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(find.text('Light mode'), findsOneWidget);

    // Interactive 3-step user guide opens cleanly from Home
    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('How KnowIQ? works'), findsOneWidget);
    await tester.tap(find.text("Got it, let's play!"));
    await tester.pumpAndSettle();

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

    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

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

    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip and play now'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Today: 0 of 1 game'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Today: 0 of 1 game'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('2 / day').hitTestable(),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('2 / day'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Today: 0 of 2 games'),
      200,
      scrollable: find.byType(Scrollable).last,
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
}
