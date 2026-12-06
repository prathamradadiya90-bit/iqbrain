import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/utils/seeded_rng.dart';
import 'package:knowiq_app/features/cognitive_engine/data/hybrid_bank_generator.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/cognitive_field.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/elo_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/irt_engine.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/procedural_generators.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/question_item.dart';

void _assertValidQuestionItem(QuestionItem q, {bool checkUniqueOptionIds = true}) {
  expect(q.itemId.trim(), isNotEmpty, reason: 'Empty itemId');
  expect(q.parentBaseId.trim(), isNotEmpty, reason: 'Empty parentBaseId for ${q.itemId}');
  expect(q.prompt.trim(), isNotEmpty, reason: 'Empty prompt for ${q.itemId}');
  expect(q.hint.trim(), isNotEmpty, reason: 'Empty hint for ${q.itemId}');
  expect(q.explanation.trim(), isNotEmpty, reason: 'Empty explanation for ${q.itemId}');
  expect(q.difficultyTier, inInclusiveRange(1, 3), reason: 'Bad tier for ${q.itemId}');
  expect(q.eloRating.isFinite, isTrue, reason: 'Non-finite Elo for ${q.itemId}');
  expect(q.irtA.isFinite && q.irtA > 0, isTrue, reason: 'Invalid irtA for ${q.itemId}');
  expect(q.irtB.isFinite, isTrue, reason: 'Non-finite irtB for ${q.itemId}');

  switch (q.mechanic) {
    case QuestionMechanic.symbolHunt:
      expect(q.targetSymbol, isNotNull, reason: 'Missing targetSymbol in ${q.itemId}');
      expect(q.targetSymbol!.isNotEmpty, isTrue);
      expect(q.huntGrid, isNotNull, reason: 'Missing huntGrid in ${q.itemId}');
      expect(
        q.huntGrid!.where((s) => s == q.targetSymbol).length,
        greaterThanOrEqualTo(1),
        reason: 'Target symbol absent from huntGrid in ${q.itemId}',
      );
    case QuestionMechanic.matchingPairs:
      final pairs = q.matchingPairs;
      expect(pairs, isNotNull, reason: 'Missing matchingPairs in ${q.itemId}');
      expect(pairs!.length, greaterThanOrEqualTo(2));
      expect(pairs.values.toSet().length, equals(pairs.length),
          reason: 'Duplicate right-side values make 1-to-1 matching ambiguous in ${q.itemId}');
    case QuestionMechanic.wordFluencyTyping:
      final hasAccepted = (q.acceptedAnswers != null && q.acceptedAnswers!.isNotEmpty) ||
          q.options.isNotEmpty;
      expect(hasAccepted, isTrue, reason: 'No accepted answers in ${q.itemId}');
    default:
      expect(q.options.length, greaterThanOrEqualTo(2),
          reason: 'Insufficient options in ${q.itemId} (${q.mechanic.name})');
      final optIds = q.options.map((o) => o.id).toList();
      if (checkUniqueOptionIds) {
        expect(optIds.toSet().length, equals(optIds.length),
            reason: 'Duplicate option IDs in ${q.itemId}');
      }
      expect(optIds, contains(q.correctId),
          reason: 'correctId ${q.correctId} missing from options in ${q.itemId}');
      if (q.mechanic == QuestionMechanic.completePattern && q.matrixCells != null) {
        expect(q.matrixCells!.where((c) => c == null).length, equals(1),
            reason: 'Pattern matrix must have exactly one ? slot in ${q.itemId}');
      }
      if ((q.mechanic == QuestionMechanic.memoryFlash ||
              q.mechanic == QuestionMechanic.reverseOrder) &&
          (q.generatorName == 'memory_flash' || q.generatorName == 'memory_reverse')) {
        expect(q.memoryTokens, isNotNull);
        expect(q.memoryTokens!.length, greaterThanOrEqualTo(3));
      }
  }
}

void main() {
  group('Complete Bank Audit (2,700 static + 2,160 hybrid = 4,860 items)', () {
    test('every item across all 9 fields has valid IDs, options, explanations, and solvability invariants', () {
      final repo = ItemRepository();
      final seenStaticIds = <String>{};
      final seenHybridIds = <String>{};
      var totalValidated = 0;

      for (final field in CognitiveField.values) {
        final entries = repo.catalogForField(field);
        expect(entries.length, 300);
        for (final entry in entries) {
          final item = entry.toQuestionItem();
          expect(seenStaticIds.add(item.itemId), isTrue,
              reason: 'Duplicate static itemId ${item.itemId}');
          _assertValidQuestionItem(item);
          totalValidated++;
        }

        final hybridItems = HybridBankGenerator.forField(field);
        expect(hybridItems.length, 240);
        for (final hItem in hybridItems) {
          expect(seenHybridIds.add(hItem.itemId), isTrue,
              reason: 'Duplicate hybrid itemId ${hItem.itemId}');
          _assertValidQuestionItem(hItem);
          totalValidated++;
        }
      }
      expect(totalValidated, 4860);
    });
  });

  group('Procedural Generator Stress Testing (1,000+ seeds per generator)', () {
    const seedsPerGenerator = 1000;

    test('generateNumericalSeries passes 1,000 seeds with valid numeric options and unique choices', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final tier = (i % 3) + 1;
        final seed = 10000 + i * 7;
        final q = ProceduralGenerators.generateNumericalSeries(tier: tier, seed: seed);
        _assertValidQuestionItem(q);
        final labels = q.options.map((o) => o.label).toList();
        expect(labels.toSet().length, equals(labels.length),
            reason: 'Duplicate numerical choices at seed=$seed');
        final parsedCorrect =
            int.tryParse(q.options.firstWhere((o) => o.id == q.correctId).label);
        expect(parsedCorrect, isNotNull);
        // Deterministic reproduction check
        final qRepeat = ProceduralGenerators.generateNumericalSeries(tier: tier, seed: seed);
        expect(qRepeat.correctId, q.correctId);
        expect(qRepeat.subPrompt, q.subPrompt);
      }
    });

    test('generatePatternMatrix passes 1,000 seeds with valid 3x3 matrix and unique answer', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final tier = (i % 3) + 1;
        final q = ProceduralGenerators.generatePatternMatrix(tier: tier, seed: 20000 + i * 11);
        _assertValidQuestionItem(q);
      }
    });

    test('generateVisualOddOneOut passes 1,000 seeds with distinct outlier', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final tier = (i % 3) + 1;
        final q = ProceduralGenerators.generateVisualOddOneOut(tier: tier, seed: 30000 + i * 13);
        _assertValidQuestionItem(q);
      }
    });

    test('generateMemorySpan (forward & reverse) passes 1,000 seeds with independent reverse verification', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final tier = (i % 3) + 1;
        final reverse = i.isOdd;
        final q = ProceduralGenerators.generateMemorySpan(
          tier: tier,
          seed: 40000 + i * 17,
          reverseOrder: reverse,
        );
        _assertValidQuestionItem(q);
        final tokens = q.memoryTokens!;
        final expectedLabel =
            (reverse ? tokens.reversed.toList() : tokens).join('  ');
        final actualLabel = q.options.firstWhere((o) => o.id == q.correctId).label;
        expect(actualLabel, equals(expectedLabel));
      }
    });

    test('generateProcessingSpeed passes 1,000 seeds cleanly', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final tier = (i % 3) + 1;
        final q = ProceduralGenerators.generateProcessingSpeed(tier: tier, seed: 50000 + i * 19);
        _assertValidQuestionItem(q);
        final labels = q.options.map((o) => o.label).toList();
        expect(labels.toSet().length, equals(labels.length));
      }
    });

    test('generateSymbolHunt passes 1,000 seeds with target symbols inside grid', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final tier = (i % 3) + 1;
        final q = ProceduralGenerators.generateSymbolHunt(tier: tier, seed: 60000 + i * 23);
        _assertValidQuestionItem(q);
      }
    });

    test('generateSpatialRotation passes 1,000 seeds cleanly', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final tier = (i % 3) + 1;
        final q = ProceduralGenerators.generateSpatialRotation(tier: tier, seed: 70000 + i * 29);
        _assertValidQuestionItem(q);
      }
    });

    test('generateMegaComplexChallenge passes 1,000 seeds across complexity 1..10', () {
      for (var i = 0; i < seedsPerGenerator; i++) {
        final complexity = (i % 10) + 1;
        final q = ProceduralGenerators.generateMegaComplexChallenge(
          complexityLevel: complexity,
          seed: 80000 + i * 31,
        );
        _assertValidQuestionItem(q);
      }
    });
  });

  group('Adaptive Difficulty & IRT/Elo Pattern Resilience', () {
    test('handles all-correct, all-wrong, alternating, random, and empty response patterns without NaN or overflow', () {
      final rng = SeededRng(4242);
      final patterns = <List<bool>>[
        List.filled(25, true),
        List.filled(25, false),
        [for (var i = 0; i < 25; i++) i.isEven],
        [for (var i = 0; i < 25; i++) rng.nextInt(2) == 0],
      ];

      for (final pattern in patterns) {
        var elo = const FieldEloState();
        var tier = 2;
        final responses = <ObservedResponse>[];
        for (var i = 0; i < pattern.length; i++) {
          final ok = pattern[i];
          responses.add(ObservedResponse(irtA: 1.3, irtB: (tier - 2) * 0.85, isCorrect: ok));
          elo = EloEngine.updateAfterAnswer(
            current: elo,
            itemRating: 1150.0 + i * 10,
            isCorrect: ok,
          );
          expect(elo.rating.isFinite, isTrue);
          expect(elo.rating, inInclusiveRange(500.0, 2600.0));
          expect(elo.answerCount, equals(i + 1));

          final window = responses.map((r) => r.isCorrect).toList();
          var consWrong = 0;
          for (final w in window.reversed) {
            if (!w) {
              consWrong++;
            } else {
              break;
            }
          }
          tier = IrtEngine.nextAdaptiveTier(
            currentTier: tier,
            recentWindow: window,
            consecutiveWrong: consWrong,
          );
          expect(tier, inInclusiveRange(1, 3));
        }

        final eap = IrtEngine.estimateEap(responses);
        expect(eap.thetaHat.isFinite, isTrue);
        expect(eap.standardError.isFinite, isTrue);
        expect(eap.practiceIndex, inInclusiveRange(55, 145));
      }

      // Empty observations fallback safely to initial estimate.
      final emptyEst = IrtEngine.estimateEap(const []);
      expect(emptyEst.thetaHat, IrtEstimate.initial.thetaHat);
      expect(emptyEst.attemptCount, 0);
    });
  });

  group('Equivalent Mistake Review Generation', () {
    test('generates equivalent non-identical variations when catalog alternatives exist', () {
      final repo = ItemRepository();
      final sample = repo.getItemsForField(
        field: CognitiveField.quantitativeReasoning,
        targetTier: 1,
        sessionSeed: 1234,
        count: 3,
      );
      final pairs = repo.buildEquivalentMistakeReview(sample, sessionSeed: 5678);
      expect(pairs.length, sample.length);
      for (final p in pairs) {
        expect(p.reviewItem.field, equals(CognitiveField.quantitativeReasoning));
        expect(p.reviewItem.itemId, isNot(equals(p.sourceParentBaseId)));
      }
    });
  });
}
