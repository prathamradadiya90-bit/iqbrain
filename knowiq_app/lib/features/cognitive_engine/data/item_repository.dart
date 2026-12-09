import '../../../core/utils/seeded_rng.dart';
import '../domain/cognitive_field.dart';
import '../domain/elo_engine.dart';
import '../domain/procedural_generators.dart';
import '../domain/question_item.dart';
import 'bank_entry.dart';
import 'hybrid_bank_generator.dart';
import 'banks/crystallized_bank.dart';
import 'banks/fluid_bank.dart';
import 'banks/logical_bank.dart';
import 'banks/long_term_retrieval_bank.dart';
import 'banks/processing_speed_bank.dart';
import 'banks/quantitative_bank.dart';
import 'banks/verbal_bank.dart';
import 'banks/visual_spatial_bank.dart';
import 'banks/working_memory_bank.dart';

/// Repository supplying 2,700 reviewed items (9 fields x 300: 100 Easy, 100 Medium, 100 Hard)
/// plus deterministic procedural variants, 18-question Starter Check, Daily Puzzle, and 3-day offline cache.
class ItemRepository {
  static final Map<CognitiveField, List<BankEntry>> _banksByField = {
    CognitiveField.verbalComprehension: verbalBank,
    CognitiveField.fluidReasoning: fluidBank,
    CognitiveField.workingMemory: workingMemoryBank,
    CognitiveField.processingSpeed: processingSpeedBank,
    CognitiveField.visualSpatial: visualSpatialBank,
    CognitiveField.quantitativeReasoning: quantitativeBank,
    CognitiveField.crystallizedKnowledge: crystallizedBank,
    CognitiveField.longTermRetrieval: longTermRetrievalBank,
    CognitiveField.logicalAbstract: logicalBank,
  };

  static final Map<(CognitiveField, int), List<QuestionItem>>
      _convertedTierCache = {};

  List<BankEntry> catalogForField(CognitiveField field) =>
      _banksByField[field] ?? const [];

  int get totalCatalogCount =>
      _banksByField.values.fold<int>(0, (sum, list) => sum + list.length);

  /// Total items per field combining curated static items (300) + 5-tier hybrid procedural items (240) = 540+.
  int totalHybridForField(CognitiveField field) =>
      catalogForField(field).length + HybridBankGenerator.forField(field).length;

  /// Total hybrid items across all 9 cognitive fields (4,860+ items).
  int get totalHybridCount =>
      totalCatalogCount + HybridBankGenerator.totalHybridGenerated;

  Map<CognitiveField, int> hybridCountByField() => {
        for (final field in CognitiveField.values)
          field: totalHybridForField(field),
      };

  Map<CognitiveField, int> countByField() => {
        for (final entry in _banksByField.entries)
          entry.key: entry.value.length,
      };

  Map<int, int> countByTierForField(CognitiveField field) {
    final counts = {1: 0, 2: 0, 3: 0};
    for (final e in catalogForField(field)) {
      counts[e.tier] = (counts[e.tier] ?? 0) + 1;
    }
    return counts;
  }

  List<QuestionItem> getItemsForField({
    required CognitiveField field,
    required int targetTier,
    required int sessionSeed,
    int count = 5,
    FieldEloState? userElo,
    Map<String, DateTime> exposureHistory = const {},
    DateTime? now,
    bool relaxTo14Days = false,
  }) {
    final tier = targetTier.clamp(1, 3);
    final staticConverted = _convertedTierCache.putIfAbsent(
      (field, tier),
      () {
        final bank = catalogForField(field);
        final tierPool = bank.where((e) => e.tier == tier).toList();
        final sourceEntries = tierPool.isNotEmpty ? tierPool : bank;
        return List<QuestionItem>.unmodifiable(
          sourceEntries.map((e) => e.toQuestionItem()),
        );
      },
    );

    final hybridPool = HybridBankGenerator.forField(field)
        .where((q) => q.difficultyTier == tier)
        .toList();
    final converted = <QuestionItem>[
      ...staticConverted,
      ...(hybridPool.isNotEmpty ? hybridPool : HybridBankGenerator.forField(field)),
    ];

    final effectiveNow = now ?? DateTime(2026, 12, 3);
    final cooldownFiltered = SessionShuffler.filterByCooldown(
      pool: converted,
      exposureHistory: exposureHistory,
      now: effectiveNow,
      minCount: count,
      relaxTo14Days: relaxTo14Days,
    );

    // If userElo is supplied, prioritize cooldown-eligible items near ~80% target Elo
    List<QuestionItem> prioritized;
    if (userElo != null && cooldownFiltered.length > count) {
      final remaining = List<QuestionItem>.from(cooldownFiltered);
      prioritized = <QuestionItem>[];
      final targetPickCount = (count * 3).clamp(count, remaining.length);
      for (var i = 0; i < targetPickCount && remaining.isNotEmpty; i++) {
        final pick = EloEngine.pickBestMatch(
          candidates: remaining,
          userState: userElo,
        );
        prioritized.add(pick);
        remaining.remove(pick);
      }
    } else {
      prioritized = cooldownFiltered;
    }

    return SessionShuffler.buildSession(
      pool: prioritized,
      exposureHistory: exposureHistory,
      now: effectiveNow,
      seed: sessionSeed,
      count: count.clamp(1, prioritized.length),
      relaxTo14Days: relaxTo14Days,
    );
  }

  /// Builds a balanced daily workout (7–18 questions depending on [targetCount]):
  /// Structured sequence: Memory Anchor -> Warm-up -> Core Arithmetic & IQ ->
  /// Delayed Recall -> Complex Escalation (unlocked progressively after multiple games).
  List<QuestionItem> buildDailyWorkout({
    required List<CognitiveField> todayFields,
    required Map<CognitiveField, int> fieldTiers,
    required Map<String, DateTime> exposureHistory,
    required DateTime now,
    required int sessionSeed,
    Map<CognitiveField, FieldEloState> fieldElos = const {},
    int sessionsCompleted = 0,
    bool relaxTo14Days = false,
    int targetCount = 10,
  }) {
    final coreFields = todayFields
        .where((f) => f != CognitiveField.longTermRetrieval)
        .toList();
    final activeFields = <CognitiveField>[
      ...(coreFields.isEmpty ? todayFields : coreFields),
    ];

    var fallbackIdx = 0;
    while (activeFields.length < 2 && fallbackIdx < CognitiveField.values.length) {
      final candidate = CognitiveField.values[fallbackIdx++];
      if (candidate != CognitiveField.longTermRetrieval &&
          !activeFields.contains(candidate)) {
        activeFields.add(candidate);
      }
    }

    final perFieldCount =
        ((targetCount - 2).clamp(4, 24) / activeFields.length).ceil().clamp(4, 12);
    final isFirstTimeUser = sessionsCompleted < 2;
    final combined = <QuestionItem>[];
    for (final field in activeFields) {
      final adaptiveTier = (fieldTiers[field] ?? 2).clamp(1, 3);
      // Low-floor, high-ceiling: new users always start with Simple (Tier 1) warm-ups
      // before ramping into their adaptive IRT/Elo tier for lifetime challenge.
      final targetTier = isFirstTimeUser ? 1 : adaptiveTier;
      combined.addAll(
        getItemsForField(
          field: field,
          targetTier: targetTier,
          sessionSeed: sessionSeed + field.id * 97,
          count: perFieldCount,
          userElo: isFirstTimeUser ? null : fieldElos[field],
          exposureHistory: exposureHistory,
          now: now,
          relaxTo14Days: relaxTo14Days,
        ),
      );
    }

    final desiredCore = (targetCount - 2).clamp(4, combined.length);
    final coreCount = (combined.length >= desiredCore) ? desiredCore : combined.length;
    final coreItems = SessionShuffler.buildSession(
      pool: combined,
      exposureHistory: exposureHistory,
      now: now,
      seed: sessionSeed,
      count: coreCount,
      relaxTo14Days: relaxTo14Days,
    );

    final ltrTier = isFirstTimeUser
        ? 1
        : (fieldTiers[CognitiveField.longTermRetrieval] ?? 2).clamp(1, 3);
    final paired = ProceduralGenerators.generatePairedRecall(
      tier: ltrTier,
      seed: sessionSeed + 409,
    );

    // Progressive escalation: after playing multiple games (3+), inject complex multi-step IQ challenges
    // while avoiding back-to-back identical mechanics whenever alternatives exist.
    final orderedCore = SessionShuffler.diversifyMechanicSequence(
      coreItems,
      seed: sessionSeed + 17,
      preserveGentleEloSlope: true,
    );
    if (sessionsCompleted >= 3 && orderedCore.isNotEmpty) {
      final complexity = 1 + (sessionsCompleted ~/ 4);
      orderedCore[orderedCore.length - 1] =
          ProceduralGenerators.generateMegaComplexChallenge(
        complexityLevel: complexity,
        seed: sessionSeed + 701,
      );
    }
    if (sessionsCompleted >= 6 && orderedCore.length >= 3) {
      final complexity = 1 + (sessionsCompleted ~/ 4);
      final midSlot = (orderedCore.length ~/ 2).clamp(0, orderedCore.length - 3);
      orderedCore[midSlot] =
          ProceduralGenerators.generateMegaComplexChallenge(
        complexityLevel: complexity + 1,
        seed: sessionSeed + 709,
      );
    }

    return [
      paired.anchor,
      ...orderedCore,
      paired.recall,
    ];
  }

  /// Mega Task (every 4-5 nodes on the endless path): 7–18 question multi-step complex IQ & arithmetic boss challenge.
  List<QuestionItem> buildMegaTask({
    required int unitIndex,
    required int sessionSeed,
    int targetCount = 10,
  }) {
    final items = <QuestionItem>[];
    final megaCount = (targetCount - 4).clamp(3, 14);
    for (var i = 0; i < megaCount; i++) {
      items.add(
        ProceduralGenerators.generateMegaComplexChallenge(
          complexityLevel: unitIndex + (i ~/ 2),
          seed: sessionSeed + i * 37,
        ),
      );
    }
    items.addAll([
      ProceduralGenerators.generatePatternMatrix(tier: 3, seed: sessionSeed + 501),
      ProceduralGenerators.generateMemorySpan(
        tier: 3,
        seed: sessionSeed + 502,
        reverseOrder: true,
      ),
      ProceduralGenerators.generateSpatialRotation(tier: 3, seed: sessionSeed + 503),
      ProceduralGenerators.generateNumericalSeries(tier: 3, seed: sessionSeed + 504),
    ]);
    return items;
  }

  /// Multi-domain 9-question IQ calibration check covering all 9 cognitive fields
  /// (Fluid Reasoning, Verbal, Memory, Speed, Spatial, Arithmetic, General Logic, etc.)
  /// Onboarding Placement Quiz: 2 questions from EACH of all 9 cognitive fields (18 total)
  /// — never math-only — to compute a learner's true starting IQ score.
  List<QuestionItem> buildPlacementQuiz({required int sessionSeed}) {
    final items = <QuestionItem>[];
    for (var i = 0; i < CognitiveField.values.length; i++) {
      final field = CognitiveField.values[i];
      // Start with Simple (Tier 1) warm-up, then adapt upward to Tier 2.
      final easyPool = getItemsForField(
        field: field,
        targetTier: 1,
        sessionSeed: SeededRng.hashSeed('placement_e_${field.id}_${sessionSeed + i * 29}'),
        count: 1,
      );
      final midPool = getItemsForField(
        field: field,
        targetTier: 2,
        sessionSeed: SeededRng.hashSeed('placement_m_${field.id}_${sessionSeed + i * 29}'),
        count: 1,
      );
      items.addAll([...easyPool.take(1), ...midPool.take(1)]);
    }
    items.sort((a, b) => a.eloRating.compareTo(b.eloRating));
    return items;
  }

  /// Section 6.1 Starter Check: 18 questions (2 per field across all 9 fields),
  /// gently sequenced from Simple warm-ups into adaptive calibration.
  List<QuestionItem> buildStarterCheck({required int sessionSeed}) {
    final items = <QuestionItem>[];
    for (var i = 0; i < CognitiveField.values.length; i++) {
      final field = CognitiveField.values[i];
      final easyPool = getItemsForField(
        field: field,
        targetTier: 1,
        sessionSeed: SeededRng.hashSeed('starter_e_${field.id}_${sessionSeed + i * 17}'),
        count: 1,
      );
      final midPool = getItemsForField(
        field: field,
        targetTier: 2,
        sessionSeed: SeededRng.hashSeed('starter_m_${field.id}_${sessionSeed + i * 17}'),
        count: 1,
      );
      items.addAll([...easyPool.take(1), ...midPool.take(1)]);
    }
    items.sort((a, b) => a.eloRating.compareTo(b.eloRating));
    return items;
  }

  /// Backwards-compatible alias for [buildStarterCheck].
  List<QuestionItem> buildBaselineCheck({required int sessionSeed}) =>
      buildStarterCheck(sessionSeed: sessionSeed);

  /// Single unscored practice question before the starter check (Section 6.1).
  QuestionItem buildPracticeSample() =>
      getItemsForField(
        field: CognitiveField.fluidReasoning,
        targetTier: 1,
        sessionSeed: 1001,
        count: 1,
      ).first;

  /// Shared Daily KnowIQ Puzzle seeded by local calendar day (Section 12.1).
  List<QuestionItem> buildDailyMystery(DateTime now) {
    final daySeed = SeededRng.hashSeed(
      'daily_knowiq_${now.year}-${now.month}-${now.day}',
    );
    return [
      ProceduralGenerators.generatePatternMatrix(tier: 2, seed: daySeed + 1),
      ProceduralGenerators.generateNumericalSeries(tier: 2, seed: daySeed + 2),
      ProceduralGenerators.generateMemorySpan(
        tier: 2,
        seed: daySeed + 3,
        reverseOrder: true,
      ),
      ProceduralGenerators.generateProcessingSpeed(tier: 2, seed: daySeed + 4),
    ];
  }

  /// Generates equivalent non-identical practice items for missed exercises
  /// so review builds understanding rather than answer memorization.
  List<({QuestionItem reviewItem, String sourceParentBaseId})>
      buildEquivalentMistakeReview(
    List<QuestionItem> missed, {
    required int sessionSeed,
  }) {
    final usedIds = <String>{for (final q in missed) q.itemId};
    final out = <({QuestionItem reviewItem, String sourceParentBaseId})>[];
    for (var i = 0; i < missed.length; i++) {
      final orig = missed[i];
      final candidates = getItemsForField(
        field: orig.field,
        targetTier: orig.difficultyTier,
        sessionSeed: SeededRng.hashSeed('review_${orig.itemId}_${sessionSeed}_$i'),
        count: 8,
      );
      QuestionItem? picked;
      for (final c in candidates) {
        if (!usedIds.contains(c.itemId) &&
            c.parentBaseId != orig.parentBaseId) {
          picked = c;
          break;
        }
      }
      picked ??= candidates.where((c) => c.itemId != orig.itemId).firstOrNull;
      final finalItem = picked ?? orig;
      usedIds.add(finalItem.itemId);
      out.add((
        reviewItem: finalItem,
        sourceParentBaseId: orig.parentBaseId,
      ));
    }
    return out;
  }

  /// Section 18.5 Offline Cache: pre-caches ~3 days (90 items) + today's Daily Puzzle.
  List<QuestionItem> buildOfflineCache({
    required Map<CognitiveField, int> fieldTiers,
    required Map<String, DateTime> exposureHistory,
    required DateTime now,
    Map<CognitiveField, FieldEloState> fieldElos = const {},
  }) {
    final cached = <QuestionItem>[];
    for (var day = 0; day < 3; day++) {
      final d = now.add(Duration(days: day));
      for (var tryIdx = 0; tryIdx < 3; tryIdx++) {
        final f1 = CognitiveField.values[(day * 2 + tryIdx) % CognitiveField.values.length];
        final f2 = CognitiveField.values[(day * 2 + tryIdx + 1) % CognitiveField.values.length];
        cached.addAll(
          buildDailyWorkout(
            todayFields: [f1, f2],
            fieldTiers: fieldTiers,
            exposureHistory: exposureHistory,
            now: d,
            sessionSeed: SeededRng.hashSeed('offline_${d.year}_${d.month}_${d.day}_$tryIdx'),
            fieldElos: fieldElos,
          ),
        );
      }
    }
    return cached;
  }
}
