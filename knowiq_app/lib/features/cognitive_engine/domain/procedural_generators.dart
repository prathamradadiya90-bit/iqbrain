import '../../../core/utils/seeded_rng.dart';
import '../data/bank_entry.dart';
import 'cognitive_field.dart';
import 'question_item.dart';

/// Deterministic procedural generators for KnowIQ? v3.0 (9 fields, 12 exercise types).
/// Reproducible via generatorName + generatorVersion + seed.
abstract final class ProceduralGenerators {
  static QuestionItem fromCatalogSpec(BankEntry entry) {
    switch (entry.generatorKind) {
      case 'pattern_matrix':
        return generatePatternMatrix(
          tier: entry.tier,
          seed: entry.seed,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      case 'odd_visual':
        return generateVisualOddOneOut(
          tier: entry.tier,
          seed: entry.seed,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      case 'rotate_fold':
        return generateSpatialRotation(
          tier: entry.tier,
          seed: entry.seed,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      case 'memory_flash':
        return generateMemorySpan(
          tier: entry.tier,
          seed: entry.seed,
          reverseOrder: false,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      case 'memory_reverse':
        return generateMemorySpan(
          tier: entry.tier,
          seed: entry.seed,
          reverseOrder: true,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      case 'symbol_hunt':
        return generateSymbolHunt(
          tier: entry.tier,
          seed: entry.seed,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      case 'speed_match':
        return generateProcessingSpeed(
          tier: entry.tier,
          seed: entry.seed,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      case 'number_series':
        return generateNumericalSeries(
          tier: entry.tier,
          seed: entry.seed,
          itemIdOverride: entry.id,
          subBand: entry.subBand,
          eloOverride: entry.elo,
        );
      default:
        return generateNumericalSeries(tier: entry.tier, seed: entry.seed);
    }
  }

  static double _defaultElo(int tier, int subBand) {
    final base = switch (tier.clamp(1, 3)) {
      1 => 840.0,
      2 => 1110.0,
      _ => 1400.0,
    };
    return base + (subBand.clamp(1, 3) - 1) * 80.0;
  }

  static QuestionItem generateNumericalSeries({
    required int tier,
    required int seed,
    String? itemIdOverride,
    int subBand = 1,
    double? eloOverride,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    final start = 2 + rng.nextInt(14);
    final step = 2 + rng.nextInt(5 + t * 2);
    late final List<int> seq;
    late final int answer;
    late final String ruleDesc;
    late final String ruleDescHi;

    if (t == 1) {
      final dir = rng.nextInt(3) == 0 ? -1 : 1;
      final baseStart = dir < 0 ? start + step * 5 : start;
      seq = List.generate(4, (i) => baseStart + dir * i * step);
      answer = baseStart + dir * 4 * step;
      ruleDesc = dir > 0
          ? 'Each number increases by +$step.'
          : 'Each number decreases by $step.';
      ruleDescHi = dir > 0
          ? 'प्रत्येक संख्या में +$step बढ़ रहा है।'
          : 'प्रत्येक संख्या में $step घट रहा है।';
    } else if (t == 2) {
      if (rng.nextInt(2) == 0) {
        final mult = 2;
        final add = 1 + rng.nextInt(4);
        seq = [start];
        for (var i = 0; i < 3; i++) {
          seq.add(seq.last * mult + add);
        }
        answer = seq.last * mult + add;
        ruleDesc = 'Multiply the previous number by $mult and add $add.';
        ruleDescHi = 'पिछली संख्या को $mult से गुणा करके $add जोड़ें।';
      } else {
        // Growing step +d, +2d, +3d, +4d
        seq = [start];
        for (var i = 1; i <= 3; i++) {
          seq.add(seq.last + i * step);
        }
        answer = seq.last + 4 * step;
        ruleDesc =
            'The gap grows by +$step each step (+$step, +${2 * step}, +${3 * step}, +${4 * step}).';
        ruleDescHi =
            'हर कदम पर अंतर +$step बढ़ता है (+$step, +${2 * step}, +${3 * step}, +${4 * step})।';
      }
    } else {
      // Alternating or Fibonacci-like / square offset
      if (rng.nextInt(2) == 0) {
        final a = 2 + rng.nextInt(5);
        final b = a + 2 + rng.nextInt(5);
        seq = [a, b, a + b, b + (a + b)];
        answer = seq[2] + seq[3];
        ruleDesc = 'Each term equals the sum of the two previous terms.';
        ruleDescHi = 'प्रत्येक संख्या पिछली दो संख्याओं का योग है।';
      } else {
        final add = 1 + rng.nextInt(5);
        seq = [start, start + step, start + step * 3, start + step * 6];
        answer = start + step * 10;
        if (add > 0) {
          // triangular step * step
          ruleDesc =
              'Differences increase by +$step each step (+$step, +${2 * step}, +${3 * step}, +${4 * step}).';
          ruleDescHi =
              'अंतर हर कदम में +$step बढ़ता है (+$step, +${2 * step}, +${3 * step}, +${4 * step})।';
        }
      }
    }

    final distractors = <int>{
      answer - step,
      answer + step,
      answer + 2,
      answer - 2,
      answer + 4,
    }..remove(answer);
    final opts = [answer, ...distractors.take(3)]..sort();

    return QuestionItem(
      itemId: itemIdOverride ?? 'gen_num_t${t}_$seed',
      parentBaseId: itemIdOverride ?? 'gen_num_base_t$t',
      field: CognitiveField.quantitativeReasoning,
      mechanic: QuestionMechanic.numberSeries,
      difficultyTier: t,
      subBand: subBand,
      eloRating: eloOverride ?? _defaultElo(t, subBand),
      irtA: 1.25,
      irtB: (t - 2) * 0.85,
      prompt: 'What number comes next?',
      promptHi: 'अगली संख्या क्या होगी?',
      subPrompt: '${seq.join('   •   ')}   •   ?',
      options: [
        for (final val in opts)
          QuestionOption(id: 'opt_$val', label: '$val'),
      ],
      correctId: 'opt_$answer',
      hint: 'Compare the difference or ratio between consecutive numbers.',
      hintHi: 'लगातार संख्याओं के बीच के अंतर या गुणन को देखें।',
      explanation: '$ruleDesc Therefore the next number is $answer.',
      explanationHi: '$ruleDescHi इसलिए अगली संख्या $answer है।',
      preserveOptionOrder: true,
      generatorName: 'number_series',
      seed: seed,
    );
  }

  static QuestionItem generatePatternMatrix({
    required int tier,
    required int seed,
    String? itemIdOverride,
    int subBand = 1,
    double? eloOverride,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    final shapes = rng.shuffled(ShapeKind.values).take(3).toList();
    final rotStep = t >= 2 ? 90 : 0;

    final cells = <VisualCell?>[];
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        if (row == 2 && col == 2) {
          cells.add(null);
        } else {
          cells.add(VisualCell(
            shape: shapes[row],
            count: col + 1,
            rotationDeg: col * rotStep,
            striped: t >= 3 && ((row + col) % 2 == 1),
          ));
        }
      }
    }

    final correct = VisualCell(
      shape: shapes[2],
      count: 3,
      rotationDeg: 2 * rotStep,
      striped: t >= 3 && ((2 + 2) % 2 == 1),
    );

    final candidates = <VisualCell>[
      correct,
      VisualCell(
        shape: shapes[2],
        count: 2,
        rotationDeg: 2 * rotStep,
        striped: correct.striped,
      ),
      VisualCell(
        shape: shapes[0],
        count: 3,
        rotationDeg: 2 * rotStep,
        striped: correct.striped,
      ),
      VisualCell(
        shape: shapes[2],
        count: 3,
        rotationDeg: (2 * rotStep + 90) % 360,
        striped: !correct.striped,
      ),
    ];

    final shuffled = rng.shuffled(candidates);
    const labels = ['A', 'B', 'C', 'D'];
    var correctId = 'A';
    final options = <QuestionOption>[];
    for (var i = 0; i < shuffled.length; i++) {
      final c = shuffled[i];
      if (c.shape == correct.shape &&
          c.count == correct.count &&
          c.rotationDeg == correct.rotationDeg &&
          c.striped == correct.striped) {
        correctId = labels[i];
      }
      options.add(QuestionOption(
        id: labels[i],
        label:
            '${c.count}x ${c.shape.name} ${c.rotationDeg}° ${c.striped ? "striped" : "solid"}',
        visual: c,
      ));
    }

    return QuestionItem(
      itemId: itemIdOverride ?? 'gen_mat_t${t}_$seed',
      parentBaseId: itemIdOverride ?? 'gen_mat_base_t$t',
      field: CognitiveField.fluidReasoning,
      mechanic: QuestionMechanic.completePattern,
      difficultyTier: t,
      subBand: subBand,
      eloRating: eloOverride ?? _defaultElo(t, subBand),
      irtA: 1.35,
      irtB: (t - 2) * 0.85,
      prompt: 'Which tile completes the pattern?',
      promptHi: 'कौन-सी टाइल इस पैटर्न को पूरा करती है?',
      matrixCells: cells,
      options: options,
      correctId: correctId,
      hint: 'Check which shape belongs in Row 3 and how many copies appear in Column 3.',
      hintHi: 'तीसरी पंक्ति की आकृति और तीसरे स्तंभ की संख्या देखें।',
      explanation:
          'Each row keeps one shape (${shapes[2].name} on Row 3) and counts 1, 2, 3 left to right.',
      explanationHi:
          'हर पंक्ति में एक ही आकृति है और बाएँ से दाएँ संख्या 1, 2, 3 बढ़ती है।',
      generatorName: 'pattern_matrix',
      seed: seed,
    );
  }

  static QuestionItem generateVisualOddOneOut({
    required int tier,
    required int seed,
    String? itemIdOverride,
    int subBand = 1,
    double? eloOverride,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    final allShapes = rng.shuffled(ShapeKind.values);
    final commonShape = allShapes[0];
    final outlierShape = allShapes[1];
    final commonCount = 1 + (t >= 2 ? rng.nextInt(2) : 0);
    final commonStriped = t == 3 && rng.nextInt(2) == 0;

    final outlierIdx = rng.nextInt(4);
    const ids = ['A', 'B', 'C', 'D'];
    final options = <QuestionOption>[];
    for (var i = 0; i < 4; i++) {
      final isOutlier = i == outlierIdx;
      final cell = VisualCell(
        shape: isOutlier ? outlierShape : commonShape,
        count: isOutlier && t == 3 ? commonCount + 1 : commonCount,
        rotationDeg: (i * 90) % 360,
        striped: commonStriped,
      );
      options.add(QuestionOption(
        id: ids[i],
        label: '${cell.count}x ${cell.shape.name} (${cell.rotationDeg}°)',
        visual: cell,
      ));
    }

    return QuestionItem(
      itemId: itemIdOverride ?? 'gen_odd_t${t}_$seed',
      parentBaseId: itemIdOverride ?? 'gen_odd_base_t$t',
      field: CognitiveField.fluidReasoning,
      mechanic: QuestionMechanic.oddOneOut,
      difficultyTier: t,
      subBand: subBand,
      eloRating: eloOverride ?? _defaultElo(t, subBand),
      irtA: 1.2,
      irtB: (t - 2) * 0.8,
      prompt: 'Tap the tile that does not belong.',
      promptHi: 'वह टाइल चुनें जो बाकी से अलग है।',
      options: options,
      correctId: ids[outlierIdx],
      hint: 'Compare the shape family across all four tiles regardless of rotation.',
      hintHi: 'घुमाव के अलावा सभी टाइलों की मुख्य आकृति की तुलना करें।',
      explanation:
          'Three tiles show ${commonShape.name}; only ${ids[outlierIdx]} uses ${outlierShape.name}.',
      explanationHi:
          'तीन टाइलों में एक जैसी आकृति है; केवल ${ids[outlierIdx]} अलग आकृति की है।',
      generatorName: 'odd_visual',
      seed: seed,
    );
  }

  static QuestionItem generateMemorySpan({
    required int tier,
    required int seed,
    required bool reverseOrder,
    String? itemIdOverride,
    int subBand = 1,
    double? eloOverride,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    final spanLength = (2 + t + (subBand >= 2 ? 1 : 0)).clamp(3, 6);
    const symbols = ['A', 'E', 'H', 'K', 'M', 'N', 'R', 'T', '2', '4', '7', '9'];
    final chosen = rng.shuffled(symbols).take(spanLength).toList();
    final target = reverseOrder ? chosen.reversed.toList() : chosen;
    final targetStr = target.join('  ');

    final swaps = <String>{targetStr};
    for (var k = 0; k < 50 && swaps.length < 4; k++) {
      final copy = rng.shuffled(target);
      swaps.add(copy.join('  '));
    }

    final optStrings = rng.shuffled(swaps);
    const ids = ['A', 'B', 'C', 'D'];
    var correctId = 'A';
    final options = <QuestionOption>[];
    for (var i = 0; i < optStrings.length; i++) {
      if (optStrings[i] == targetStr) correctId = ids[i];
      options.add(QuestionOption(id: ids[i], label: optStrings[i]));
    }

    return QuestionItem(
      itemId: itemIdOverride ??
          'gen_mem_${reverseOrder ? "rev" : "flash"}_t${t}_$seed',
      parentBaseId: itemIdOverride ??
          'gen_mem_${reverseOrder ? "rev" : "flash"}_base_t$t',
      field: CognitiveField.workingMemory,
      mechanic: reverseOrder
          ? QuestionMechanic.reverseOrder
          : QuestionMechanic.memoryFlash,
      difficultyTier: t,
      subBand: subBand,
      eloRating: eloOverride ?? _defaultElo(t, subBand),
      irtA: 1.2,
      irtB: (t - 2) * 0.8,
      prompt: reverseOrder
          ? 'Rebuild the flashed sequence in REVERSE order:'
          : 'Recall the flashed sequence in the EXACT order:',
      promptHi: reverseOrder
          ? 'दिखाए गए क्रम को उल्टे (REVERSE) क्रम में बनाएँ:'
          : 'दिखाए गए क्रम को बिल्कुल उसी क्रम में याद रखें:',
      memoryTokens: chosen,
      options: options,
      correctId: correctId,
      hint: reverseOrder
          ? 'Say the sequence softly, then start from the last symbol you saw.'
          : 'Group the symbols in pairs as they flash.',
      hintHi: reverseOrder
          ? 'क्रम को मन में दोहराएँ और आखिरी प्रतीक से शुरुआत करें।'
          : 'प्रतीकों को दो-दो के जोड़े में याद करें।',
      explanation:
          'Shown sequence was ${chosen.join(' ')}; ${reverseOrder ? "reversed" : "exact"} order is $targetStr.',
      explanationHi:
          'दिखाया गया क्रम ${chosen.join(' ')} था; सही उत्तर $targetStr है।',
      generatorName: reverseOrder ? 'memory_reverse' : 'memory_flash',
      seed: seed,
    );
  }

  static QuestionItem generateProcessingSpeed({
    required int tier,
    required int seed,
    String? itemIdOverride,
    int subBand = 1,
    double? eloOverride,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    const glyphs = ['K', 'M', 'P', 'R', 'T', 'X'];
    final mapOrder = rng.shuffled(glyphs);
    final legend = <String, int>{
      for (var i = 0; i < mapOrder.length; i++) mapOrder[i]: i + 1,
    };
    final queryLen = t >= 2 ? 4 : 3;
    final query = List.generate(
      queryLen,
      (_) => mapOrder[rng.nextInt(mapOrder.length)],
    );
    final answer = query.map((g) => legend[g]).join('-');

    final distractors = <String>{answer};
    while (distractors.length < 4) {
      final mutated = List.generate(
        queryLen,
        (i) => (i == rng.nextInt(queryLen))
            ? 1 + rng.nextInt(mapOrder.length)
            : legend[query[i]]!,
      ).join('-');
      distractors.add(mutated);
    }

    final optLabels = rng.shuffled(distractors);
    const ids = ['A', 'B', 'C', 'D'];
    var correctId = 'A';
    final options = <QuestionOption>[];
    for (var i = 0; i < optLabels.length; i++) {
      if (optLabels[i] == answer) correctId = ids[i];
      options.add(QuestionOption(id: ids[i], label: optLabels[i]));
    }

    final legendStr = legend.entries.map((e) => '${e.key}=${e.value}').join('   ');
    return QuestionItem(
      itemId: itemIdOverride ?? 'gen_spd_t${t}_$seed',
      parentBaseId: itemIdOverride ?? 'gen_spd_base_t$t',
      field: CognitiveField.processingSpeed,
      mechanic: QuestionMechanic.chooseAnswer,
      difficultyTier: t,
      subBand: subBand,
      eloRating: eloOverride ?? _defaultElo(t, subBand),
      irtA: 1.15,
      irtB: (t - 2) * 0.8,
      prompt: 'Match quickly & accurately: ${query.join('  ')}',
      promptHi: 'कुंजी से तेज़ी से मिलान करें: ${query.join('  ')}',
      subPrompt: 'Key:  $legendStr',
      subPromptHi: 'कुंजी:  $legendStr',
      options: options,
      correctId: correctId,
      hint: 'Check the first and last numbers first to eliminate wrong options fast.',
      hintHi: 'पहले और आखिरी अंक की जाँच करके गलत विकल्प हटाएँ।',
      explanation: 'Mapping ${query.join(' ')} with the key produces $answer.',
      explanationHi: '${query.join(' ')} का कुंजी से मिलान $answer बनता है।',
      generatorName: 'speed_match',
      seed: seed,
    );
  }

  /// Exercise 8: Symbol Hunt — tap all matching symbols or count exact targets fast.
  static QuestionItem generateSymbolHunt({
    required int tier,
    required int seed,
    String? itemIdOverride,
    int subBand = 1,
    double? eloOverride,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    const symbols = ['★', '▲', '●', '◆', '■', '✦'];
    final target = symbols[rng.nextInt(symbols.length)];
    final others = symbols.where((s) => s != target).toList();
    final gridLen = t == 1 ? 9 : (t == 2 ? 12 : 16);
    final targetCount = 2 + rng.nextInt(t + 2);
    final grid = <String>[
      for (var i = 0; i < targetCount; i++) target,
      for (var i = targetCount; i < gridLen; i++)
        others[rng.nextInt(others.length)],
    ];
    final shuffledGrid = rng.shuffled(grid);

    return QuestionItem(
      itemId: itemIdOverride ?? 'gen_hunt_t${t}_$seed',
      parentBaseId: itemIdOverride ?? 'gen_hunt_base_t$t',
      field: CognitiveField.processingSpeed,
      mechanic: QuestionMechanic.symbolHunt,
      difficultyTier: t,
      subBand: subBand,
      eloRating: eloOverride ?? _defaultElo(t, subBand),
      irtA: 1.15,
      irtB: (t - 2) * 0.8,
      prompt: 'Symbol hunt: Tap every $target in the grid.',
      promptHi: 'प्रतीक खोज: ग्रिड में सभी $target पर टैप करें।',
      subPrompt: 'Target: $target  ($targetCount matches)',
      subPromptHi: 'लक्ष्य: $target  ($targetCount मिलान)',
      targetSymbol: target,
      huntGrid: shuffledGrid,
      options: [
        QuestionOption(id: 'DONE', label: '$targetCount'),
      ],
      correctId: 'DONE',
      hint: 'Scan row by row from left to right so you do not miss any.',
      hintHi: 'बाएँ से दाएँ हर पंक्ति को क्रम से देखें।',
      explanation: 'There are exactly $targetCount copies of $target in the grid.',
      explanationHi: 'ग्रिड में कुल $targetCount बार $target मौजूद है।',
      generatorName: 'symbol_hunt',
      seed: seed,
    );
  }

  /// Exercise 9: Rotate and fold — mental rotation in 90-degree steps.
  static QuestionItem generateSpatialRotation({
    required int tier,
    required int seed,
    String? itemIdOverride,
    int subBand = 1,
    double? eloOverride,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    const asymmetricShapes = [
      ShapeKind.triangle,
      ShapeKind.square,
      ShapeKind.circle,
    ];
    final shape = asymmetricShapes[rng.nextInt(asymmetricShapes.length)];
    final baseRot = (rng.nextInt(4) * 90) % 360;
    final striped = t >= 2 && rng.nextInt(2) == 0;

    final int deltaDeg;
    final String turnLabel;
    final String turnLabelHi;
    if (t >= 3 && rng.nextInt(2) == 0) {
      deltaDeg = 270;
      turnLabel = '90° counter-clockwise (270° clockwise)';
      turnLabelHi = '90° वामावर्त (घड़ी की उल्टी दिशा)';
    } else if (rng.nextInt(2) == 0) {
      deltaDeg = 90;
      turnLabel = '90° clockwise';
      turnLabelHi = '90° दक्षिणावर्त (घड़ी की दिशा)';
    } else {
      deltaDeg = 180;
      turnLabel = '180° half-turn';
      turnLabelHi = '180° आधा घुमाव';
    }

    final targetRot = (baseRot + deltaDeg) % 360;
    final stimulus = VisualCell(
      shape: shape,
      count: 1,
      rotationDeg: baseRot,
      striped: striped,
    );

    final angles = rng.shuffled([0, 90, 180, 270]);
    const ids = ['A', 'B', 'C', 'D'];
    var correctId = 'A';
    final options = <QuestionOption>[];
    for (var i = 0; i < angles.length; i++) {
      final rot = angles[i];
      if (rot == targetRot) correctId = ids[i];
      options.add(
        QuestionOption(
          id: ids[i],
          label: '$rot°',
          visual: VisualCell(
            shape: shape,
            count: 1,
            rotationDeg: rot,
            striped: striped,
          ),
        ),
      );
    }

    return QuestionItem(
      itemId: itemIdOverride ?? 'gen_spa_t${t}_$seed',
      parentBaseId: itemIdOverride ?? 'gen_spa_base_t$t',
      field: CognitiveField.visualSpatial,
      mechanic: QuestionMechanic.rotateAndFold,
      difficultyTier: t,
      subBand: subBand,
      eloRating: eloOverride ?? _defaultElo(t, subBand),
      irtA: 1.25,
      irtB: (t - 2) * 0.85,
      prompt: 'Mentally rotate this tile $turnLabel.',
      promptHi: 'इस टाइल को मन में $turnLabelHi घुमाएँ।',
      subPrompt: 'Track the pointed tip or marker notch as it turns.',
      subPromptHi: 'ऊपरी नोक या निशान को घूमते हुए देखें।',
      stimulusVisual: stimulus,
      options: options,
      correctId: correctId,
      hint: 'Follow where the top tip or edge notch lands after $turnLabel.',
      hintHi: 'देखें कि घुमाने के बाद निशान किस दिशा में जाता है।',
      explanation:
          'Starting at $baseRot° and rotating $turnLabel lands at $targetRot°.',
      explanationHi: '$baseRot° से $turnLabelHi घुमाने पर आकृति $targetRot° पर आती है।',
      generatorName: 'rotate_fold',
      seed: seed,
    );
  }

  /// Paired Long-Term Retrieval anchor + delayed recall pair.
  static ({QuestionItem anchor, QuestionItem recall}) generatePairedRecall({
    required int tier,
    required int seed,
  }) {
    final t = tier.clamp(1, 3);
    final rng = SeededRng(seed);
    const cues = [
      'Amber Sun',
      'River Stone',
      'North Star',
      'Silver Leaf',
      'Cedar Boat',
      'Copper Bell',
    ];
    const targets = [
      'Harbor',
      'Lantern',
      'Compass',
      'Canyon',
      'Meadow',
      'Beacon',
      'Timber',
      'Summit',
    ];

    final shuffledCues = rng.shuffled(cues);
    final shuffledTargets = rng.shuffled(targets);
    final pairCount = t >= 2 ? 3 : 2;
    final cueWord = shuffledCues.first;
    final linkedWord = shuffledTargets.first;

    final pairSummary = List.generate(
      pairCount,
      (i) => '${shuffledCues[i]}  :  ${shuffledTargets[i]}',
    ).join('\n');

    final distractors = shuffledTargets.take(4).toList();
    const ids = ['A', 'B', 'C', 'D'];

    final anchorOptsRaw = rng.shuffled(distractors);
    var anchorCorrectId = 'A';
    final anchorOptions = <QuestionOption>[];
    for (var i = 0; i < anchorOptsRaw.length; i++) {
      if (anchorOptsRaw[i] == linkedWord) anchorCorrectId = ids[i];
      anchorOptions.add(QuestionOption(id: ids[i], label: anchorOptsRaw[i]));
    }

    final recallOptsRaw = rng.shuffled(distractors);
    var recallCorrectId = 'A';
    final recallOptions = <QuestionOption>[];
    for (var i = 0; i < recallOptsRaw.length; i++) {
      if (recallOptsRaw[i] == linkedWord) recallCorrectId = ids[i];
      recallOptions.add(QuestionOption(id: ids[i], label: recallOptsRaw[i]));
    }

    final anchor = QuestionItem(
      itemId: 'gen_ltr_enc_t${t}_$seed',
      parentBaseId: 'gen_ltr_enc_base_t$t',
      field: CognitiveField.longTermRetrieval,
      mechanic: QuestionMechanic.chooseAnswer,
      difficultyTier: t,
      eloRating: _defaultElo(t, 1) - 60,
      irtA: 0.95,
      irtB: -0.9,
      prompt: 'Memory Anchor: Lock in the partner word for "$cueWord".',
      promptHi: 'स्मृति जोड़ी: "$cueWord" का साथी शब्द याद रखें।',
      subPrompt: 'Remember for the end of this session:\n$pairSummary',
      subPromptHi: 'सत्र के अंत के लिए याद रखें:\n$pairSummary',
      options: anchorOptions,
      correctId: anchorCorrectId,
      hint: 'Picture "$cueWord" physically sitting beside "$linkedWord".',
      hintHi: '"$cueWord" और "$linkedWord" की एक साथ कल्पना करें।',
      explanation:
          'Anchored: "$cueWord" pairs with "$linkedWord". You will recall it later.',
      explanationHi: 'जोड़ी पक्की हुई: "$cueWord" — "$linkedWord"।',
      generatorName: 'paired_recall',
      seed: seed,
    );

    final recall = QuestionItem(
      itemId: 'gen_ltr_rec_t${t}_$seed',
      parentBaseId: 'gen_ltr_rec_base_t$t',
      field: CognitiveField.longTermRetrieval,
      mechanic: QuestionMechanic.chooseAnswer,
      difficultyTier: t,
      eloRating: _defaultElo(t, 2),
      irtA: 1.4,
      irtB: (t - 2) * 0.8,
      prompt: 'Delayed Recall: Which word partnered with "$cueWord"?',
      promptHi: 'विलंबित स्मरण: "$cueWord" की जोड़ी किस शब्द के साथ थी?',
      subPrompt: 'Retrieve from your opening Memory Anchor.',
      subPromptHi: 'सत्र की शुरुआत में देखी गई जोड़ी को याद करें।',
      options: recallOptions,
      correctId: recallCorrectId,
      hint: 'Revisit the mental picture you formed at the start of the session.',
      hintHi: 'सत्र के शुरू में बनाई गई मानसिक छवि को याद करें।',
      explanation:
          'At the start of this session, "$cueWord" was paired with "$linkedWord".',
      explanationHi:
          'सत्र की शुरुआत में "$cueWord" की जोड़ी "$linkedWord" के साथ थी।',
      generatorName: 'paired_recall',
      seed: seed,
    );

    return (anchor: anchor, recall: recall);
  }

  /// Generates very hard multi-step Mega Task / Escalated IQ & Arithmetic puzzles
  /// unlocked after playing multiple sessions or on Mega Task path nodes.
  static QuestionItem generateMegaComplexChallenge({
    required int complexityLevel,
    required int seed,
  }) {
    final rng = SeededRng(seed);
    final mode = (seed + complexityLevel) % 4;
    final scale = complexityLevel.clamp(1, 5);

    if (mode == 0) {
      // Coupled symbolic arithmetic equation
      final sq = 3 + rng.nextInt(6 + scale);
      final diff = 2 + rng.nextInt(4 + scale);
      final tri = sq + diff;
      final sum = tri * 2 + sq;
      final ans = tri * sq;
      final dists = <int>{ans, ans + tri, ans - sq, ans + diff * 2}..remove(ans);
      final opts = [ans, ...dists.take(3)]..sort();
      return QuestionItem(
        itemId: 'mega_sym_c${scale}_$seed',
        parentBaseId: 'mega_sym_$seed',
        field: CognitiveField.quantitativeReasoning,
        mechanic: QuestionMechanic.numberSeries,
        difficultyTier: 3,
        subBand: 3,
        eloRating: 1580.0 + scale * 30,
        irtA: 1.65,
        irtB: 1.85,
        prompt:
            'Complex Arithmetic: If ▲ + ▲ + ■ = $sum and ▲ = ■ + $diff, what is ▲ × ■?',
        promptHi:
            'जटिल अंकगणित: यदि ▲ + ▲ + ■ = $sum और ▲ = ■ + $diff, तो ▲ × ■ क्या होगा?',
        subPrompt: 'Solve for ■ first, then find ▲ × ■',
        options: [for (final v in opts) QuestionOption(id: 'opt_$v', label: '$v')],
        correctId: 'opt_$ans',
        hint: 'Substitute ▲ = ■ + $diff into ▲ + ▲ + ■ = $sum so 3■ + ${2 * diff} = $sum.',
        hintHi: 'समीकरण में ▲ = ■ + $diff रखें ताकि 3■ + ${2 * diff} = $sum बने।',
        explanation:
            '3■ + ${2 * diff} = $sum ⇒ ■ = $sq, ▲ = $tri. Therefore ▲ × ■ = $ans.',
        explanationHi:
            '■ = $sq और ▲ = $tri मिलता है, इसलिए ▲ × ■ = $ans।',
        preserveOptionOrder: true,
        generatorName: 'mega_complex',
        seed: seed,
      );
    } else if (mode == 1) {
      // Chained multi-operation calculation
      final a = 11 + rng.nextInt(8 + scale * 2);
      final b = 4 + rng.nextInt(4 + scale);
      final c = 6 + rng.nextInt(5 + scale);
      final d = 3 + rng.nextInt(4);
      final e = 13 + rng.nextInt(15);
      final ans = (a * b) - (c * d) + e;
      final dists = <int>{ans, ans + 4, ans - 6, ans + 10}..remove(ans);
      final opts = [ans, ...dists.take(3)]..sort();
      return QuestionItem(
        itemId: 'mega_chain_c${scale}_$seed',
        parentBaseId: 'mega_chain_$seed',
        field: CognitiveField.quantitativeReasoning,
        mechanic: QuestionMechanic.chooseAnswer,
        difficultyTier: 3,
        subBand: 3,
        eloRating: 1560.0 + scale * 25,
        irtA: 1.55,
        irtB: 1.75,
        prompt: 'Compute carefully without a calculator:',
        promptHi: 'बिना कैलकुलेटर के सटीक गणना करें:',
        subPrompt: '($a × $b) − ($c × $d) + $e = ?',
        options: [for (final v in opts) QuestionOption(id: 'opt_$v', label: '$v')],
        correctId: 'opt_$ans',
        hint: 'Evaluate both multiplications first before subtracting and adding.',
        hintHi: 'पहले दोनों गुणा हल करें, फिर घटाव और जोड़ करें।',
        explanation:
            '${a * b} − ${c * d} + $e = ${(a * b) - (c * d)} + $e = $ans.',
        explanationHi: '${a * b} − ${c * d} + $e = $ans।',
        preserveOptionOrder: true,
        generatorName: 'mega_complex',
        seed: seed,
      );
    } else if (mode == 2) {
      // Dual-order series: x2 + 1, x2 + 2, x2 + 3, x2 + 4
      final s0 = 2 + rng.nextInt(5);
      final s1 = s0 * 2 + 1;
      final s2 = s1 * 2 + 2;
      final s3 = s2 * 2 + 3;
      final ans = s3 * 2 + 4;
      final dists = <int>{ans, ans - 2, ans + 2, s3 * 2 + 1}..remove(ans);
      final opts = [ans, ...dists.take(3)]..sort();
      return QuestionItem(
        itemId: 'mega_series_c${scale}_$seed',
        parentBaseId: 'mega_series_$seed',
        field: CognitiveField.fluidReasoning,
        mechanic: QuestionMechanic.numberSeries,
        difficultyTier: 3,
        subBand: 3,
        eloRating: 1620.0 + scale * 25,
        irtA: 1.7,
        irtB: 1.95,
        prompt: 'Complex Pattern: Find the next number in this multi-rule series:',
        promptHi: 'जटिल पैटर्न: इस बहु-नियम श्रृंखला में अगली संख्या खोजें:',
        subPrompt: '$s0  ·  $s1  ·  $s2  ·  $s3  ·  ?',
        options: [for (final v in opts) QuestionOption(id: 'opt_$v', label: '$v')],
        correctId: 'opt_$ans',
        hint: 'Double each term, then notice what extra amount is added each time (+1, +2, +3...).',
        hintHi: 'हर संख्या को दोगुना करें और देखें कि हर बार +1, +2, +3 कैसे जुड़ रहा है।',
        explanation:
            'Rule is ×2 + step: ($s0×2+1=$s1), ($s1×2+2=$s2), ($s2×2+3=$s3), ($s3×2+4=$ans).',
        explanationHi: 'नियम है ×2 + बढ़ता अंक: $s3 × 2 + 4 = $ans।',
        preserveOptionOrder: true,
        generatorName: 'mega_complex',
        seed: seed,
      );
    } else {
      // 4-entity multi-constraint deduction
      const names = ['Aarav', 'Diya', 'Kabir', 'Meera'];
      final order = rng.shuffled(names); // [1st, 2nd, 3rd, 4th]
      final first = order[0];
      final second = order[1];
      final third = order[2];
      final fourth = order[3];
      return QuestionItem(
        itemId: 'mega_logic_c${scale}_$seed',
        parentBaseId: 'mega_logic_$seed',
        field: CognitiveField.logicalAbstract,
        mechanic: QuestionMechanic.quickLogic,
        difficultyTier: 3,
        subBand: 3,
        eloRating: 1600.0 + scale * 25,
        irtA: 1.6,
        irtB: 1.85,
        prompt:
            'Complex Deduction: Four finalists sit in seats 1 to 4. $third sits right after $second. $first is NOT next to $third and sits before $second. $fourth sits last. Who sits in Seat 2?',
        promptHi:
            'जटिल तर्क: 4 खिलाड़ी सीट 1 से 4 पर हैं। $third, $second के ठीक बाद है। $first, $third के पास नहीं और $second से पहले है। $fourth आखिरी है। सीट 2 पर कौन है?',
        options: [
          for (var i = 0; i < 4; i++)
            QuestionOption(id: String.fromCharCode(65 + i), label: order[i]),
        ],
        correctId: 'B',
        hint: 'Place $fourth at Seat 4, then check the $second–$third pair.',
        hintHi: 'पहले $fourth को सीट 4 पर रखें, फिर $second–$third जोड़ी देखें।',
        explanation:
            'Order from Seat 1 to 4 is $first, $second, $third, $fourth — so $second sits in Seat 2.',
        explanationHi:
            'सीट 1 से 4 का क्रम $first, $second, $third, $fourth है, अतः सीट 2 पर $second है।',
        generatorName: 'mega_complex',
        seed: seed,
      );
    }
  }
}

/// Deterministic session builder enforcing 30-day (or 14-day for heavy users)
/// exposure exclusion and shuffled options (Section 5.3).
abstract final class SessionShuffler {
  /// Filters [pool] to items outside the 30-day (or 14-day fallback) exposure
  /// cooldown, returning the unfiltered pool only if too few items remain.
  static List<QuestionItem> filterByCooldown({
    required List<QuestionItem> pool,
    required Map<String, DateTime> exposureHistory,
    required DateTime now,
    required int minCount,
    bool relaxTo14Days = false,
  }) {
    final cutoffDays = relaxTo14Days ? 14 : 30;
    final cutoff = now.subtract(Duration(days: cutoffDays));

    var fresh = pool
        .where((item) {
          final seen = exposureHistory[item.parentBaseId];
          return seen == null || seen.isBefore(cutoff);
        })
        .toList();

    if (fresh.length < minCount && !relaxTo14Days) {
      final fallbackCutoff = now.subtract(const Duration(days: 14));
      fresh = pool
          .where((item) {
            final seen = exposureHistory[item.parentBaseId];
            return seen == null || seen.isBefore(fallbackCutoff);
          })
          .toList();
    }

    return fresh.length >= minCount ? fresh : List<QuestionItem>.from(pool);
  }

  static List<QuestionItem> buildSession({
    required List<QuestionItem> pool,
    required Map<String, DateTime> exposureHistory,
    required DateTime now,
    required int seed,
    required int count,
    bool relaxTo14Days = false,
  }) {
    final rng = SeededRng(seed);
    final source = filterByCooldown(
      pool: pool,
      exposureHistory: exposureHistory,
      now: now,
      minCount: count,
      relaxTo14Days: relaxTo14Days,
    );
    final selected = _pickMechanicDiverseSubset(source, count: count, seed: seed);
    final ordered = diversifyMechanicSequence(selected, seed: seed + 31);

    return ordered.map((item) {
      if (item.preserveOptionOrder || item.options.length <= 1) return item;
      return QuestionItem(
        itemId: item.itemId,
        parentBaseId: item.parentBaseId,
        field: item.field,
        mechanic: item.mechanic,
        difficultyTier: item.difficultyTier,
        subBand: item.subBand,
        eloRating: item.eloRating,
        irtA: item.irtA,
        irtB: item.irtB,
        prompt: item.prompt,
        promptHi: item.promptHi,
        subPrompt: item.subPrompt,
        subPromptHi: item.subPromptHi,
        matrixCells: item.matrixCells,
        stimulusVisual: item.stimulusVisual,
        memoryTokens: item.memoryTokens,
        audioContour: item.audioContour,
        matchingPairs: item.matchingPairs,
        acceptedAnswers: item.acceptedAnswers,
        targetSymbol: item.targetSymbol,
        huntGrid: item.huntGrid,
        options: rng.shuffled(item.options),
        correctId: item.correctId,
        hint: item.hint,
        hintHi: item.hintHi,
        explanation: item.explanation,
        explanationHi: item.explanationHi,
        preserveOptionOrder: item.preserveOptionOrder,
        generatorName: item.generatorName,
        generatorVersion: item.generatorVersion,
        seed: item.seed,
        reviewerTag: item.reviewerTag,
      );
    }).toList();
  }

  /// Selects up to [count] items across distinct [QuestionMechanic] buckets
  /// when available, falling back cleanly if a pool has few or one mechanic.
  static List<QuestionItem> _pickMechanicDiverseSubset(
    List<QuestionItem> source, {
    required int count,
    required int seed,
  }) {
    if (source.length <= count) return SeededRng(seed).shuffled(source);
    final rng = SeededRng(seed);
    final shuffled = rng.shuffled(source);
    final buckets = <QuestionMechanic, List<QuestionItem>>{};
    for (final item in shuffled) {
      buckets.putIfAbsent(item.mechanic, () => []).add(item);
    }
    final keys = rng.shuffled(buckets.keys.toList());
    final picked = <QuestionItem>[];
    var round = 0;
    while (picked.length < count) {
      var addedInRound = false;
      for (final mech in keys) {
        final list = buckets[mech]!;
        if (round < list.length) {
          picked.add(list[round]);
          addedInRound = true;
          if (picked.length >= count) break;
        }
      }
      if (!addedInRound) break;
      round++;
    }
    return picked;
  }

  /// Interleaves [items] so back-to-back exercises avoid repeating the same
  /// [QuestionMechanic] whenever alternatives remain. When [preserveGentleEloSlope]
  /// is true, picks the lowest-Elo non-repeating candidate next to keep the ramp gentle.
  static List<QuestionItem> diversifyMechanicSequence(
    List<QuestionItem> items, {
    required int seed,
    bool preserveGentleEloSlope = false,
  }) {
    if (items.length <= 1) return List<QuestionItem>.from(items);
    final remaining = preserveGentleEloSlope
        ? (List<QuestionItem>.from(items)
          ..sort((a, b) => a.eloRating.compareTo(b.eloRating)))
        : SeededRng(seed).shuffled(items);

    final out = <QuestionItem>[];
    QuestionMechanic? lastMechanic;

    while (remaining.isNotEmpty) {
      int chosenIdx = -1;
      if (preserveGentleEloSlope) {
        for (var i = 0; i < remaining.length; i++) {
          if (remaining[i].mechanic != lastMechanic) {
            chosenIdx = i;
            break;
          }
        }
      } else {
        // Prefer the most abundant non-repeating mechanic to minimize trailing clumps.
        final counts = <QuestionMechanic, int>{};
        for (final item in remaining) {
          counts[item.mechanic] = (counts[item.mechanic] ?? 0) + 1;
        }
        var bestCount = -1;
        for (var i = 0; i < remaining.length; i++) {
          final mech = remaining[i].mechanic;
          if (mech != lastMechanic) {
            final c = counts[mech] ?? 0;
            if (c > bestCount) {
              bestCount = c;
              chosenIdx = i;
            }
          }
        }
      }
      if (chosenIdx < 0) chosenIdx = 0;
      final next = remaining.removeAt(chosenIdx);
      out.add(next);
      lastMechanic = next.mechanic;
    }
    return out;
  }
}
