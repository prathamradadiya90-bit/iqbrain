import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/backend/knowiq_backend_service.dart';
import 'package:knowiq_app/core/widgets/know_brand_widgets.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/cognitive_engine/data/banks/crystallized_bank.dart';
import 'package:knowiq_app/features/cognitive_engine/data/hybrid_bank_generator.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/cognitive_field.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/elo_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/irt_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/procedural_generators.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/question_item.dart';
import 'package:knowiq_app/features/gamification/domain/reward_engine.dart';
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

    test('5-tier hybrid bank supplies 500+ items per field (4,500+ total) and supports 7-18 question workouts', () {
      final repo = ItemRepository();
      expect(repo.totalHybridCount, greaterThanOrEqualTo(4500));
      for (final f in CognitiveField.values) {
        expect(repo.totalHybridForField(f), greaterThanOrEqualTo(500),
            reason: '${f.name} hybrid count');
      }
      final shortSession = repo.buildDailyWorkout(
        todayFields: [CognitiveField.fluidReasoning, CognitiveField.quantitativeReasoning],
        fieldTiers: const {
          CognitiveField.fluidReasoning: 1,
          CognitiveField.quantitativeReasoning: 1,
        },
        exposureHistory: const {},
        now: DateTime(2026, 12, 5),
        sessionSeed: 101,
        targetCount: 7,
      );
      expect(shortSession.length, 7);

      final deepSession = repo.buildDailyWorkout(
        todayFields: [CognitiveField.fluidReasoning, CognitiveField.logicalAbstract],
        fieldTiers: const {
          CognitiveField.fluidReasoning: 3,
          CognitiveField.logicalAbstract: 3,
        },
        exposureHistory: const {},
        now: DateTime(2026, 12, 5),
        sessionSeed: 202,
        targetCount: 16,
      );
      expect(deepSession.length, 16);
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

    test('baseline and non-path sessions do not falsely advance sessionsCompleted; LTR hybrid items are self-contained',
        () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final ctrl = container.read(appControllerProvider.notifier);

      const obs = {
        CognitiveField.fluidReasoning: [
          ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: true),
        ],
      };

      // Starter Check (isBaseline: true) must set hasCompletedBaseline without advancing Task 1.
      ctrl.recordSessionCompletion(
        isBaseline: true,
        resultsByField: obs,
        missedItems: const [],
      );
      expect(container.read(appControllerProvider).hasCompletedBaseline, isTrue);
      expect(container.read(appControllerProvider).sessionsCompleted, 0);

      // Replay / drill (advancesPath: false) must not advance the main map.
      ctrl.recordSessionCompletion(
        isBaseline: false,
        advancesPath: false,
        resultsByField: obs,
        missedItems: const [],
      );
      expect(container.read(appControllerProvider).sessionsCompleted, 0);

      // Frontier path completion (advancesPath: true) advances sessionsCompleted.
      ctrl.recordSessionCompletion(
        isBaseline: false,
        advancesPath: true,
        resultsByField: obs,
        missedItems: const [],
      );
      expect(container.read(appControllerProvider).sessionsCompleted, 1);

      // Hybrid Long-Term Retrieval items must never emit standalone recall-only items without anchor/flash.
      final ltrHybrid = HybridBankGenerator.forField(CognitiveField.longTermRetrieval);
      expect(ltrHybrid.length, HybridBankGenerator.hybridPerField);
      for (final item in ltrHybrid) {
        expect(item.itemId.contains('_rec_'), isFalse);
        expect(item.prompt.startsWith('Delayed Recall:'), isFalse);
      }
      container.dispose();
    });

    test('Daily Quests & Mystery Chest, Chapter Frames, and Friend Mini-Duels work and persist',
        () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final ctrl = container.read(appControllerProvider.notifier);

      const passObs = {
        CognitiveField.fluidReasoning: [
          ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: true),
          ObservedResponse(irtA: 1.2, irtB: 0.2, isCorrect: true),
        ],
      };

      // Initially 0 quests complete
      expect(container.read(appControllerProvider).allDailyQuestsDone, isFalse);
      expect(ctrl.claimDailyQuestChest(), isNull);

      // Lose 1 heart first so chest heart refill is observable
      ctrl.loseHeartOnMistake();
      expect(container.read(appControllerProvider).tryEconomy.heartsRemaining, 4);

      // Complete sessions + sound + daily mystery + active quest events via centralized bus
      ctrl.recordSessionCompletion(
        isBaseline: false,
        resultsByField: passObs,
        missedItems: const [],
      );
      ctrl.recordSessionCompletion(
        isBaseline: false,
        resultsByField: passObs,
        missedItems: const [],
      );
      ctrl.recordSessionCompletion(
        isBaseline: false,
        countsAsTry: false,
        isSoundChallenge: true,
        advancesPath: false,
        resultsByField: passObs,
        missedItems: const [],
      );
      final activeQuests = container.read(appControllerProvider).effectiveDailyQuests;
      for (var i = 0; i < activeQuests.length; i++) {
        final q = activeQuests[i];
        if (!q.done) {
          ctrl.dispatchEngagementEvent(
            EngagementEvent(
              eventId: 'test_complete_${q.template.id}_$i',
              type: q.template.triggerEvent,
              puzzleFamily: q.template.puzzleFamily,
              value: q.template.target,
              timestamp: DateTime.now(),
            ),
          );
        }
      }

      final beforeChest = container.read(appControllerProvider);
      expect(beforeChest.allDailyQuestsDone, isTrue);
      expect(beforeChest.canClaimDailyChest, isTrue);
      final xpBefore = beforeChest.totalXp;

      final reward = ctrl.claimDailyQuestChest();
      expect(reward, isNotNull);
      expect(reward!.bonusXp, 50);
      expect(reward.bonusHearts, 1);
      expect(reward.bonusFreezes, 1);
      expect(reward.bonusHints, 2);

      // Duplicate claim attempt on same day is blocked
      expect(ctrl.claimDailyQuestChest(), isNull);

      final afterChest = container.read(appControllerProvider);
      expect(afterChest.dailyChestClaimed, isTrue);
      expect(afterChest.canClaimDailyChest, isFalse);
      expect(afterChest.totalXp, xpBefore + 50);
      expect(afterChest.tryEconomy.heartsRemaining, 5);
      expect(afterChest.streakFreezes, 2);

      // Chapter Avatar Frames (10 frames): frame 0 unlocked, frame 2 locked at Ch.1 / streak 1
      expect(KnowAvatarConfig.frameSpecs.length, 10);
      expect(afterChest.isFrameUnlocked(0), isTrue);
      expect(ctrl.selectAvatarFrame(0), isTrue);
      expect(ctrl.selectAvatarFrame(5), isFalse);

      // Duel code roundtrip & duel history
      final code = AppController.buildDuelCode(seed: 4829, myScore: 6);
      final parsed = AppController.parseDuelCode(code);
      expect(parsed, isNotNull);
      expect(parsed!.targetScore, 6);

      ctrl.recordFriendDuelResult(
        opponentName: 'Aman',
        seed: parsed.seed,
        myScore: 7,
        friendScore: parsed.targetScore,
      );
      expect(container.read(appControllerProvider).friendDuels.length, 1);
      expect(container.read(appControllerProvider).friendDuels.first.isWin, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      container.dispose();
    });

    test('HybridBankGenerator has no orphan memory anchors or colliding Mega base IDs', () {
      final ltr = HybridBankGenerator.forField(CognitiveField.longTermRetrieval);
      expect(
        ltr.where((q) => q.itemId.startsWith('gen_ltr_enc_')),
        isEmpty,
        reason: 'Standalone HybridBankGenerator pool must not emit orphan anchors',
      );
      final m1 = ProceduralGenerators.generateMegaComplexChallenge(
        complexityLevel: 1,
        seed: 101,
      );
      final m2 = ProceduralGenerators.generateMegaComplexChallenge(
        complexityLevel: 2,
        seed: 205,
      );
      expect(m1.parentBaseId, isNot(m2.parentBaseId));
    });

    test('buildDailyWorkout separates Mega challenges and EloEngine evaluates open-answer first item', () {
      final repo = ItemRepository();
      final workout = repo.buildDailyWorkout(
        todayFields: [CognitiveField.quantitativeReasoning, CognitiveField.fluidReasoning],
        fieldTiers: const {},
        exposureHistory: const {},
        now: DateTime(2026, 12, 9),
        sessionSeed: 777,
        sessionsCompleted: 8,
        targetCount: 10,
      );
      for (var i = 1; i < workout.length; i++) {
        final prevMega = workout[i - 1].generatorName == 'mega_complex';
        final curMega = workout[i].generatorName == 'mega_complex';
        expect(prevMega && curMega, isFalse);
      }

      const openFirst = QuestionItem(
        itemId: 'open_1',
        parentBaseId: 'open_1',
        field: CognitiveField.longTermRetrieval,
        mechanic: QuestionMechanic.wordFluencyTyping,
        difficultyTier: 2,
        eloRating: 1180.0,
        irtA: 1.2,
        irtB: 0.0,
        prompt: 'Type a fruit:',
        options: [QuestionOption(id: 'A', label: 'Apple')],
        correctId: 'A',
        hint: 'Common fruit.',
        explanation: 'Apple fits.',
      );
      const userState = FieldEloState(rating: 1150.0);
      final openTarget = EloEngine.targetItemRating(
        userRating: userState.rating,
        isFourOption: false,
      );
      expect(openTarget, lessThan(1150.0));
      final picked = EloEngine.pickBestMatch(
        candidates: const [openFirst],
        userState: userState,
      );
      expect(picked.itemId, 'open_1');
    });

    test('PausedWorkoutSnapshot preserves advancesPath through JSON round-trip', () {
      final repo = ItemRepository();
      final items = repo.getItemsForField(
        field: CognitiveField.fluidReasoning,
        targetTier: 1,
        sessionSeed: 12,
        count: 2,
      );
      final trainSnap = PausedWorkoutSnapshot(
        title: 'Train Round',
        questionIndex: 1,
        items: items,
        advancesPath: false,
      );
      final restored = PausedWorkoutSnapshot.fromJson(trainSnap.toJson());
      expect(restored.advancesPath, isFalse);
      final pathSnap = PausedWorkoutSnapshot(
        title: 'Path Round',
        questionIndex: 1,
        items: items,
        advancesPath: true,
      );
      expect(PausedWorkoutSnapshot.fromJson(pathSnap.toJson()).advancesPath, isTrue);
    });

    test('Static BankEntry canonicalizes parentBaseId across repeated items & sorts due mistakes first', () {
      final a = crystallizedBank
          .firstWhere((e) => e.id == 'cry_t1_043')
          .toQuestionItem();
      final b = crystallizedBank
          .firstWhere((e) => e.id == 'cry_t2_027')
          .toQuestionItem();
      expect(a.itemId, isNot(b.itemId));
      expect(a.prompt, equals(b.prompt));
      expect(a.parentBaseId, equals(b.parentBaseId));

      final now = DateTime(2026, 12, 10, 9, 0);
      final futureItem = crystallizedBank.first.toQuestionItem();
      final dueItem = crystallizedBank.last.toQuestionItem();
      final st = AppState(
        mistakesQueue: [
          MistakeRecord(item: futureItem, nextDue: now.add(const Duration(days: 3)), stage: 2),
          MistakeRecord(item: dueItem, nextDue: now.subtract(const Duration(hours: 2)), stage: 1),
        ],
      );
      expect(st.dueMistakesCount(now), 1);
      expect(st.sortedMistakesByDue(now).first.item.itemId, dueItem.itemId);
    });
  });
}
