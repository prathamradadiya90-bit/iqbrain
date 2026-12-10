import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:knowiq_app/core/constants/brand_tokens.dart';
import 'package:knowiq_app/core/l10n/app_strings.dart';
import 'package:knowiq_app/core/theme/app_theme.dart';
import 'package:knowiq_app/core/utils/seeded_rng.dart';
import 'package:knowiq_app/core/utils/sound_fx_service.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/coach_and_more/domain/ai_coach_engine.dart';
import 'package:knowiq_app/features/coach_and_more/presentation/extra_screens.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/cognitive_field.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/curriculum_catalog.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/irt_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/procedural_generators.dart';
import 'package:knowiq_app/features/friends/presentation/duel_comparison_screen.dart';
import 'package:knowiq_app/features/growth/presentation/growth_screen.dart';
import 'package:knowiq_app/features/home/presentation/home_screen.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:knowiq_app/features/onboarding/presentation/age_gate_screen.dart';
import 'package:knowiq_app/features/profile/presentation/profile_screen.dart';
import 'package:knowiq_app/features/puzzles/domain/tactile_puzzle_engine.dart';
import 'package:knowiq_app/features/session/presentation/question_canvas_screen.dart';
import 'package:knowiq_app/features/session/presentation/sound_test_screen.dart';
import 'package:knowiq_app/features/train/presentation/train_screen.dart';
import 'package:knowiq_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _hostScreen(
  Widget child, {
  double textScale = 1.0,
  bool dark = false,
}) {
  GoogleFonts.config.allowRuntimeFetching = false;
  return ProviderScope(
    overrides: [
      adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
    ],
    child: MaterialApp(
      theme: AppTheme.build(
        brightness: dark ? Brightness.dark : Brightness.light,
        comfortMode: false,
      ),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: inner!,
      ),
      home: (child is QuestionCanvasScreen || child is PremiumPlansScreen)
          ? child
          : Scaffold(body: child),
    ),
  );
}

void main() {
  group('Data Integrity, Corrupt JSON & Storage Boundaries', () {
    test('corrupt/truncated JSON and unexpected nulls do not crash hydration', () async {
      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': '{bad json truncated',
      });
      final container1 = ProviderContainer(
        overrides: [adGatewayProvider.overrideWithValue(const SimulatedAdGateway())],
      );
      addTearDown(container1.dispose);
      container1.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(container1.read(appControllerProvider).isHydrated, isTrue);

      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': jsonEncode({
          'userName': null,
          'userAge': null,
          'totalXp': null,
          'interests': ['NonExistentTagXYZ'],
          'fieldTiers': {'999': 99},
        }),
      });
      final container2 = ProviderContainer(
        overrides: [adGatewayProvider.overrideWithValue(const SimulatedAdGateway())],
      );
      addTearDown(container2.dispose);
      container2.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final st = container2.read(appControllerProvider);
      expect(st.isHydrated, isTrue);
      // Verify recommendedField never throws UnsupportedError on unmatched tags!
      expect(CognitiveField.values, contains(st.recommendedField));
    });

    test('recommendedField works safely when interests list is completely empty', () {
      const st = AppState(interests: []);
      expect(CognitiveField.values, contains(st.recommendedField));
    });

    test('deleteAllLocalData clears persisted keys cleanly', () async {
      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': jsonEncode({'userName': 'Sam', 'totalXp': 120}),
        'streak_days': 4,
        'done_today': true,
      });
      final container = ProviderContainer(
        overrides: [adGatewayProvider.overrideWithValue(const SimulatedAdGateway())],
      );
      addTearDown(container.dispose);
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await container.read(appControllerProvider.notifier).deleteAllLocalData();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('knowiq_profile_v2'), isNull);
      expect(container.read(appControllerProvider).totalXp, 0);
    });
  });

  group('Date, Time, Rollover & Leap-Year Tests', () {
    test('handles midnight, month-end, year-end, and Feb 29 leap-day rollovers cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [adGatewayProvider.overrideWithValue(const SimulatedAdGateway())],
      );
      addTearDown(container.dispose);
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final ctrl = container.read(appControllerProvider.notifier);

      const sampleObs = {
        CognitiveField.fluidReasoning: [
          ObservedResponse(irtA: 1.2, irtB: -0.5, isCorrect: true),
        ],
      };

      final dec31 = DateTime(2026, 12, 31, 23, 55);
      ctrl.recordSessionCompletion(
        isBaseline: false,
        countsAsTry: true,
        resultsByField: sampleObs,
        missedItems: const [],
        nowOverride: dec31,
      );
      expect(container.read(appControllerProvider).streakDays, 1);

      final jan1 = DateTime(2027, 1, 1, 0, 5);
      ctrl.recordSessionCompletion(
        isBaseline: false,
        countsAsTry: true,
        resultsByField: sampleObs,
        missedItems: const [],
        nowOverride: jan1,
      );
      expect(container.read(appControllerProvider).sessionsCompleted, 2);

      // Leap year transition (2028-02-29 -> 2028-03-01)
      final feb29 = DateTime(2028, 2, 29, 12, 0);
      final mar1 = DateTime(2028, 3, 1, 12, 0);
      ctrl.recordSessionCompletion(
        isBaseline: false,
        countsAsTry: true,
        resultsByField: sampleObs,
        missedItems: const [],
        nowOverride: feb29,
      );
      ctrl.recordSessionCompletion(
        isBaseline: false,
        countsAsTry: true,
        resultsByField: sampleObs,
        missedItems: const [],
        nowOverride: mar1,
      );
      expect(container.read(appControllerProvider).sessionsCompleted, 4);
    });
  });

  group('Policy Claims, Free Plan Honesty & Real Progress Metrics', () {
    test('BrandTokens carries honest non-clinical framing without IQ-rise promises', () {
      expect(BrandTokens.tagline.toLowerCase(), isNot(contains('watch your iq rise')));
      expect(BrandTokens.clinicalDisclaimer.toLowerCase(), contains('not a clinical assessment'));
      expect(BrandTokens.clinicalDisclaimer.toLowerCase(), contains('cognitive practice'));
    });

    testWidgets('PremiumPlansScreen shows Free Practice Plan honestly with no fake price or demo toggle',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_hostScreen(const PremiumPlansScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Free Practice Plan'), findsOneWidget);
      expect(find.textContaining('4.16'), findsNothing);
      expect(find.textContaining('Activate KnowIQ? Plus'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('GrowthScreen shows zero fabricated gain percentages when 0 sessions completed',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_hostScreen(const GrowthScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('momentum'), findsNothing);
      expect(find.textContaining('+18.0%'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('—'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('—'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AgeGateScreen has no adult-bypass account button and StartingPointResultScreen shows disclaimer',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_hostScreen(const AgeGateScreen()));
      await tester.pumpAndSettle();

      expect(find.text('GET STARTED'), findsOneWidget);
      expect(find.text('I ALREADY HAVE AN ACCOUNT'), findsNothing);
      expect(tester.takeException(), isNull);

      // Unknown / under-13 hides numeric Practice Index and shows qualitative label
      await tester.pumpWidget(
        _hostScreen(StartingPointResultScreen(onStartFirstTask: () {})),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('CALCULATED IQ NUMBER'), findsNothing);
      expect(find.textContaining('PRACTICE INDEX (BETA)'), findsNothing);
      expect(find.text('PRACTICE PROFILE READY'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(BrandTokens.clinicalDisclaimer),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(BrandTokens.clinicalDisclaimer), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Adult (18+) displays PRACTICE INDEX (BETA) with clinical disclaimer
      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': jsonEncode({
          'userAge': 25,
          'hasCompletedBaseline': true,
        }),
      });
      await tester.pumpWidget(
        KeyedSubtree(
          key: const ValueKey('adult_starting_point_result'),
          child: _hostScreen(StartingPointResultScreen(onStartFirstTask: () {})),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('CALCULATED IQ NUMBER'), findsNothing);
      expect(find.textContaining('PRACTICE INDEX (BETA)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(BrandTokens.clinicalDisclaimer),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(BrandTokens.clinicalDisclaimer), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HelpDeskScreen reflects local-first feedback and no fake subscriptions',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_hostScreen(const HelpDeskScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Ad or Subscription Help'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Save Feedback Note'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Save Feedback Note'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Responsive Viewport Matrix & 200% Text Scaling', () {
    const viewports = <Size>[
      Size(320, 568),
      Size(360, 640),
      Size(360, 800),
      Size(393, 852),
      Size(412, 915),
      Size(768, 1024),
    ];

    for (final size in viewports) {
      testWidgets('Screens render without overflow at ${size.width.toInt()}x${size.height.toInt()} & 2.0x textScale',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        SharedPreferences.setMockInitialValues({});

        await tester.pumpWidget(_hostScreen(const ProfileScreen(), textScale: 2.0, dark: true));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.textContaining('v1.0.0+2'),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.textContaining('v1.0.0+2'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(_hostScreen(const TrainScreen(), textScale: 2.0));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final sample = ProceduralGenerators.generatePatternMatrix(tier: 1, seed: 88);
        await tester.pumpWidget(
          _hostScreen(
            QuestionCanvasScreen(
              items: [sample],
              isBaseline: false,
              countsAsTry: false,
              sessionTitle: 'Responsive Check',
              untimed: true,
            ),
            textScale: 1.5,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('CHECK'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Seeded Monkey Randomized Interaction Stress Test', () {
    testWidgets('survives 60 rapid seeded random navigation, toggle, and dialog interactions cleanly',
        (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      });
      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': jsonEncode({
          'userName': 'QAUser',
          'userAge': 26,
          'hasCompletedBaseline': true,
          'sessionsCompleted': 2,
          'totalXp': 90,
        }),
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [adGatewayProvider.overrideWithValue(const SimulatedAdGateway())],
          child: const KnowIQApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      final rng = SeededRng(20261206);
      const tabLabels = ['Home', 'Growth', 'Friends', 'Me'];

      for (var step = 0; step < 60; step++) {
        final action = rng.nextInt(4);
        if (action <= 2) {
          final tab = tabLabels[rng.nextInt(tabLabels.length)];
          final finder = find.text(tab);
          if (finder.evaluate().isNotEmpty) {
            await tester.tap(finder.first, warnIfMissed: false);
            await tester.pump(const Duration(milliseconds: 40));
          }
        } else {
          // Dismiss any open dialog/sheet safely if present.
          await tester.binding.handlePopRoute();
          await tester.pump(const Duration(milliseconds: 40));
        }
      }

      expect(tester.takeException(), isNull);
    });
  });

  group('Android Native SoundFxService Channel', () {
    test('dispatches tap, chime, tone sequence, and celebration on Android and respects soundEnabled=false',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final calls = <MethodCall>[];
      const channel = MethodChannel('com.knowiq.knowiq_app/sound_fx');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      await SoundFxService.tapSelection(soundEnabled: true);
      await SoundFxService.playAnswerFeedback(isCorrect: true, soundEnabled: true);
      await SoundFxService.playToneSequence(const [1, 3, 4], soundEnabled: true);
      await SoundFxService.playCelebration(soundEnabled: true);
      expect(
        calls.map((c) => c.method).toList(),
        ['playTap', 'playChime', 'playToneSequence', 'playCelebration'],
      );

      calls.clear();
      await SoundFxService.tapSelection(soundEnabled: false);
      await SoundFxService.playAnswerFeedback(isCorrect: false, soundEnabled: false);
      await SoundFxService.playToneSequence(const [1, 2], soundEnabled: false);
      await SoundFxService.playCelebration(soundEnabled: false);
      expect(calls, isEmpty);
    });
  });

  group('Home Path Node Clean Labels', () {
    testWidgets('path nodes display task index and name without question-count suffix',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_hostScreen(const HomeScreen()));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.scrollUntilVisible(
        find.text('1 · Word Spark'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('1 · Word Spark'), findsOneWidget);
      expect(find.textContaining('· 7Q'), findsNothing);
      expect(find.textContaining('· 8Q'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    test('spatial rotation generator emits localized Hindi turn labels', () {
      for (var s = 1; s <= 12; s++) {
        final item = ProceduralGenerators.generateSpatialRotation(tier: 3, seed: s);
        expect(item.promptHi, isNotNull);
        expect(item.explanationHi, isNotNull);
        expect(item.promptHi!.toLowerCase(), isNot(contains('clockwise')));
        expect(item.explanationHi!.toLowerCase(), isNot(contains('clockwise')));
        expect(item.promptHi!.toLowerCase(), isNot(contains('half-turn')));
      }
    });

    testWidgets('DuelComparisonScreen guards totalQuestions <= 0 without crash',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final duel = FriendDuelRecord(
        id: 'd_zero',
        opponentName: 'Aman',
        seed: 4829,
        myScore: 0,
        friendScore: 0,
        totalQuestions: 0,
        createdIso: '2026-12-07T00:00:00.000Z',
      );
      await tester.pumpWidget(
        _hostScreen(DuelComparisonScreen(duel: duel, onRematch: () {})),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('0/0 (0%)'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('SoundTestScreen handles rapid play taps cleanly', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_hostScreen(const SoundTestScreen()));
      await tester.pump(const Duration(milliseconds: 50));
      final playButton = find.byType(FilledButton).first;
      await tester.tap(playButton);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(playButton);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(tester.takeException(), isNull);
    });

    test('AiCoachEngine safely handles oversized integers and huge math results', () {
      final seqReply = AiCoachEngine.generateReply(
        prompt: '99999999999999999999999999, 1, 2',
        userName: 'Tester',
        iqScore: 105,
        iqLevel: 3,
        xp: 120,
        streakDays: 2,
        heartsRemaining: 5,
        weakestField: CognitiveField.fluidReasoning,
      );
      expect(seqReply.reply, isNotEmpty);

      final mathReply = AiCoachEngine.generateReply(
        prompt: '999999999999 * 999999999999',
        userName: 'Tester',
        iqScore: 105,
        iqLevel: 3,
        xp: 120,
        streakDays: 2,
        heartsRemaining: 5,
        weakestField: CognitiveField.fluidReasoning,
      );
      expect(mathReply.reply, isNotEmpty);
    });

    test('All 8 ProceduralGenerators produce valid unique options across tiers 1-5', () {
      for (var tier = 1; tier <= 5; tier++) {
        for (var seed = 1; seed <= 25; seed++) {
          final items = [
            ProceduralGenerators.generateNumericalSeries(tier: tier, seed: seed),
            ProceduralGenerators.generatePatternMatrix(tier: tier, seed: seed),
            ProceduralGenerators.generateVisualOddOneOut(tier: tier, seed: seed),
            ProceduralGenerators.generateMemorySpan(
              tier: tier,
              seed: seed,
              reverseOrder: seed.isEven,
            ),
            ProceduralGenerators.generateProcessingSpeed(tier: tier, seed: seed),
            ProceduralGenerators.generateSymbolHunt(tier: tier, seed: seed),
            ProceduralGenerators.generateSpatialRotation(tier: tier, seed: seed),
            ProceduralGenerators.generateMegaComplexChallenge(
              complexityLevel: tier,
              seed: seed,
            ),
          ];
          for (final item in items) {
            expect(item.prompt.trim(), isNotEmpty, reason: '${item.itemId} empty prompt');
            expect(item.explanation.trim(), isNotEmpty,
                reason: '${item.itemId} empty explanation');
            expect(item.options, isNotEmpty, reason: '${item.itemId} empty options');
            expect(
              item.options.any((o) => o.id == item.correctId),
              isTrue,
              reason: '${item.itemId} missing correctId ${item.correctId}',
            );
            expect(
              item.options.map((o) => o.id).toSet().length,
              item.options.length,
              reason: '${item.itemId} duplicate option IDs',
            );
            if (item.options.every((o) => o.visual == null)) {
              expect(
                item.options.map((o) => o.label).toSet().length,
                item.options.length,
                reason: '${item.itemId} duplicate labels: ${item.options.map((o) => o.label).toList()}',
              );
            }
          }
        }
      }
    });

    test('Play policy Chapter 5 names stay non-clinical & Daily Quests translates', () {
      final ch5 = CurriculumCatalog.chapterAt(5);
      expect(ch5.title, isNot(contains('Med')));
      expect(ch5.title, isNot(contains('Clinical')));
      expect(ch5.eraLabel, isNot(contains('Clinical')));
      for (final unit in ch5.unitNames) {
        expect(unit, isNot(contains('Pharmacy')));
        expect(unit, isNot(contains('Surgical')));
        expect(unit, isNot(contains('Ward')));
      }
      expect(AppStrings.tr('es', 'Daily Quests'), isNot('Daily Quests'));
      expect(AppStrings.tr('hi', 'Daily Quests'), isNot('Daily Quests'));
    });

    test('setLanguages keeps native name for non-Hindi languages & streak freeze breaks over missed days', () async {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      final twoDaysIso =
          '${twoDaysAgo.year.toString().padLeft(4, '0')}-${twoDaysAgo.month.toString().padLeft(2, '0')}-${twoDaysAgo.day.toString().padLeft(2, '0')}';
      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': jsonEncode({
          'userAge': 26,
          'hasCompletedBaseline': true,
          'streakDays': 5,
          'streakFreezes': 1,
          'sessionsCompleted': 3,
          'lastSessionDate': twoDaysIso,
          'lastCompletionDate': twoDaysIso,
        }),
      });
      final container = ProviderContainer(
        overrides: [
          adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
        ],
      );
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final hydrated = container.read(appControllerProvider);
      expect(hydrated.streakDays, 5);
      expect(hydrated.streakFreezes, 0);

      final ctrl = container.read(appControllerProvider.notifier);
      ctrl.setLanguages(interfaceLang: 'es');
      expect(container.read(appControllerProvider).userLanguage, 'Español');
      container.dispose();
    });

    test('All TactilePuzzleFamily generators produce solvable specs across difficulties 1-3', () {
      for (final family in TactilePuzzleFamily.values) {
        for (var diff = 1; diff <= 3; diff++) {
          for (var seed = 1; seed <= 30; seed++) {
            final spec = TactilePuzzleGenerator.generate(
              family: family,
              difficulty: diff,
              seed: seed,
            );
            expect(spec.hint.trim(), isNotEmpty, reason: '${spec.puzzleId} empty hint');
            expect(spec.explanation.trim(), isNotEmpty,
                reason: '${spec.puzzleId} empty explanation');
            expect(
              TactilePuzzleValidator.isSolvable(spec),
              isTrue,
              reason: '${spec.puzzleId} (${family.name} diff=$diff seed=$seed) unsolvable',
            );
          }
        }
      }
    });

    test('ItemRepository serves valid items across all 9 CognitiveFields and tiers 1-3', () {
      final repo = ItemRepository();
      for (final field in CognitiveField.values) {
        for (var tier = 1; tier <= 3; tier++) {
          final items = repo.getItemsForField(
            field: field,
            targetTier: tier,
            sessionSeed: 100 + tier,
            count: 15,
          );
          expect(items, isNotEmpty, reason: '${field.name} tier=$tier returned empty');
          for (final item in items) {
            expect(item.prompt.trim(), isNotEmpty, reason: '${item.itemId} empty prompt');
            expect(item.explanation.trim(), isNotEmpty,
                reason: '${item.itemId} empty explanation');
            expect(item.options, isNotEmpty, reason: '${item.itemId} empty options');
            expect(
              item.options.any((o) => o.id == item.correctId),
              isTrue,
              reason: '${item.itemId} missing correctId ${item.correctId}',
            );
            expect(
              item.options.map((o) => o.id).toSet().length,
              item.options.length,
              reason: '${item.itemId} duplicate option IDs',
            );
          }
        }
      }
    });
  });
}
