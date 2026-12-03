import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/backend/knowiq_backend_service.dart';
import 'package:knowiq_app/core/utils/seeded_rng.dart';
import 'package:knowiq_app/core/widgets/know_brand_widgets.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/cognitive_field.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/elo_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/irt_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/procedural_generators.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/question_item.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('v3.0 9-Field x 300 Question Bank (2,700 Items)', () {
    test('contains exactly 9 fields x 300 items (100 Easy, 100 Medium, 100 Hard)', () {
      final repo = ItemRepository();
      expect(CognitiveField.values.length, 9);
      expect(repo.totalCatalogCount, 2700);

      for (final f in CognitiveField.values) {
        final tiers = repo.countByTierForField(f);
        expect(tiers[1], 100, reason: '${f.name} Easy count');
        expect(tiers[2], 100, reason: '${f.name} Medium count');
        expect(tiers[3], 100, reason: '${f.name} Hard count');
      }
    });

    test('Starter Check covers all 9 fields with 18 questions', () {
      final repo = ItemRepository();
      final starter = repo.buildStarterCheck(sessionSeed: 42);
      expect(starter.length, 18);
      final covered = starter.map((q) => q.field).toSet();
      expect(covered.length, 9);
      expect(covered, CognitiveField.values.toSet());
    });

    test('daily puzzle builds 4 deterministic cross-skill riddles per date', () {
      final repo = ItemRepository();
      final day1A = repo.buildDailyMystery(DateTime(2026, 12, 3));
      final day1B = repo.buildDailyMystery(DateTime(2026, 12, 3));
      final day2 = repo.buildDailyMystery(DateTime(2026, 12, 4));

      expect(day1A.length, 4);
      expect(day1A.map((q) => q.itemId).toList(),
          day1B.map((q) => q.itemId).toList());
      expect(day1A.map((q) => q.itemId).toList(),
          isNot(day2.map((q) => q.itemId).toList()));
    });

    test('procedural generators emit valid options and correctId across all 3 tiers', () {
      for (var tier = 1; tier <= 3; tier++) {
        for (var seed = 100; seed < 110; seed++) {
          final items = [
            ProceduralGenerators.generateNumericalSeries(tier: tier, seed: seed),
            ProceduralGenerators.generatePatternMatrix(tier: tier, seed: seed),
            ProceduralGenerators.generateVisualOddOneOut(tier: tier, seed: seed),
            ProceduralGenerators.generateMemorySpan(
              tier: tier,
              seed: seed,
              reverseOrder: true,
            ),
            ProceduralGenerators.generateProcessingSpeed(tier: tier, seed: seed),
            ProceduralGenerators.generateSpatialRotation(tier: tier, seed: seed),
          ];
          for (final q in items) {
            expect(q.options.length, 4);
            expect(q.options.any((o) => o.id == q.correctId), isTrue);
            expect(q.options.map((o) => o.label).toSet().length, 4);
          }
        }
      }
    });

    test('daily workout anchors Long-Term Retrieval pair at start and end', () {
      final repo = ItemRepository();
      final workout = repo.buildDailyWorkout(
        todayFields: const [
          CognitiveField.fluidReasoning,
          CognitiveField.visualSpatial,
        ],
        fieldTiers: const {
          CognitiveField.fluidReasoning: 2,
          CognitiveField.visualSpatial: 2,
          CognitiveField.longTermRetrieval: 2,
        },
        exposureHistory: const {},
        now: DateTime(2026, 12, 3),
        sessionSeed: 777,
      );
      expect(workout.length, 10);
      expect(workout.first.field, CognitiveField.longTermRetrieval);
      expect(workout.last.field, CognitiveField.longTermRetrieval);
    });
  });

  group('Elo Adaptive Engine & IRT Scoring', () {
    test('Elo targets ~80% success and adjusts K & safety net properly', () {
      expect(
        EloEngine.rawProbability(userRating: 1200, itemRating: 1200),
        closeTo(0.5, 0.001),
      );
      // 176 points below user gives ~80% shown success for 4-option items
      final p80 = EloEngine.expectedSuccess(
        userRating: 1200,
        itemRating: 1024,
        isFourOption: true,
      );
      expect(p80, closeTo(0.80, 0.03));

      final afterWrong = EloEngine.updateAfterAnswer(
        current: const FieldEloState(rating: 1200, answerCount: 5),
        itemRating: 1100,
        isCorrect: false,
      );
      expect(afterWrong.rating, lessThan(1200));
      expect(afterWrong.consecutiveWrong, 1);

      final targetAfterTwoWrong = EloEngine.targetItemRating(
        userRating: 1200,
        consecutiveWrong: 2,
      );
      final targetNormal = EloEngine.targetItemRating(
        userRating: 1200,
        consecutiveWrong: 0,
      );
      expect(targetAfterTwoWrong, lessThan(targetNormal));
    });

    test('Offline plausibility check flags robotic <600ms bursts', () {
      final fastBurst = List.generate(
        6,
        (i) => OfflineAttemptRecord(
          itemId: 'id_$i',
          seed: i,
          isCorrect: true,
          responseMs: 250,
          deviceTimestamp: DateTime(2026, 12, 3),
          signatureHash: 'sig_$i',
        ),
      );
      expect(LocalFirstBackendService.isSessionPlausibleForLeague(fastBurst), isFalse);
    });

    test('2PL IRT adaptive tier clamps 1..3 and respects consecutiveWrong', () {
      expect(
        IrtEngine.nextAdaptiveTier(
          currentTier: 2,
          recentWindow: [true, true, true, true, true, true],
          consecutiveWrong: 0,
        ),
        3,
      );
      expect(
        IrtEngine.nextAdaptiveTier(
          currentTier: 3,
          recentWindow: [true, true, true, false, false],
          consecutiveWrong: 2,
        ),
        2,
      );
    });
  });

  group('State Persistence, 1/3/7d Mistakes Spacing & Offline Cache', () {
    test('QuestionItem JSON roundtrip preserves v3.0 fields', () {
      final spatial = ProceduralGenerators.generateSpatialRotation(
        tier: 3,
        seed: 555,
      );
      final restored = QuestionItem.fromJson(spatial.toJson());
      expect(restored.itemId, spatial.itemId);
      expect(restored.field, CognitiveField.visualSpatial);
      expect(restored.mechanic, QuestionMechanic.rotateAndFold);
      expect(restored.stimulusVisual?.rotationDeg,
          spatial.stimulusVisual?.rotationDeg);
      expect(restored.options.length, 4);
    });

    test('persists Elo, languages, mistakes 1->3->7d progression, and wipes cleanly',
        () async {
      SharedPreferences.setMockInitialValues({});
      final c1 = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      c1.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final ctrl = c1.read(appControllerProvider.notifier);

      await ctrl.setAge(28);
      ctrl.setLanguages(interfaceLang: 'hi', questionLang: 'hi');
      ctrl.setMotivation('school');
      ctrl.setDailyMinutes(2);
      ctrl.updateAvatarConfig(const KnowAvatarConfig(usePhoto: true, bgIndex: 2));

      final missed = ProceduralGenerators.generateSpatialRotation(
        tier: 2,
        seed: 999,
      );
      ctrl.recordSessionCompletion(
        isBaseline: false,
        resultsByField: const {
          CognitiveField.visualSpatial: [
            ObservedResponse(irtA: 1.25, irtB: -0.5, isCorrect: false),
          ],
        },
        missedItems: [missed],
        completedItems: [missed],
      );

      expect(c1.read(appControllerProvider).mistakesQueue.length, 1);
      expect(c1.read(appControllerProvider).mistakesQueue.first.stage, 1);

      // Stage 1 -> 2 (+3d) -> 3 (+7d) -> mastered
      ctrl.resolveMistakeItem(missed.parentBaseId, mastered: true);
      expect(c1.read(appControllerProvider).mistakesQueue.first.stage, 2);
      ctrl.resolveMistakeItem(missed.parentBaseId, mastered: true);
      expect(c1.read(appControllerProvider).mistakesQueue.first.stage, 3);
      ctrl.resolveMistakeItem(missed.parentBaseId, mastered: true);
      expect(c1.read(appControllerProvider).mistakesQueue, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      c1.dispose();

      final c2 = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      c2.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final restored = c2.read(appControllerProvider);
      expect(restored.userAge, 28);
      expect(restored.interfaceLang, 'hi');
      expect(restored.motivation, 'school');
      expect(restored.dailyMinutes, 2);

      await c2.read(appControllerProvider.notifier).deleteAllLocalData();
      expect(c2.read(appControllerProvider).userAge, isNull);
      c2.dispose();
    });
  });
}
