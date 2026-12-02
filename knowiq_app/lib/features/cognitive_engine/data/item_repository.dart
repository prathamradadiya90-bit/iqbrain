import '../../../core/utils/seeded_rng.dart';
import '../domain/cognitive_field.dart';
import '../domain/procedural_generators.dart';
import '../domain/question_item.dart';

/// Repository supplying original curated + procedurally generated items
/// across all 12 unified cognitive fields.
class ItemRepository {
  List<QuestionItem> getItemsForField({
    required CognitiveField field,
    required int targetTier,
    required int sessionSeed,
  }) {
    final tier = targetTier.clamp(1, 5);
    switch (field) {
      case CognitiveField.numericalReasoning:
        return List.generate(
          5,
          (i) => ProceduralGenerators.generateNumericalSeries(
            tier: tier,
            seed: sessionSeed + i * 31,
          ),
        );
      case CognitiveField.fluidAbstract:
        return List.generate(
          5,
          (i) => ProceduralGenerators.generatePatternMatrix(
            tier: tier,
            seed: sessionSeed + i * 47,
          ),
        );
      case CognitiveField.workingMemory:
        return List.generate(
          5,
          (i) => ProceduralGenerators.generateMemorySpan(
            tier: tier,
            seed: sessionSeed + i * 53,
            reverseOrder: true,
          ),
        );
      case CognitiveField.shortTermMemory:
        return List.generate(
          5,
          (i) => ProceduralGenerators.generateMemorySpan(
            tier: tier,
            seed: sessionSeed + i * 61,
            reverseOrder: false,
          ),
        );
      case CognitiveField.processingSpeed:
        return List.generate(
          5,
          (i) => ProceduralGenerators.generateProcessingSpeed(
            tier: tier,
            seed: sessionSeed + i * 71,
          ),
        );
      case CognitiveField.visualSpatial:
        return List.generate(
          5,
          (i) => ProceduralGenerators.generateSpatialRotation(
            tier: tier,
            seed: sessionSeed + i * 79,
          ),
        );
      case CognitiveField.longTermRetrieval:
        final paired = ProceduralGenerators.generatePairedRecall(
          tier: tier,
          seed: sessionSeed + 83,
        );
        final curated = SessionShuffler.buildSession(
          pool: _curatedPool.where((q) => q.field == field).toList(),
          exposureHistory: const {},
          now: DateTime(2026),
          seed: sessionSeed + 89,
          count: 3,
        );
        return [
          paired.anchor,
          ...curated,
          paired.recall,
        ];
      default:
        final pool = _curatedPool.where((q) => q.field == field).toList();
        return SessionShuffler.buildSession(
          pool: pool,
          exposureHistory: const {},
          now: DateTime(2026),
          seed: sessionSeed,
          count: pool.length,
        );
    }
  }

  /// Builds a balanced 10-question daily workout featuring an opening Memory Anchor,
  /// 8 adaptive core items across today's primary fields, and a delayed Long-Term Recall check.
  List<QuestionItem> buildDailyWorkout({
    required List<CognitiveField> todayFields,
    required Map<CognitiveField, int> fieldTiers,
    required Map<String, DateTime> exposureHistory,
    required DateTime now,
    required int sessionSeed,
  }) {
    final coreFields = todayFields
        .where((f) => f != CognitiveField.longTermRetrieval)
        .toList();
    final activeFields = <CognitiveField>[
      ...(coreFields.isEmpty ? todayFields : coreFields),
    ];

    // Ensure at least 2 core fields (or enough items >= 8) even on Long-Term Retrieval spotlight days.
    var fallbackIdx = 0;
    while (activeFields.length < 2 && fallbackIdx < CognitiveField.values.length) {
      final candidate = CognitiveField.values[fallbackIdx++];
      if (candidate != CognitiveField.longTermRetrieval &&
          !activeFields.contains(candidate)) {
        activeFields.add(candidate);
      }
    }

    final combined = <QuestionItem>[];
    for (final field in activeFields) {
      final tier = fieldTiers[field] ?? 2;
      combined.addAll(
        getItemsForField(
          field: field,
          targetTier: tier,
          sessionSeed: sessionSeed + field.id * 97,
        ),
      );
    }

    // Guarantee at least 8 core items (10 total with anchor + recall) regardless of field pool size.
    fallbackIdx = 0;
    while (combined.length < 8 && fallbackIdx < CognitiveField.values.length) {
      final candidate = CognitiveField.values[fallbackIdx++];
      if (candidate != CognitiveField.longTermRetrieval &&
          !activeFields.contains(candidate)) {
        activeFields.add(candidate);
        combined.addAll(
          getItemsForField(
            field: candidate,
            targetTier: fieldTiers[candidate] ?? 2,
            sessionSeed: sessionSeed + candidate.id * 97,
          ),
        );
      }
    }

    final coreCount = (combined.length >= 8) ? 8 : combined.length;
    final coreItems = SessionShuffler.buildSession(
      pool: combined,
      exposureHistory: exposureHistory,
      now: now,
      seed: sessionSeed,
      count: coreCount,
    );

    final ltrTier = fieldTiers[CognitiveField.longTermRetrieval] ?? 2;
    final paired = ProceduralGenerators.generatePairedRecall(
      tier: ltrTier,
      seed: sessionSeed + 409,
    );

    return [
      paired.anchor,
      ...coreItems,
      paired.recall,
    ];
  }

  List<QuestionItem> buildBaselineCheck({required int sessionSeed}) {
    final items = <QuestionItem>[];
    for (var i = 0; i < CognitiveField.values.length; i++) {
      final field = CognitiveField.values[i];
      final pool = getItemsForField(
        field: field,
        targetTier: 2,
        sessionSeed: SeededRng.hashSeed('baseline_${field.id}_${sessionSeed + i * 17}'),
      );
      items.addAll(pool.take(2));
    }
    return items;
  }

  /// Shared 4-puzzle Daily Mystery Challenge seeded by calendar day (Wordle-style).
  List<QuestionItem> buildDailyMystery(DateTime now) {
    final daySeed = SeededRng.hashSeed(
      'mystery_${now.year}-${now.month}-${now.day}',
    );
    return [
      ProceduralGenerators.generatePatternMatrix(tier: 3, seed: daySeed + 1),
      ProceduralGenerators.generateNumericalSeries(tier: 3, seed: daySeed + 2),
      ProceduralGenerators.generateMemorySpan(
        tier: 3,
        seed: daySeed + 3,
        reverseOrder: true,
      ),
      ProceduralGenerators.generateProcessingSpeed(tier: 3, seed: daySeed + 4),
    ];
  }

  static const List<QuestionItem> _curatedPool = [
    // 01. Logical Reasoning
    QuestionItem(
      itemId: 'f01_t2_001',
      parentBaseId: 'f01_t2_001',
      field: CognitiveField.logicalReasoning,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 2,
      irtA: 1.2,
      irtB: -0.3,
      prompt: 'All Kips are Zoms. No Zoms are Bels. Which conclusion MUST be true?',
      options: [
        QuestionOption(id: 'A', label: 'No Kips are Bels'),
        QuestionOption(id: 'B', label: 'All Bels are Kips'),
        QuestionOption(id: 'C', label: 'Some Bels are Zoms'),
        QuestionOption(id: 'D', label: 'Some Kips are Bels'),
      ],
      correctId: 'A',
      hint: 'Draw two circles: Kips sit completely inside Zoms, and Bels sit completely outside Zoms.',
      explanation: 'Since Kips are inside Zoms and Zoms do not overlap Bels, Kips cannot overlap Bels.',
    ),
    QuestionItem(
      itemId: 'f01_t3_002',
      parentBaseId: 'f01_t3_002',
      field: CognitiveField.logicalReasoning,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 3,
      irtA: 1.35,
      irtB: 0.25,
      prompt: 'Rule: "If the lab light is green, the door unlocks." The door is locked. What MUST be true?',
      options: [
        QuestionOption(id: 'A', label: 'The lab light is not green'),
        QuestionOption(id: 'B', label: 'The lab light is green'),
        QuestionOption(id: 'C', label: 'The power is off'),
        QuestionOption(id: 'D', label: 'The door never unlocks'),
      ],
      correctId: 'A',
      hint: 'Use the contrapositive: if P implies Q, then NOT Q implies NOT P.',
      explanation: 'If the light were green, the door would unlock. Because it is locked, the light cannot be green.',
    ),
    // 03. Pattern Recognition
    QuestionItem(
      itemId: 'f03_t2_001',
      parentBaseId: 'f03_t2_001',
      field: CognitiveField.patternRecognition,
      mechanic: QuestionMechanic.sequenceStrip,
      difficultyTier: 2,
      irtA: 1.2,
      irtB: -0.4,
      prompt: 'Which letter continues the alternating rhythm?',
      subPrompt: 'A  -  B  -  B  -  A  -  B  -  B  -  A  -  ?',
      options: [
        QuestionOption(id: 'A', label: 'B'),
        QuestionOption(id: 'B', label: 'A'),
        QuestionOption(id: 'C', label: 'C'),
        QuestionOption(id: 'D', label: 'D'),
      ],
      correctId: 'A',
      hint: 'Count how many B tiles follow each A.',
      explanation: 'The repeating 3-item cycle is [A, B, B]. After A comes B.',
    ),
    QuestionItem(
      itemId: 'f03_t3_002',
      parentBaseId: 'f03_t3_002',
      field: CognitiveField.patternRecognition,
      mechanic: QuestionMechanic.sequenceStrip,
      difficultyTier: 3,
      irtA: 1.3,
      irtB: 0.2,
      prompt: 'Spot the odd tile out based on symmetry and side count:',
      options: [
        QuestionOption(id: 'A', label: 'Circle (0 corners)'),
        QuestionOption(id: 'B', label: 'Equilateral Triangle (3 sides)'),
        QuestionOption(id: 'C', label: 'Square (4 sides)'),
        QuestionOption(id: 'D', label: 'Regular Pentagon (5 sides)'),
      ],
      correctId: 'A',
      hint: 'Compare whether the shapes are straight-edged polygons.',
      explanation: 'Triangle, Square, and Pentagon are polygons with straight edges; Circle is curved.',
    ),
    // 07. Long-Term Retrieval
    QuestionItem(
      itemId: 'f07_t2_001',
      parentBaseId: 'f07_t2_001',
      field: CognitiveField.longTermRetrieval,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 2,
      irtA: 1.15,
      irtB: -0.2,
      prompt: 'Anchor Pair Study: [Lantern : Harbor], [Compass : Ridge], [Bell : Meadow]. Which word paired with Compass?',
      options: [
        QuestionOption(id: 'A', label: 'Ridge'),
        QuestionOption(id: 'B', label: 'Harbor'),
        QuestionOption(id: 'C', label: 'Meadow'),
        QuestionOption(id: 'D', label: 'Valley'),
      ],
      correctId: 'A',
      hint: 'Picture a hiker checking a compass on a mountain ridge.',
      explanation: 'Visualizing vivid scenes between paired words strengthens long-term associative retrieval.',
    ),
    QuestionItem(
      itemId: 'f07_t3_002',
      parentBaseId: 'f07_t3_002',
      field: CognitiveField.longTermRetrieval,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 3,
      irtA: 1.25,
      irtB: 0.3,
      prompt: 'Category Retrieval: Which word does NOT belong to the "Acoustic Instruments" group?',
      options: [
        QuestionOption(id: 'A', label: 'Barometer'),
        QuestionOption(id: 'B', label: 'Cello'),
        QuestionOption(id: 'C', label: 'Flute'),
        QuestionOption(id: 'D', label: 'Tabla'),
      ],
      correctId: 'A',
      hint: 'Three items produce music; one measures weather.',
      explanation: 'Barometer measures atmospheric pressure, while Cello, Flute, and Tabla are musical instruments.',
    ),
    // 08. Visual-Spatial Reasoning
    QuestionItem(
      itemId: 'f08_t2_001',
      parentBaseId: 'f08_t2_001',
      field: CognitiveField.visualSpatial,
      mechanic: QuestionMechanic.spatialRotate,
      difficultyTier: 2,
      irtA: 1.3,
      irtB: -0.2,
      prompt: 'Imagine rotating a capital letter "L" 90° clockwise. Which direction does its short foot point?',
      options: [
        QuestionOption(id: 'A', label: 'Downward (6 o\'clock)'),
        QuestionOption(id: 'B', label: 'Upward (12 o\'clock)'),
        QuestionOption(id: 'C', label: 'Rightward (3 o\'clock)'),
        QuestionOption(id: 'D', label: 'Leftward (9 o\'clock)'),
      ],
      correctId: 'A',
      hint: 'Track the bottom foot of L (pointing right at 3 o’clock) turning clockwise to 6 o’clock.',
      explanation: 'Turning 90° clockwise moves a rightward segment (3 o’clock) to downward (6 o’clock).',
    ),
    QuestionItem(
      itemId: 'f08_t3_002',
      parentBaseId: 'f08_t3_002',
      field: CognitiveField.visualSpatial,
      mechanic: QuestionMechanic.spatialRotate,
      difficultyTier: 3,
      irtA: 1.4,
      irtB: 0.35,
      prompt: 'A square sheet is folded in half vertically (left onto right) and a single hole is punched in the top-right corner. How many holes appear when unfolded?',
      options: [
        QuestionOption(id: 'A', label: '2 holes (top-left & top-right)'),
        QuestionOption(id: 'B', label: '1 hole (top-right only)'),
        QuestionOption(id: 'C', label: '4 holes (all corners)'),
        QuestionOption(id: 'D', label: '2 holes (top-right & bottom-right)'),
      ],
      correctId: 'A',
      hint: 'One fold creates 2 layers; punching through both layers mirrors across the vertical crease.',
      explanation: 'One vertical fold doubles the paper across the center crease, yielding 2 symmetric top-corner holes.',
    ),
    // 09. Verbal Comprehension
    QuestionItem(
      itemId: 'f09_t2_001',
      parentBaseId: 'f09_t2_001',
      field: CognitiveField.verbalComprehension,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 2,
      irtA: 1.2,
      irtB: -0.3,
      prompt: 'Analogy: Compass is to Direction as Thermometer is to ___',
      options: [
        QuestionOption(id: 'A', label: 'Temperature'),
        QuestionOption(id: 'B', label: 'Weather'),
        QuestionOption(id: 'C', label: 'Mercury'),
        QuestionOption(id: 'D', label: 'Altitude'),
      ],
      correctId: 'A',
      hint: 'What quantity does each instrument specifically measure or indicate?',
      explanation: 'A compass indicates direction; a thermometer measures temperature.',
    ),
    QuestionItem(
      itemId: 'f09_t3_002',
      parentBaseId: 'f09_t3_002',
      field: CognitiveField.verbalComprehension,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 3,
      irtA: 1.3,
      irtB: 0.2,
      prompt: 'Choose the closest opposite (antonym) for "Concise":',
      options: [
        QuestionOption(id: 'A', label: 'Wordy'),
        QuestionOption(id: 'B', label: 'Accurate'),
        QuestionOption(id: 'C', label: 'Brief'),
        QuestionOption(id: 'D', label: 'Polite'),
      ],
      correctId: 'A',
      hint: 'Concise means expressing ideas clearly in very few words.',
      explanation: '"Wordy" (verbose) uses more words than necessary, the direct opposite of concise.',
    ),
    // 10. Crystallized Knowledge
    QuestionItem(
      itemId: 'f10_t2_001',
      parentBaseId: 'f10_t2_001',
      field: CognitiveField.crystallizedKnowledge,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 2,
      irtA: 1.1,
      irtB: -0.4,
      prompt: 'Why does a metal spoon left in hot soup warm up faster than a wooden spoon?',
      options: [
        QuestionOption(id: 'A', label: 'Metal conducts heat much faster than wood'),
        QuestionOption(id: 'B', label: 'Metal weighs more than wood'),
        QuestionOption(id: 'C', label: 'Wood absorbs cold air from the room'),
        QuestionOption(id: 'D', label: 'Soup evaporates faster near wood'),
      ],
      correctId: 'A',
      hint: 'Think about thermal conductivity in everyday kitchen materials.',
      explanation: 'Metals are strong thermal conductors, transferring heat rapidly along the handle.',
    ),
    QuestionItem(
      itemId: 'f10_t3_002',
      parentBaseId: 'f10_t3_002',
      field: CognitiveField.crystallizedKnowledge,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: 3,
      irtA: 1.2,
      irtB: 0.15,
      prompt: 'If a recipe for 4 servings requires 300 g of flour, how much flour is needed for 6 servings?',
      options: [
        QuestionOption(id: 'A', label: '450 g'),
        QuestionOption(id: 'B', label: '400 g'),
        QuestionOption(id: 'C', label: '500 g'),
        QuestionOption(id: 'D', label: '600 g'),
      ],
      correctId: 'A',
      hint: 'Find the flour per single serving (300 ÷ 4), then multiply by 6.',
      explanation: '300 g ÷ 4 = 75 g per serving; 75 g × 6 = 450 g.',
    ),
    // 12. Auditory Processing (with visual waveform contour fallback)
    QuestionItem(
      itemId: 'f12_t2_001',
      parentBaseId: 'f12_t2_001',
      field: CognitiveField.auditoryProcessing,
      mechanic: QuestionMechanic.audioVisual,
      difficultyTier: 2,
      irtA: 1.2,
      irtB: -0.25,
      prompt: 'Match the pitch contour: Low - High - Medium - High',
      audioContour: [1, 4, 2, 4],
      options: [
        QuestionOption(id: 'A', label: '1 - 4 - 2 - 4', toneSteps: [1, 4, 2, 4]),
        QuestionOption(id: 'B', label: '1 - 2 - 3 - 4', toneSteps: [1, 2, 3, 4]),
        QuestionOption(id: 'C', label: '4 - 2 - 3 - 1', toneSteps: [4, 2, 3, 1]),
        QuestionOption(id: 'D', label: '2 - 4 - 1 - 4', toneSteps: [2, 4, 1, 4]),
      ],
      correctId: 'A',
      hint: 'Compare the middle dip between the two high peaks.',
      explanation: 'Starting low (1), peaking high (4), dipping to medium (2), and returning high (4) forms 1-4-2-4.',
    ),
    QuestionItem(
      itemId: 'f12_t3_002',
      parentBaseId: 'f12_t3_002',
      field: CognitiveField.auditoryProcessing,
      mechanic: QuestionMechanic.audioVisual,
      difficultyTier: 3,
      irtA: 1.3,
      irtB: 0.3,
      prompt: 'Which rhythm/pitch contour mirrors [4, 3, 1, 2] in reverse?',
      audioContour: [4, 3, 1, 2],
      options: [
        QuestionOption(id: 'A', label: '2 - 1 - 3 - 4', toneSteps: [2, 1, 3, 4]),
        QuestionOption(id: 'B', label: '4 - 3 - 1 - 2', toneSteps: [4, 3, 1, 2]),
        QuestionOption(id: 'C', label: '1 - 2 - 3 - 4', toneSteps: [1, 2, 3, 4]),
        QuestionOption(id: 'D', label: '2 - 3 - 1 - 4', toneSteps: [2, 3, 1, 4]),
      ],
      correctId: 'A',
      hint: 'Read [4, 3, 1, 2] from right to left.',
      explanation: 'Reversing [4, 3, 1, 2] produces [2, 1, 3, 4].',
    ),
    QuestionItem(
      itemId: 'f12_t2_003',
      parentBaseId: 'f12_t2_003',
      field: CognitiveField.auditoryProcessing,
      mechanic: QuestionMechanic.audioVisual,
      difficultyTier: 2,
      irtA: 1.15,
      irtB: -0.1,
      prompt: 'Match the ascending-then-step-down contour: Low - Med - High - Med',
      audioContour: [1, 2, 4, 2],
      options: [
        QuestionOption(id: 'A', label: '1 - 2 - 4 - 2', toneSteps: [1, 2, 4, 2]),
        QuestionOption(id: 'B', label: '1 - 3 - 2 - 4', toneSteps: [1, 3, 2, 4]),
        QuestionOption(id: 'C', label: '4 - 2 - 1 - 2', toneSteps: [4, 2, 1, 2]),
        QuestionOption(id: 'D', label: '2 - 4 - 2 - 1', toneSteps: [2, 4, 2, 1]),
      ],
      correctId: 'A',
      hint: 'Look for a single peak on the third note followed by a drop to medium.',
      explanation: 'Rising 1 → 2 → 4 and stepping back to 2 matches 1-2-4-2.',
    ),
    QuestionItem(
      itemId: 'f12_t3_004',
      parentBaseId: 'f12_t3_004',
      field: CognitiveField.auditoryProcessing,
      mechanic: QuestionMechanic.audioVisual,
      difficultyTier: 3,
      irtA: 1.25,
      irtB: 0.2,
      prompt: 'Which tone contour matches two steady lows followed by a double climb?',
      audioContour: [1, 1, 3, 4],
      options: [
        QuestionOption(id: 'A', label: '1 - 1 - 3 - 4', toneSteps: [1, 1, 3, 4]),
        QuestionOption(id: 'B', label: '1 - 3 - 3 - 4', toneSteps: [1, 3, 3, 4]),
        QuestionOption(id: 'C', label: '2 - 2 - 4 - 3', toneSteps: [2, 2, 4, 3]),
        QuestionOption(id: 'D', label: '4 - 3 - 1 - 1', toneSteps: [4, 3, 1, 1]),
      ],
      correctId: 'A',
      hint: 'Check that the first two steps stay flat at the lowest level.',
      explanation: 'Two flat low notes (1, 1) climbing to 3 and 4 gives 1-1-3-4.',
    ),
  ];
}
