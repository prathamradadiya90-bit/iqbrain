import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:knowiq_app/core/l10n/app_strings.dart';
import 'package:knowiq_app/core/theme/app_theme.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/cognitive_field.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/procedural_generators.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/question_item.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:knowiq_app/features/session/presentation/question_canvas_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapCanvas({
  required List<QuestionItem> items,
  bool darkMode = false,
  bool highContrast = false,
  bool comfortMode = false,
  bool reducedMotion = false,
  double textScale = 1.0,
}) {
  GoogleFonts.config.allowRuntimeFetching = false;
  return ProviderScope(
    overrides: [
      adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
    ],
    child: MaterialApp(
      theme: AppTheme.build(
        brightness: darkMode ? Brightness.dark : Brightness.light,
        highContrast: highContrast,
        comfortMode: comfortMode,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reducedMotion,
        ),
        child: child!,
      ),
      home: QuestionCanvasScreen(
        items: items,
        isBaseline: false,
        countsAsTry: false,
        sessionTitle: 'Interactive QA Practice',
        untimed: true,
      ),
    ),
  );
}

void main() {
  group('SessionShuffler format diversity', () {
    test('avoids back-to-back duplicate mechanics when pool has variety', () {
      final pool = <QuestionItem>[
        for (var i = 0; i < 4; i++)
          ProceduralGenerators.generateNumericalSeries(tier: 1, seed: 100 + i),
        for (var i = 0; i < 4; i++)
          ProceduralGenerators.generatePatternMatrix(tier: 1, seed: 200 + i),
        for (var i = 0; i < 4; i++)
          ProceduralGenerators.generateVisualOddOneOut(tier: 1, seed: 300 + i),
        for (var i = 0; i < 4; i++)
          ProceduralGenerators.generateSpatialRotation(tier: 1, seed: 400 + i),
      ];

      final session = SessionShuffler.buildSession(
        pool: pool,
        exposureHistory: const {},
        now: DateTime(2026, 12, 6),
        seed: 77,
        count: 8,
      );

      expect(session.length, 8);
      for (var i = 1; i < session.length; i++) {
        expect(
          session[i].mechanic,
          isNot(equals(session[i - 1].mechanic)),
          reason: 'Expected alternating mechanics at index $i',
        );
      }
      expect(session.map((q) => q.mechanic).toSet().length, greaterThanOrEqualTo(4));
    });

    test('single-mechanic pool falls back cleanly without failing', () {
      final pool = [
        for (var i = 0; i < 5; i++)
          ProceduralGenerators.generateNumericalSeries(tier: 2, seed: 500 + i),
      ];
      final session = SessionShuffler.buildSession(
        pool: pool,
        exposureHistory: const {},
        now: DateTime(2026, 12, 6),
        seed: 42,
        count: 4,
      );
      expect(session.length, 4);
      expect(
        session.every((q) => q.mechanic == QuestionMechanic.numberSeries),
        isTrue,
      );
    });

    test('daily workout mixes formats across core questions', () {
      final repo = ItemRepository();
      final workout = repo.buildDailyWorkout(
        todayFields: const [
          CognitiveField.fluidReasoning,
          CognitiveField.quantitativeReasoning,
          CognitiveField.visualSpatial,
        ],
        fieldTiers: const {},
        exposureHistory: const {},
        now: DateTime(2026, 12, 6),
        sessionSeed: 999,
        targetCount: 10,
      );
      expect(workout.length, greaterThanOrEqualTo(8));
      expect(workout.map((e) => e.mechanic).toSet().length, greaterThanOrEqualTo(3));
    });
  });

  group('QuestionCanvasScreen interactive mechanics & reliability', () {
    testWidgets('reverseOrder interactive builder supports undo, reset, and correct submit',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final item = QuestionItem(
        itemId: 'qa_rev_1',
        parentBaseId: 'qa_rev_1',
        field: CognitiveField.workingMemory,
        mechanic: QuestionMechanic.reverseOrder,
        difficultyTier: 1,
        irtA: 1.2,
        irtB: -0.5,
        prompt: 'Rebuild in reverse order:',
        memoryTokens: const ['X', 'Y', 'Z'],
        options: const [
          QuestionOption(id: 'A', label: 'Z  Y  X'),
          QuestionOption(id: 'B', label: 'X  Y  Z'),
        ],
        correctId: 'A',
        hint: 'Start from last.',
        explanation: 'Reversed is Z Y X.',
        seed: 55,
      );

      await tester.pumpWidget(_wrapCanvas(items: [item]));
      // Advance through flash timer (3 tokens -> 2 intervals * 700ms + buffer).
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();

      // Dismiss first-time tip banner cleanly.
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      // Tap X then test Undo and Reset.
      await tester.ensureVisible(find.text('X'));
      await tester.tap(find.text('X'));
      await tester.pump();
      expect(find.text('1/3'), findsOneWidget);
      await tester.ensureVisible(find.text('Undo'));
      await tester.tap(find.text('Undo'));
      await tester.pump();
      expect(find.text('0/3'), findsOneWidget);

      // Build Z -> Y -> X.
      await tester.ensureVisible(find.text('Z').last);
      await tester.tap(find.text('Z').last);
      await tester.pump();
      await tester.ensureVisible(find.text('Y').last);
      await tester.tap(find.text('Y').last);
      await tester.pump();
      await tester.ensureVisible(find.text('X').last);
      await tester.tap(find.text('X').last);
      await tester.pump();
      expect(find.text('3/3'), findsOneWidget);

      await tester.tap(find.text('CHECK'));
      await tester.pumpAndSettle();
      expect(find.text('Great thinking!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('matchingPairs maintains 1-to-1 bijection and validates complete links',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final pairItem = QuestionItem(
        itemId: 'qa_pairs_1',
        parentBaseId: 'qa_pairs_1',
        field: CognitiveField.verbalComprehension,
        mechanic: QuestionMechanic.matchingPairs,
        difficultyTier: 1,
        irtA: 1.2,
        irtB: -0.5,
        prompt: 'Match each opposite pair:',
        matchingPairs: const {'Hot': 'Cold', 'Day': 'Night'},
        options: const [],
        correctId: 'A',
        hint: 'Match opposites.',
        explanation: 'Hot pairs with Cold; Day pairs with Night.',
        seed: 11,
      );

      await tester.pumpWidget(_wrapCanvas(items: [pairItem]));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Hot'));
      await tester.tap(find.text('Hot'));
      await tester.pump();
      await tester.ensureVisible(find.text('Cold'));
      await tester.tap(find.text('Cold'));
      await tester.pump();
      expect(find.text('Matched 1 of 2'), findsOneWidget);

      // Re-assigning Cold to Day removes Hot's stale link automatically (1-to-1).
      await tester.ensureVisible(find.text('Day'));
      await tester.tap(find.text('Day'));
      await tester.pump();
      await tester.ensureVisible(find.text('Cold'));
      await tester.tap(find.text('Cold'));
      await tester.pump();
      expect(find.text('Matched 1 of 2'), findsOneWidget);

      // Complete proper mapping.
      await tester.ensureVisible(find.text('Hot'));
      await tester.tap(find.text('Hot'));
      await tester.pump();
      await tester.ensureVisible(find.text('Cold'));
      await tester.tap(find.text('Cold'));
      await tester.pump();
      await tester.ensureVisible(find.text('Day'));
      await tester.tap(find.text('Day'));
      await tester.pump();
      await tester.ensureVisible(find.text('Night'));
      await tester.tap(find.text('Night'));
      await tester.pump();
      expect(find.text('Matched 2 of 2'), findsOneWidget);

      await tester.tap(find.text('CHECK'));
      await tester.pumpAndSettle();
      expect(find.text('Great thinking!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'numberSeries active-recall typing normalizes value, blocks rapid double-tap, and renders breakdown summary',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      const item = QuestionItem(
        itemId: 'qa_num_1',
        parentBaseId: 'qa_num_1',
        field: CognitiveField.quantitativeReasoning,
        mechanic: QuestionMechanic.numberSeries,
        difficultyTier: 1,
        irtA: 1.2,
        irtB: -0.5,
        prompt: 'What number comes next?',
        subPrompt: '2   •   4   •   6   •   ?',
        options: [
          QuestionOption(id: 'opt_7', label: '7'),
          QuestionOption(id: 'opt_8', label: '8'),
        ],
        correctId: 'opt_8',
        hint: 'Add 2.',
        explanation: 'Add 2 each time: 8.',
        preserveOptionOrder: true,
        seed: 7,
      );

      await tester.pumpWidget(_wrapCanvas(items: const [item]));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Type answer'));
      await tester.tap(find.text('Type answer'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), ' 8.0 ');
      await tester.pump();
      expect(find.text('2   •   4   •   6   •   8.0'), findsOneWidget);

      // Rapid double-tap on CHECK should only open one feedback sheet.
      await tester.tap(find.text('CHECK'));
      await tester.tap(find.text('CHECK'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Great thinking!'), findsOneWidget);
      await tester.tap(find.text('SEE RESULTS'));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.skillsPracticedLabel('en')), findsOneWidget);
      expect(find.text(AppStrings.formatsCompletedLabel('en')), findsOneWidget);
      expect(find.text(AppStrings.practiceDisclaimer('en')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wordFluencyTyping normalizes whitespace and punctuation',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      const typingItem = QuestionItem(
        itemId: 'qa_type_1',
        parentBaseId: 'qa_type_1',
        field: CognitiveField.longTermRetrieval,
        mechanic: QuestionMechanic.wordFluencyTyping,
        difficultyTier: 1,
        irtA: 1.2,
        irtB: -0.5,
        prompt: 'Type an animal starting with T:',
        options: [QuestionOption(id: 'A', label: 'Tiger')],
        correctId: 'A',
        acceptedAnswers: ['tiger', 'turtle'],
        hint: 'Think of striped cats.',
        explanation: 'Tiger is valid.',
        seed: 9,
      );

      await tester.pumpWidget(_wrapCanvas(items: const [typingItem]));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '  TIGER!  ');
      await tester.pump();
      await tester.tap(find.text('CHECK'));
      await tester.pumpAndSettle();
      expect(find.text('Great thinking!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'renders cleanly on 320px compact viewport with Big Text, High Contrast, Dark Mode, and Reduced Motion',
        (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({});

      final seriesItem =
          ProceduralGenerators.generateNumericalSeries(tier: 2, seed: 303);
      await tester.pumpWidget(
        _wrapCanvas(
          items: [seriesItem],
          darkMode: true,
          highContrast: true,
          comfortMode: true,
          reducedMotion: true,
          textScale: 1.4,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('CHECK'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Contextual mechanic tip persistence & backward compatibility', () {
    test('hydrates legacy JSON without seenMechanicTips and persists mark/skip/reset',
        () async {
      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': jsonEncode({
          'userName': 'Alex',
          'userAge': 25,
          'totalXp': 40,
        }),
      });

      final container = ProviderContainer(
        overrides: [
          adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
        ],
      );
      addTearDown(container.dispose);

      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      var st = container.read(appControllerProvider);
      expect(st.isHydrated, isTrue);
      expect(st.seenMechanicTips, isEmpty);

      final ctrl = container.read(appControllerProvider.notifier);
      ctrl.markMechanicTipSeen(QuestionMechanic.reverseOrder.name);
      st = container.read(appControllerProvider);
      expect(
        st.seenMechanicTips,
        contains(QuestionMechanic.reverseOrder.name),
      );

      ctrl.skipAllMechanicTips();
      st = container.read(appControllerProvider);
      expect(st.seenMechanicTips.length, QuestionMechanic.values.length);

      ctrl.resetMechanicTips();
      st = container.read(appControllerProvider);
      expect(st.seenMechanicTips, isEmpty);
    });
  });
}
