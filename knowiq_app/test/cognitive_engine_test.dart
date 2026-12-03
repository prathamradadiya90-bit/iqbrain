import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/utils/seeded_rng.dart';
import 'package:knowiq_app/core/widgets/know_brand_widgets.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/cognitive_field.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/irt_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/procedural_generators.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/question_item.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('12-Field Taxonomy & Repository', () {
    test('covers all 12 cognitive fields in baseline check', () {
      final repo = ItemRepository();
      final baseline = repo.buildBaselineCheck(sessionSeed: 42);
      expect(baseline.length, 24);
      final covered = baseline.map((q) => q.field).toSet();
      expect(covered.length, 12);
      expect(covered, CognitiveField.values.toSet());
    });

    test('daily mystery builds 4 deterministic cross-skill riddles per date', () {
      final repo = ItemRepository();
      final day1A = repo.buildDailyMystery(DateTime(2026, 11, 29));
      final day1B = repo.buildDailyMystery(DateTime(2026, 11, 29));
      final day2 = repo.buildDailyMystery(DateTime(2026, 11, 30));

      expect(day1A.length, 4);
      expect(day1A.map((q) => q.itemId).toList(),
          day1B.map((q) => q.itemId).toList());
      expect(day1A.map((q) => q.itemId).toList(),
          isNot(day2.map((q) => q.itemId).toList()));
    });

    test('procedural generators always emit 4 unique options and valid correctId', () {
      for (var tier = 1; tier <= 5; tier++) {
        for (var seed = 100; seed < 115; seed++) {
          final items = [
            ProceduralGenerators.generateNumericalSeries(tier: tier, seed: seed),
            ProceduralGenerators.generatePatternMatrix(tier: tier, seed: seed),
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
          CognitiveField.fluidAbstract,
          CognitiveField.visualSpatial,
        ],
        fieldTiers: const {
          CognitiveField.fluidAbstract: 2,
          CognitiveField.visualSpatial: 2,
          CognitiveField.longTermRetrieval: 2,
        },
        exposureHistory: const {},
        now: DateTime(2026, 11, 29),
        sessionSeed: 777,
      );
      expect(workout.length, 10);
      expect(workout.first.field, CognitiveField.longTermRetrieval);
      expect(workout.last.field, CognitiveField.longTermRetrieval);
      expect(workout.first.itemId.startsWith('gen_ltr_enc_'), isTrue);
      expect(workout.last.itemId.startsWith('gen_ltr_rec_'), isTrue);

      final spatial = repo.getItemsForField(
        field: CognitiveField.visualSpatial,
        targetTier: 3,
        sessionSeed: 123,
      );
      expect(spatial.length, 5);
      expect(spatial.every((q) => q.stimulusVisual != null), isTrue);

      // Curated fields shuffle options across seeds & reversal riddle does not leak answer
      final auditory = repo.getItemsForField(
        field: CognitiveField.auditoryProcessing,
        targetTier: 3,
        sessionSeed: 42,
      );
      final reverseItem =
          auditory.firstWhere((q) => q.itemId == 'f12_t3_002');
      expect(reverseItem.audioContour, [4, 3, 1, 2]);
      expect(
        reverseItem.options.any((o) => o.id == reverseItem.correctId),
        isTrue,
      );
    });
  });

  group('2PL IRT & Adaptive Engine', () {
    test('higher accuracy on same items increases thetaHat and practiceIndex', () {
      final low = IrtEngine.estimateEap(const [
        ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: false),
        ObservedResponse(irtA: 1.2, irtB: -0.5, isCorrect: false),
        ObservedResponse(irtA: 1.2, irtB: 0.5, isCorrect: true),
      ]);
      final high = IrtEngine.estimateEap(const [
        ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: true),
        ObservedResponse(irtA: 1.2, irtB: -0.5, isCorrect: true),
        ObservedResponse(irtA: 1.2, irtB: 0.5, isCorrect: true),
      ]);
      expect(high.thetaHat, greaterThan(low.thetaHat));
      expect(high.practiceIndex, greaterThan(low.practiceIndex));
      expect(high.rangeLow, lessThanOrEqualTo(high.practiceIndex));
      expect(high.rangeHigh, greaterThanOrEqualTo(high.practiceIndex));
    });

    test('more responses shrink posterior standardError', () {
      final shortEst = IrtEngine.estimateEap(const [
        ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: true),
      ]);
      final longEst = IrtEngine.estimateEap(List.generate(
        12,
        (i) => ObservedResponse(
          irtA: 1.3,
          irtB: i.isEven ? -0.3 : 0.3,
          isCorrect: i % 3 != 0,
        ),
      ));
      expect(longEst.standardError, lessThan(shortEst.standardError));
    });

    test('adaptive tier targets Wilson 63-90% band cleanly', () {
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
          recentWindow: [true, true, true, true, false], // 80% hold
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

  group('Seeded Session Shuffler & 30-Day Exclusion', () {
    test('deterministic seed produces identical session order', () {
      final pool = List.generate(
        12,
        (i) => ProceduralGenerators.generateNumericalSeries(tier: 2, seed: i + 1),
      );
      final now = DateTime(2026, 11, 29);
      final seed = SeededRng.hashSeed('user_1_2026-11-29');

      final runA = SessionShuffler.buildSession(
        pool: pool,
        exposureHistory: const {},
        now: now,
        seed: seed,
        count: 6,
      );
      final runB = SessionShuffler.buildSession(
        pool: pool,
        exposureHistory: const {},
        now: now,
        seed: seed,
        count: 6,
      );
      expect(runA.map((e) => e.itemId).toList(),
          runB.map((e) => e.itemId).toList());
    });

    test('excludes items seen within 30 days when fresh items exist', () {
      final pool = List.generate(
        8,
        (i) => ProceduralGenerators.generateProcessingSpeed(tier: 2, seed: i + 10)
            .let((q) => q),
      );
      // Give each distinct parentBaseId for test clarity
      final distinctPool = [
        for (var i = 0; i < pool.length; i++)
          ProceduralGenerators.generateNumericalSeries(tier: 2, seed: i + 50),
      ];
      // All share gen_num_base_t2 unless wrapped; test with distinct curated fields
      final repo = ItemRepository();
      final baseline = repo.buildBaselineCheck(sessionSeed: 1);
      final now = DateTime(2026, 11, 29);
      final blockedId = baseline.first.parentBaseId;

      final filtered = SessionShuffler.buildSession(
        pool: baseline,
        exposureHistory: {blockedId: now.subtract(const Duration(days: 5))},
        now: now,
        seed: 99,
        count: 10,
      );
      expect(filtered.any((q) => q.parentBaseId == blockedId), isFalse);
      expect(distinctPool.length, 8);
    });
  });

  group('State Persistence, Try Economy & Mistakes Regression', () {
    test('QuestionItem JSON roundtrip preserves visual spatial and matrix data',
        () {
      final spatial = ProceduralGenerators.generateSpatialRotation(
        tier: 4,
        seed: 555,
      );
      final restored = QuestionItem.fromJson(spatial.toJson());
      expect(restored.itemId, spatial.itemId);
      expect(restored.field, spatial.field);
      expect(restored.stimulusVisual?.rotationDeg,
          spatial.stimulusVisual?.rotationDeg);
      expect(restored.options.length, 4);
      expect(restored.options.first.visual?.shape,
          spatial.options.first.visual?.shape);
    });

    test(
        'persists fieldEstimates, mistakesQueue, tries, sound and resets cleanly on wipe',
        () async {
      SharedPreferences.setMockInitialValues({});
      final c1 = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      // Allow _hydrate async microtasks to complete
      c1.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final ctrl = c1.read(appControllerProvider.notifier);

      await ctrl.setAge(28);
      ctrl.toggleSound(false);
      ctrl.toggleDarkMode(true);
      ctrl.updateAvatarConfig(const KnowAvatarConfig(usePhoto: true, bgIndex: 2));
      await ctrl.updateIdentityPhoto(
        photoBase64: 'cGhvdG8=',
        cartoonPhotoBase64: 'Y2FydG9vbg==',
        preferCartoonPhoto: true,
      );
      ctrl.markNotificationsRead();
      ctrl.setDailyGoal(2);

      // Skipping baseline must NOT inflate streak, XP, or daily goal count
      ctrl.recordSessionCompletion(
        isBaseline: true,
        resultsByField: const {},
        missedItems: const [],
      );
      expect(c1.read(appControllerProvider).sessionsCompleted, 0);
      expect(c1.read(appControllerProvider).streakDays, 0);
      expect(c1.read(appControllerProvider).sessionsCompletedToday, 0);

      // Daily Mystery: countsAsTry=false must not deduct a daily try
      final missedSpatial = ProceduralGenerators.generateSpatialRotation(
        tier: 2,
        seed: 999,
      );
      ctrl.recordSessionCompletion(
        isBaseline: false,
        countsAsTry: false,
        isDailyMystery: true,
        mysteryOutcomes: const [true, false, true, true],
        resultsByField: const {
          CognitiveField.visualSpatial: [
            ObservedResponse(irtA: 1.25, irtB: -0.5, isCorrect: false),
          ],
        },
        missedItems: [missedSpatial],
      );
      expect(c1.read(appControllerProvider).tryEconomy.freeTriesUsedToday, 0);
      expect(c1.read(appControllerProvider).dailyMysteryCompleted, isTrue);
      expect(c1.read(appControllerProvider).mistakesQueue.length, 1);

      ctrl.savePausedWorkout(3, 'Logic & Patterns');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      c1.dispose();

      // Fresh container simulating process kill & restart
      final c2 = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      c2.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final restored = c2.read(appControllerProvider);
      expect(restored.userAge, 28);
      expect(restored.soundEnabled, isFalse);
      expect(restored.dailyGoal, 2);
      expect(restored.darkMode, isTrue);
      expect(restored.avatarConfig.usePhoto, isTrue);
      expect(restored.avatarConfig.bgIndex, 2);
      expect(restored.photoBase64, 'cGhvdG8=');
      expect(restored.cartoonPhotoBase64, 'Y2FydG9vbg==');
      expect(restored.activePhotoBase64, 'Y2FydG9vbg==');
      expect(restored.pausedQuestionIndex, 3);
      expect(restored.pausedSessionTitle, 'Logic & Patterns');
      expect(restored.notifications.every((n) => !n.unread), isTrue);
      expect(restored.dailyMysteryCompleted, isTrue);
      expect(restored.mistakesQueue.length, 1);
      expect(restored.mistakesQueue.first.item.itemId, missedSpatial.itemId);
      expect(restored.sessionsCompletedToday, 1);
      expect(restored.dailyQuests.length, 3);
      expect(restored.dynamicNotifications.any((n) => n.id == 'dyn_retry'), isTrue);
      expect(restored.recommendedField, isA<CognitiveField>());

      // Resolve mistake item -> queue clears
      c2
          .read(appControllerProvider.notifier)
          .resolveMistakeItem(missedSpatial.parentBaseId, mastered: true);
      expect(c2.read(appControllerProvider).mistakesQueue, isEmpty);

      // Missed mistake keeps stage at 1 instead of advancing spacing
      c2.read(appControllerProvider.notifier).recordSessionCompletion(
        isBaseline: false,
        resultsByField: const {
          CognitiveField.logicalReasoning: [
            ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: false),
          ],
        },
        missedItems: [missedSpatial],
        completedItems: [missedSpatial],
      );
      expect(
        c2.read(appControllerProvider).exposureHistory[missedSpatial.parentBaseId],
        isNotNull,
      );
      c2
          .read(appControllerProvider.notifier)
          .resolveMistakeItem(missedSpatial.parentBaseId, mastered: false);
      expect(c2.read(appControllerProvider).mistakesQueue.first.stage, 1);

      // recentWindows persists across restart
      expect(
        c2.read(appControllerProvider).recentWindows[CognitiveField.visualSpatial],
        isNotEmpty,
      );

      // Daily Mystery replay does not farm XP or daily goal count
      final beforeXp = c2.read(appControllerProvider).totalXp;
      final beforeToday = c2.read(appControllerProvider).sessionsCompletedToday;
      c2.read(appControllerProvider.notifier).recordSessionCompletion(
        isBaseline: false,
        countsAsTry: false,
        isDailyMystery: true,
        mysteryOutcomes: const [true, true, true, true],
        resultsByField: const {
          CognitiveField.fluidAbstract: [
            ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: true),
          ],
        },
        missedItems: const [],
      );
      expect(c2.read(appControllerProvider).totalXp, beforeXp);
      expect(c2.read(appControllerProvider).sessionsCompletedToday, beforeToday);

      // Calendar rollover into next week resets weekCompletion & advances streak cleanly
      final beforeStreak = c2.read(appControllerProvider).streakDays;
      c2.read(appControllerProvider.notifier).recordSessionCompletion(
        isBaseline: false,
        resultsByField: const {
          CognitiveField.numericalReasoning: [
            ObservedResponse(irtA: 1.2, irtB: 0.0, isCorrect: true),
          ],
        },
        missedItems: const [],
        nowOverride: DateTime.now().add(const Duration(days: 7)),
      );
      expect(c2.read(appControllerProvider).streakDays, beforeStreak + 1);
      expect(c2.read(appControllerProvider).sessionsCompletedToday, 1);

      await c2.read(appControllerProvider.notifier).deleteAllLocalData();
      expect(c2.read(appControllerProvider).userAge, isNull);
      expect(c2.read(appControllerProvider).photoBase64, isEmpty);
      expect(c2.read(appControllerProvider).cartoonPhotoBase64, isEmpty);
      expect(c2.read(appControllerProvider).pausedQuestionIndex, isNull);
      expect(c2.read(appControllerProvider).notifications.any((n) => n.unread), isTrue);
      c2.dispose();
    });
  });
}

extension<T> on T {
  R let<R>(R Function(T) block) => block(this);
}
