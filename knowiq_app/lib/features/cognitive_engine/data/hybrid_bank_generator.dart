import '../../../core/utils/seeded_rng.dart';
import '../domain/cognitive_field.dart';
import '../domain/procedural_generators.dart';
import '../domain/question_item.dart';

/// Generates 240 deterministic procedural [QuestionItem]s per [CognitiveField]
/// across 5 CHC difficulty levels (48 per level: Very Easy -> Genius).
/// Combined with the 300 curated static items per field, this provides
/// 540 items per cognitive field (4,860 total items).
abstract final class HybridBankGenerator {
  static const int perLevelPerField = 48;
  static const int levelsCount = 5;
  static const int hybridPerField = perLevelPerField * levelsCount; // 240

  static final Map<CognitiveField, List<QuestionItem>> _cache = {};

  static List<QuestionItem> forField(CognitiveField field) {
    return _cache.putIfAbsent(field, () => _buildFieldPool(field));
  }

  static int get totalHybridGenerated => hybridPerField * CognitiveField.values.length;

  static ({int tier, int subBand, double elo, double irtA, double irtB})
      _calibrationForLevel(int level) {
    return switch (level) {
      1 => (tier: 1, subBand: 1, elo: 760.0, irtA: 1.05, irtB: -1.70),
      2 => (tier: 1, subBand: 2, elo: 930.0, irtA: 1.15, irtB: -0.80),
      3 => (tier: 2, subBand: 2, elo: 1150.0, irtA: 1.30, irtB: 0.05),
      4 => (tier: 3, subBand: 1, elo: 1380.0, irtA: 1.45, irtB: 0.95),
      _ => (tier: 3, subBand: 3, elo: 1620.0, irtA: 1.65, irtB: 1.85),
    };
  }

  static List<QuestionItem> _buildFieldPool(CognitiveField field) {
    final items = <QuestionItem>[];
    for (var level = 1; level <= levelsCount; level++) {
      for (var i = 0; i < perLevelPerField; i++) {
        final seed = SeededRng.hashSeed('hyb_${field.name}_l${level}_$i');
        items.add(_generateOne(field: field, level: level, idx: i, seed: seed));
      }
    }
    return List.unmodifiable(items);
  }

  static QuestionItem _generateOne({
    required CognitiveField field,
    required int level,
    required int idx,
    required int seed,
  }) {
    final cal = _calibrationForLevel(level);
    final itemId = 'hyb_${field.name}_l${level}_$idx';

    switch (field) {
      case CognitiveField.fluidReasoning:
        final base = idx.isEven
            ? ProceduralGenerators.generatePatternMatrix(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              )
            : ProceduralGenerators.generateVisualOddOneOut(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              );
        return _retag(base, field, itemId, cal);

      case CognitiveField.quantitativeReasoning:
        final base = (level >= 4 && idx % 3 == 0)
            ? ProceduralGenerators.generateMegaComplexChallenge(
                complexityLevel: level + (idx % 3),
                seed: seed,
              )
            : ProceduralGenerators.generateNumericalSeries(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              );
        return _retag(base, field, itemId, cal);

      case CognitiveField.workingMemory:
        final base = ProceduralGenerators.generateMemorySpan(
          tier: cal.tier,
          seed: seed,
          reverseOrder: level >= 3 || idx.isOdd,
          itemIdOverride: itemId,
          subBand: cal.subBand,
          eloOverride: cal.elo,
        );
        return _retag(base, field, itemId, cal);

      case CognitiveField.processingSpeed:
        final base = idx.isEven
            ? ProceduralGenerators.generateProcessingSpeed(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              )
            : ProceduralGenerators.generateSymbolHunt(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              );
        return _retag(base, field, itemId, cal);

      case CognitiveField.visualSpatial:
        final base = idx % 3 == 0
            ? ProceduralGenerators.generateVisualOddOneOut(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              )
            : ProceduralGenerators.generateSpatialRotation(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              );
        return _retag(base, field, itemId, cal);

      case CognitiveField.logicalAbstract:
        final base = idx % 3 == 0
            ? ProceduralGenerators.generatePatternMatrix(
                tier: cal.tier,
                seed: seed,
                itemIdOverride: itemId,
                subBand: cal.subBand,
                eloOverride: cal.elo,
              )
            : ProceduralGenerators.generateMegaComplexChallenge(
                complexityLevel: level + (idx % 4),
                seed: seed,
              );
        return _retag(base, field, itemId, cal);

      case CognitiveField.longTermRetrieval:
        if (idx % 3 == 0) {
          final paired = ProceduralGenerators.generatePairedRecall(
            tier: cal.tier,
            seed: seed,
          );
          return _retag(paired.anchor, field, itemId, cal);
        }
        final mem = ProceduralGenerators.generateMemorySpan(
          tier: cal.tier,
          seed: seed,
          reverseOrder: level >= 4,
          itemIdOverride: itemId,
          subBand: cal.subBand,
          eloOverride: cal.elo,
        );
        return _retag(mem, field, itemId, cal);

      case CognitiveField.verbalComprehension:
        return _buildVerbalItem(level: level, idx: idx, seed: seed, itemId: itemId, cal: cal);

      case CognitiveField.crystallizedKnowledge:
        return _buildKnowledgeItem(level: level, idx: idx, seed: seed, itemId: itemId, cal: cal);
    }
  }

  static QuestionItem _retag(
    QuestionItem src,
    CognitiveField field,
    String itemId,
    ({int tier, int subBand, double elo, double irtA, double irtB}) cal,
  ) {
    return QuestionItem(
      itemId: itemId,
      parentBaseId: src.parentBaseId,
      field: field,
      mechanic: src.mechanic,
      difficultyTier: cal.tier,
      subBand: cal.subBand,
      eloRating: cal.elo,
      irtA: cal.irtA,
      irtB: cal.irtB,
      prompt: src.prompt,
      promptHi: src.promptHi,
      subPrompt: src.subPrompt,
      subPromptHi: src.subPromptHi,
      matrixCells: src.matrixCells,
      stimulusVisual: src.stimulusVisual,
      memoryTokens: src.memoryTokens,
      audioContour: src.audioContour,
      matchingPairs: src.matchingPairs,
      acceptedAnswers: src.acceptedAnswers,
      targetSymbol: src.targetSymbol,
      huntGrid: src.huntGrid,
      options: src.options,
      correctId: src.correctId,
      hint: src.hint,
      hintHi: src.hintHi,
      explanation: src.explanation,
      explanationHi: src.explanationHi,
      preserveOptionOrder: src.preserveOptionOrder,
      generatorName: 'hybrid_${src.generatorName}',
      generatorVersion: '3.2.0',
      seed: src.seed,
      reviewerTag: 'hybrid_5tier_v1',
    );
  }

  static QuestionItem _buildVerbalItem({
    required int level,
    required int idx,
    required int seed,
    required String itemId,
    required ({int tier, int subBand, double elo, double irtA, double irtB}) cal,
  }) {
    final rng = SeededRng(seed);
    const analogyBank = <List<String>>[
      // [A, B, C, CorrectD, Distractor1, Distractor2, Distractor3]
      ['Bird', 'Wing', 'Fish', 'Fin', 'Scale', 'Beak', 'Feather'],
      ['Book', 'Read', 'Music', 'Listen', 'Write', 'Paint', 'Drive'],
      ['Day', 'Sun', 'Night', 'Moon', 'Cloud', 'Rain', 'Wind'],
      ['Hot', 'Cold', 'Light', 'Dark', 'Bright', 'Warm', 'Heavy'],
      ['Doctor', 'Hospital', 'Teacher', 'School', 'Court', 'Factory', 'Market'],
      ['Painter', 'Brush', 'Writer', 'Pen', 'Chisel', 'Compass', 'Hammer'],
      ['Seed', 'Tree', 'Acorn', 'Oak', 'Leaf', 'Soil', 'Bark'],
      ['Odometer', 'Distance', 'Thermometer', 'Temperature', 'Speed', 'Pressure', 'Mass'],
      ['Ephemeral', 'Transient', 'Ubiquitous', 'Omnipresent', 'Scarce', 'Hidden', 'Fragile'],
      ['Axiom', 'Proof', 'Hypothesis', 'Experiment', 'Opinion', 'Rumor', 'Fiction'],
      ['Benevolent', 'Malevolent', 'Lucid', 'Obscure', 'Clear', 'Vivid', 'Simple'],
      ['Cacophony', 'Harmony', 'Chaos', 'Order', 'Noise', 'Static', 'Echo'],
      ['Catalyst', 'Reaction', 'Spark', 'Combustion', 'Inert', 'Ash', 'Vacuum'],
      ['Sycophant', 'Flattery', 'Skeptic', 'Doubt', 'Praise', 'Obedience', 'Faith'],
      ['Taciturn', 'Loquacious', 'Frugal', 'Extravagant', 'Thrifty', 'Silent', 'Brief'],
      ['Panacea', 'Cure', 'Labyrinth', 'Maze', 'Bridge', 'Path', 'Key'],
    ];

    final start = ((level - 1) * 3).clamp(0, analogyBank.length - 4);
    final tuple = analogyBank[(start + idx) % analogyBank.length];
    final choices = [tuple[3], tuple[4], tuple[5], tuple[6]];
    final shuffled = rng.shuffled(choices);
    final correctIndex = shuffled.indexOf(tuple[3]);
    final letters = ['A', 'B', 'C', 'D'];

    return QuestionItem(
      itemId: itemId,
      parentBaseId: 'hyb_verbal_$idx',
      field: CognitiveField.verbalComprehension,
      mechanic: QuestionMechanic.wordMatch,
      difficultyTier: cal.tier,
      subBand: cal.subBand,
      eloRating: cal.elo,
      irtA: cal.irtA,
      irtB: cal.irtB,
      prompt: '${tuple[0]} : ${tuple[1]} :: ${tuple[2]} : ?',
      subPrompt: 'Select the word that completes the relationship.',
      options: [
        for (var i = 0; i < 4; i++)
          QuestionOption(id: letters[i], label: shuffled[i]),
      ],
      correctId: letters[correctIndex],
      hint: 'Ask how "${tuple[0]}" relates to "${tuple[1]}".',
      explanation:
          '"${tuple[0]}" pairs with "${tuple[1]}" in the same way "${tuple[2]}" pairs with "${tuple[3]}".',
      generatorName: 'hybrid_verbal_analogy',
      generatorVersion: '3.2.0',
      seed: seed,
      reviewerTag: 'hybrid_5tier_v1',
    );
  }

  static QuestionItem _buildKnowledgeItem({
    required int level,
    required int idx,
    required int seed,
    required String itemId,
    required ({int tier, int subBand, double elo, double irtA, double irtB}) cal,
  }) {
    final rng = SeededRng(seed);
    const factBank = <List<String>>[
      // [Question, Correct, D1, D2, D3, Hint]
      ['Which planet is closest to the Sun?', 'Mercury', 'Venus', 'Mars', 'Earth', 'It has the shortest orbit.'],
      ['How many sides does a hexagon have?', '6', '5', '7', '8', 'Hexa means six in Greek.'],
      ['Which gas do plants absorb for photosynthesis?', 'Carbon dioxide', 'Nitrogen', 'Helium', 'Argon', 'It is written as CO2.'],
      ['What is the boiling point of water at sea level?', '100 °C', '90 °C', '110 °C', '80 °C', 'On the Celsius scale it defines 100.'],
      ['Which instrument measures atmospheric pressure?', 'Barometer', 'Hygrometer', 'Anemometer', 'Voltmeter', 'Baros means weight in Greek.'],
      ['What is the chemical symbol for Gold?', 'Au', 'Ag', 'Gd', 'Go', 'From the Latin word Aurum.'],
      ['Which organ produces insulin in the human body?', 'Pancreas', 'Liver', 'Spleen', 'Kidney', 'Located behind the stomach.'],
      ['Who formulated the three laws of motion?', 'Isaac Newton', 'Albert Einstein', 'Niels Bohr', 'Galileo Galilei', 'Published in Principia (1687).'],
      ['Which prime number follows 29?', '31', '33', '35', '37', 'Check odd numbers right after 29.'],
      ['What is the powerhouse organelle of a eukaryotic cell?', 'Mitochondrion', 'Ribosome', 'Golgi body', 'Lysosome', 'Generates ATP via respiration.'],
      ['Which element has atomic number 6?', 'Carbon', 'Oxygen', 'Nitrogen', 'Boron', 'Basis of organic chemistry.'],
      ['What is the speed of light in vacuum (approx.)?', '300,000 km/s', '150,000 km/s', '30,000 km/s', '3,000 km/s', 'About 3 × 10^8 m/s.'],
      ['In information theory, what unit measures entropy in base-2?', 'Bit', 'Byte', 'Hertz', 'Watt', 'Binary digit.'],
      ['Which constant relates circumference to diameter of a circle?', 'Pi', 'Euler e', 'Phi', 'Planck h', 'Approximately 3.14159.'],
      ['Which theorem proves no general algorithm solves the halting problem?', 'Turing undecidability', 'Bayes rule', 'Fermat last', 'Gauss law', 'Proven by Alan Turing in 1936.'],
      ['What is the SI unit of electrical resistance?', 'Ohm', 'Farad', 'Tesla', 'Henry', 'Named after Georg Simon Ohm.'],
    ];

    final start = ((level - 1) * 3).clamp(0, factBank.length - 4);
    final tuple = factBank[(start + idx) % factBank.length];
    final choices = [tuple[1], tuple[2], tuple[3], tuple[4]];
    final shuffled = rng.shuffled(choices);
    final correctIndex = shuffled.indexOf(tuple[1]);
    final letters = ['A', 'B', 'C', 'D'];

    return QuestionItem(
      itemId: itemId,
      parentBaseId: 'hyb_know_$idx',
      field: CognitiveField.crystallizedKnowledge,
      mechanic: QuestionMechanic.chooseAnswer,
      difficultyTier: cal.tier,
      subBand: cal.subBand,
      eloRating: cal.elo,
      irtA: cal.irtA,
      irtB: cal.irtB,
      prompt: tuple[0],
      options: [
        for (var i = 0; i < 4; i++)
          QuestionOption(id: letters[i], label: shuffled[i]),
      ],
      correctId: letters[correctIndex],
      hint: tuple[5],
      explanation: '${tuple[1]} is the accurate answer.',
      generatorName: 'hybrid_knowledge_pool',
      generatorVersion: '3.2.0',
      seed: seed,
      reviewerTag: 'hybrid_5tier_v1',
    );
  }
}
