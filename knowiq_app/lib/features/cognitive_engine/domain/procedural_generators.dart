import '../../../core/utils/seeded_rng.dart';
import 'cognitive_field.dart';
import 'question_item.dart';

/// Deterministic procedural generators for dynamic variety and zero-repeat sessions.
abstract final class ProceduralGenerators {
  static QuestionItem generateNumericalSeries({
    required int tier,
    required int seed,
  }) {
    final rng = SeededRng(seed);
    final start = 2 + rng.nextInt(9);
    final step = 2 + rng.nextInt(4 + tier);
    late final List<int> seq;
    late final int answer;
    late final String ruleDesc;

    if (tier <= 2) {
      seq = List.generate(4, (i) => start + i * step);
      answer = start + 4 * step;
      ruleDesc = 'Each number increases by +$step.';
    } else if (tier <= 4) {
      final mult = 2;
      final add = 1 + rng.nextInt(4);
      seq = [start];
      for (var i = 0; i < 3; i++) {
        seq.add(seq.last * mult + add);
      }
      answer = seq.last * mult + add;
      ruleDesc = 'Multiply the previous number by $mult and add $add.';
    } else {
      // Second-order growing step (+d, +2d, +3d, +4d)
      seq = [start];
      for (var i = 1; i <= 3; i++) {
        seq.add(seq.last + i * step);
      }
      answer = seq.last + 4 * step;
      ruleDesc = 'The gap grows by +$step each step (+$step, +${2 * step}, +${3 * step}, +${4 * step}).';
    }

    final distractors = <int>{
      answer - step,
      answer + step,
      answer + 2,
      answer - 1,
    }..remove(answer);
    final opts = [answer, ...distractors.take(3)]..sort();

    return QuestionItem(
      itemId: 'gen_num_t${tier}_$seed',
      parentBaseId: 'gen_num_base_t$tier',
      field: CognitiveField.numericalReasoning,
      mechanic: QuestionMechanic.sequenceStrip,
      difficultyTier: tier,
      irtA: 1.25,
      irtB: (tier - 3) * 0.75,
      prompt: 'Which number completes the sequence?',
      subPrompt: '${seq.join('   •   ')}   •   ?',
      options: [
        for (var i = 0; i < opts.length; i++)
          QuestionOption(id: 'opt_${opts[i]}', label: '${opts[i]}'),
      ],
      correctId: 'opt_$answer',
      hint: 'Compare the difference between each pair of consecutive numbers.',
      explanation: '$ruleDesc Therefore the next number is $answer.',
      preserveOptionOrder: true,
    );
  }

  static QuestionItem generatePatternMatrix({
    required int tier,
    required int seed,
  }) {
    final rng = SeededRng(seed);
    final shapes = rng.shuffled(ShapeKind.values).take(3).toList();
    final rotStep = tier >= 3 ? 90 : 0;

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
            striped: tier >= 4 && ((row + col) % 2 == 1),
          ));
        }
      }
    }

    final correct = VisualCell(
      shape: shapes[2],
      count: 3,
      rotationDeg: 2 * rotStep,
      striped: tier >= 4 && ((2 + 2) % 2 == 1),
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
    final labels = ['A', 'B', 'C', 'D'];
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
            '${c.count}x ${c.shape.name} ${c.rotationDeg}deg ${c.striped ? "teal" : "indigo"}',
        visual: c,
      ));
    }

    return QuestionItem(
      itemId: 'gen_mat_t${tier}_$seed',
      parentBaseId: 'gen_mat_base_t$tier',
      field: CognitiveField.fluidAbstract,
      mechanic: QuestionMechanic.matrixGrid,
      difficultyTier: tier,
      irtA: 1.35,
      irtB: (tier - 3) * 0.75,
      prompt: 'Which tile completes the 3×3 matrix?',
      matrixCells: cells,
      options: options,
      correctId: correctId,
      hint: 'Check two patterns: what shape belongs in Row 3, and how many copies appear in Column 3.',
      explanation:
          'Each row uses one shape (${shapes[2].name} on Row 3) and increases from 1 to 3 copies left to right.',
    );
  }

  static QuestionItem generateMemorySpan({
    required int tier,
    required int seed,
    required bool reverseOrder,
  }) {
    final rng = SeededRng(seed);
    final spanLength = (2 + tier).clamp(3, 6);
    const symbols = ['A', 'E', 'H', 'K', 'M', 'N', 'R', 'T'];
    final chosen = rng.shuffled(symbols).take(spanLength).toList();
    final target = reverseOrder ? chosen.reversed.toList() : chosen;
    final targetStr = target.join('  ');

    // Create 3 guaranteed-unique order perturbations
    final swaps = <String>{targetStr};
    for (var k = 0; k < 40 && swaps.length < 4; k++) {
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
      itemId: 'gen_mem_${reverseOrder ? "wm" : "stm"}_t${tier}_$seed',
      parentBaseId: 'gen_mem_${reverseOrder ? "wm" : "stm"}_base_t$tier',
      field: reverseOrder
          ? CognitiveField.workingMemory
          : CognitiveField.shortTermMemory,
      mechanic: QuestionMechanic.memorySpan,
      difficultyTier: tier,
      irtA: 1.2,
      irtB: (tier - 3) * 0.7,
      prompt: reverseOrder
          ? 'Recall the flashed symbols in REVERSE order:'
          : 'Recall the flashed symbols in the EXACT order:',
      memoryTokens: chosen,
      options: options,
      correctId: correctId,
      hint: reverseOrder
          ? 'Repeat the sequence silently, then start from the last symbol you saw.'
          : 'Group the symbols in pairs (chunking) as they appear.',
      explanation:
          'Shown sequence was ${chosen.join(' ')}; ${reverseOrder ? "reversed" : "exact"} order is $targetStr.',
    );
  }

  static QuestionItem generateProcessingSpeed({
    required int tier,
    required int seed,
  }) {
    final rng = SeededRng(seed);
    const glyphs = ['K', 'M', 'P', 'R', 'T', 'X'];
    final mapOrder = rng.shuffled(glyphs);
    final legend = <String, int>{
      for (var i = 0; i < mapOrder.length; i++) mapOrder[i]: i + 1,
    };
    final queryLen = tier >= 3 ? 4 : 3;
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
      itemId: 'gen_spd_t${tier}_$seed',
      parentBaseId: 'gen_spd_base_t$tier',
      field: CognitiveField.processingSpeed,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: tier,
      irtA: 1.15,
      irtB: (tier - 3) * 0.7,
      prompt: 'Match quickly & accurately: ${query.join('  ')}',
      subPrompt: 'Key:  $legendStr',
      options: options,
      correctId: correctId,
      hint: 'Verify the first and last digits before tapping.',
      explanation: 'Mapping ${query.join(' ')} using the key yields $answer.',
    );
  }

  /// Generates a visual-spatial mental rotation item with unique 90-degree increments.
  static QuestionItem generateSpatialRotation({
    required int tier,
    required int seed,
  }) {
    final rng = SeededRng(seed);
    const asymmetricShapes = [
      ShapeKind.triangle,
      ShapeKind.square,
      ShapeKind.circle,
    ];
    final shape = asymmetricShapes[rng.nextInt(asymmetricShapes.length)];
    final baseRot = (rng.nextInt(4) * 90) % 360;
    final striped = tier >= 3 && rng.nextInt(2) == 0;

    final int deltaDeg;
    final String turnLabel;
    if (tier >= 4 && rng.nextInt(2) == 0) {
      deltaDeg = 270;
      turnLabel = '90° counter-clockwise (or 270° clockwise)';
    } else if (rng.nextInt(2) == 0) {
      deltaDeg = 90;
      turnLabel = '90° clockwise';
    } else {
      deltaDeg = 180;
      turnLabel = '180° half-turn';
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
      itemId: 'gen_spa_t${tier}_$seed',
      parentBaseId: 'gen_spa_base_t$tier',
      field: CognitiveField.visualSpatial,
      mechanic: QuestionMechanic.spatialRotate,
      difficultyTier: tier,
      irtA: 1.25,
      irtB: (tier - 3) * 0.75,
      prompt: 'Mentally rotate this tile $turnLabel.',
      subPrompt: 'Track the pointed tip or marker notch as it turns.',
      stimulusVisual: stimulus,
      options: options,
      correctId: correctId,
      hint: 'Follow where the top tip or edge notch lands after $turnLabel.',
      explanation:
          'Starting at $baseRot° and rotating $turnLabel lands cleanly at $targetRot°.',
    );
  }

  /// Generates a matched two-phase Long-Term Retrieval pair:
  /// [anchor] encodes a symbol-word bridge early in the session, and
  /// [recall] probes delayed retrieval at the end after intervening puzzles.
  static ({QuestionItem anchor, QuestionItem recall}) generatePairedRecall({
    required int tier,
    required int seed,
  }) {
    final rng = SeededRng(seed);
    const cues = ['Amber Sun', 'River Stone', 'North Star', 'Silver Leaf', 'Cedar Boat', 'Copper Bell'];
    const targets = ['Harbor', 'Lantern', 'Compass', 'Canyon', 'Meadow', 'Beacon', 'Timber', 'Summit'];

    final shuffledCues = rng.shuffled(cues);
    final shuffledTargets = rng.shuffled(targets);
    final pairCount = tier >= 3 ? 3 : 2;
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
      itemId: 'gen_ltr_enc_t${tier}_$seed',
      parentBaseId: 'gen_ltr_enc_base_t$tier',
      field: CognitiveField.longTermRetrieval,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: tier,
      irtA: 0.95,
      irtB: -0.9,
      prompt: 'Memory Anchor: Lock in the partner word for "$cueWord".',
      subPrompt: 'Remember for the end of this workout:\n$pairSummary',
      options: anchorOptions,
      correctId: anchorCorrectId,
      hint: 'Picture "$cueWord" physically sitting beside "$linkedWord" to cement it.',
      explanation: 'Anchored: "$cueWord" pairs with "$linkedWord". Expect a delayed check later.',
    );

    final recall = QuestionItem(
      itemId: 'gen_ltr_rec_t${tier}_$seed',
      parentBaseId: 'gen_ltr_rec_base_t$tier',
      field: CognitiveField.longTermRetrieval,
      mechanic: QuestionMechanic.mcqChip,
      difficultyTier: tier,
      irtA: 1.4,
      irtB: (tier - 3) * 0.7,
      prompt: 'Delayed Recall: Earlier in this session, what partnered with "$cueWord"?',
      subPrompt: 'Retrieve from your opening Memory Anchor after intervening tasks.',
      options: recallOptions,
      correctId: recallCorrectId,
      hint: 'Revisit the vivid mental picture you formed at the start of the workout.',
      explanation: 'At the start of this session, "$cueWord" was paired with "$linkedWord".',
    );

    return (anchor: anchor, recall: recall);
  }
}

/// Deterministic session builder enforcing 30-day exposure exclusion and shuffled options.
abstract final class SessionShuffler {
  static List<QuestionItem> buildSession({
    required List<QuestionItem> pool,
    required Map<String, DateTime> exposureHistory,
    required DateTime now,
    required int seed,
    required int count,
  }) {
    final rng = SeededRng(seed);
    final cutoff = now.subtract(const Duration(days: 30));

    final fresh = pool
        .where((item) {
          final seen = exposureHistory[item.parentBaseId];
          return seen == null || seen.isBefore(cutoff);
        })
        .toList();

    final source = fresh.length >= count ? fresh : List<QuestionItem>.from(pool);
    final selected = rng.shuffled(source).take(count).toList();

    return selected.map((item) {
      if (item.preserveOptionOrder) return item;
      return QuestionItem(
        itemId: item.itemId,
        parentBaseId: item.parentBaseId,
        field: item.field,
        mechanic: item.mechanic,
        difficultyTier: item.difficultyTier,
        irtA: item.irtA,
        irtB: item.irtB,
        prompt: item.prompt,
        subPrompt: item.subPrompt,
        matrixCells: item.matrixCells,
        stimulusVisual: item.stimulusVisual,
        memoryTokens: item.memoryTokens,
        audioContour: item.audioContour,
        options: rng.shuffled(item.options),
        correctId: item.correctId,
        hint: item.hint,
        explanation: item.explanation,
        preserveOptionOrder: item.preserveOptionOrder,
      );
    }).toList();
  }
}
