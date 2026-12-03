import 'cognitive_field.dart';

/// Three primary tiers of 100 items each (Easy, Medium, Hard) per field (Section 5.2).
enum ItemTier {
  easy(1, 'Easy', 'आसान', 900.0),
  medium(2, 'Medium', 'मध्यम', 1150.0),
  hard(3, 'Hard', 'कठिन', 1450.0);

  final int level;
  final String label;
  final String labelHi;
  final double baseElo;

  const ItemTier(this.level, this.label, this.labelHi, this.baseElo);

  static ItemTier fromLevel(int tier) {
    if (tier <= 1) return ItemTier.easy;
    if (tier == 2) return ItemTier.medium;
    return ItemTier.hard;
  }
}

/// Polymorphic UI template covering all 12 KnowIQ? v3.0 exercise types (Section 9.2).
enum QuestionMechanic {
  chooseAnswer, // 1. Choose the answer (2-4 large options)
  completePattern, // 2. Complete the pattern (3x3 / 2x2 grid with '?' tile)
  numberSeries, // 3. Number series (keypad or ordered numeric options)
  oddOneOut, // 4. Odd one out (4-6 tiles, tap the outlier)
  wordMatch, // 5. Word match (meanings, opposites, analogies + read-aloud)
  memoryFlash, // 6. Memory flash (timed reveal, then tap/select)
  reverseOrder, // 7. Reverse the order (draggable/ordered tiles with remove & undo)
  symbolHunt, // 8. Symbol hunt (tap matching targets fast; short timer)
  rotateAndFold, // 9. Rotate and fold (large shape drawings + options)
  matchingPairs, // 10. Matching pairs (connect corresponding pairs)
  quickLogic, // 11. Quick logic (short statements; choose what must be true)
  wordFluencyTyping; // 12. Word fluency / typing (device keyboard, spelling-tolerant)

  static QuestionMechanic fromName(String? name) {
    if (name == null) return QuestionMechanic.chooseAnswer;
    for (final m in QuestionMechanic.values) {
      if (m.name == name) return m;
    }
    return switch (name) {
      'mcqChip' => QuestionMechanic.chooseAnswer,
      'matrixGrid' => QuestionMechanic.completePattern,
      'sequenceStrip' => QuestionMechanic.numberSeries,
      'memorySpan' => QuestionMechanic.memoryFlash,
      'spatialRotate' => QuestionMechanic.rotateAndFold,
      'audioVisual' => QuestionMechanic.wordMatch,
      _ => QuestionMechanic.chooseAnswer,
    };
  }
}

enum ShapeKind { triangle, square, circle, diamond }

class VisualCell {
  final ShapeKind shape;
  final int count;
  final int rotationDeg;
  final bool striped;

  const VisualCell({
    required this.shape,
    this.count = 1,
    this.rotationDeg = 0,
    this.striped = false,
  });

  Map<String, dynamic> toJson() => {
        'shape': shape.name,
        'count': count,
        'rotationDeg': rotationDeg,
        'striped': striped,
      };

  factory VisualCell.fromJson(Map<String, dynamic> json) => VisualCell(
        shape: ShapeKind.values.firstWhere(
          (s) => s.name == json['shape'],
          orElse: () => ShapeKind.circle,
        ),
        count: (json['count'] as num?)?.toInt() ?? 1,
        rotationDeg: (json['rotationDeg'] as num?)?.toInt() ?? 0,
        striped: json['striped'] as bool? ?? false,
      );
}

class QuestionOption {
  final String id;
  final String label;
  final String? labelHi;
  final VisualCell? visual;
  final List<int>? toneSteps;

  const QuestionOption({
    required this.id,
    required this.label,
    this.labelHi,
    this.visual,
    this.toneSteps,
  });

  String localizedLabel(String lang) =>
      (lang == 'hi' && labelHi != null && labelHi!.isNotEmpty)
          ? labelHi!
          : label;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        if (labelHi != null) 'labelHi': labelHi,
        if (visual != null) 'visual': visual!.toJson(),
        if (toneSteps != null) 'toneSteps': toneSteps,
      };

  factory QuestionOption.fromJson(Map<String, dynamic> json) => QuestionOption(
        id: json['id'] as String? ?? 'A',
        label: json['label'] as String? ?? '',
        labelHi: json['labelHi'] as String?,
        visual: json['visual'] is Map<String, dynamic>
            ? VisualCell.fromJson(json['visual'] as Map<String, dynamic>)
            : null,
        toneSteps: (json['toneSteps'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList(),
      );
}

class QuestionItem {
  final String itemId;
  final String parentBaseId;
  final CognitiveField field;
  final QuestionMechanic mechanic;
  final int difficultyTier; // 1 (Easy), 2 (Medium), 3 (Hard)
  final int subBand; // 1..3 inside each tier (33-34 items each)
  final double eloRating; // ~800..1650
  final double irtA;
  final double irtB;
  final String prompt;
  final String? promptHi;
  final String? subPrompt;
  final String? subPromptHi;
  final List<VisualCell?>? matrixCells; // 4 or 9 cells (last null for '?')
  final VisualCell? stimulusVisual; // For rotateAndFold reference shape
  final List<String>? memoryTokens; // For memoryFlash & reverseOrder
  final List<int>? audioContour; // Pitch levels 1..4 for audio support
  final Map<String, String>? matchingPairs; // For matchingPairs exercise
  final List<String>? acceptedAnswers; // For wordFluencyTyping / open-answer
  final String? targetSymbol; // For symbolHunt grid
  final List<String>? huntGrid; // For symbolHunt grid
  final List<QuestionOption> options;
  final String correctId;
  final String hint;
  final String? hintHi;
  final String explanation;
  final String? explanationHi;
  final bool preserveOptionOrder;
  final String generatorName;
  final String generatorVersion;
  final int seed;
  final String reviewerTag;

  const QuestionItem({
    required this.itemId,
    required this.parentBaseId,
    required this.field,
    required this.mechanic,
    required this.difficultyTier,
    this.subBand = 1,
    this.eloRating = 1150.0,
    required this.irtA,
    required this.irtB,
    required this.prompt,
    this.promptHi,
    this.subPrompt,
    this.subPromptHi,
    this.matrixCells,
    this.stimulusVisual,
    this.memoryTokens,
    this.audioContour,
    this.matchingPairs,
    this.acceptedAnswers,
    this.targetSymbol,
    this.huntGrid,
    required this.options,
    required this.correctId,
    required this.hint,
    this.hintHi,
    required this.explanation,
    this.explanationHi,
    this.preserveOptionOrder = false,
    this.generatorName = 'curated',
    this.generatorVersion = '3.0',
    this.seed = 0,
    this.reviewerTag = 'reviewed_v3',
  });

  ItemTier get tierEnum => ItemTier.fromLevel(difficultyTier);

  bool get isOpenAnswer =>
      mechanic == QuestionMechanic.wordFluencyTyping ||
      mechanic == QuestionMechanic.reverseOrder ||
      mechanic == QuestionMechanic.matchingPairs ||
      mechanic == QuestionMechanic.symbolHunt;

  String localizedPrompt(String lang) =>
      (lang == 'hi' && promptHi != null && promptHi!.isNotEmpty)
          ? promptHi!
          : prompt;

  String? localizedSubPrompt(String lang) =>
      (lang == 'hi' && subPromptHi != null && subPromptHi!.isNotEmpty)
          ? subPromptHi
          : subPrompt;

  String localizedHint(String lang) =>
      (lang == 'hi' && hintHi != null && hintHi!.isNotEmpty) ? hintHi! : hint;

  String localizedExplanation(String lang) =>
      (lang == 'hi' && explanationHi != null && explanationHi!.isNotEmpty)
          ? explanationHi!
          : explanation;

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'parentBaseId': parentBaseId,
        'field': field.name,
        'mechanic': mechanic.name,
        'difficultyTier': difficultyTier,
        'subBand': subBand,
        'eloRating': eloRating,
        'irtA': irtA,
        'irtB': irtB,
        'prompt': prompt,
        if (promptHi != null) 'promptHi': promptHi,
        if (subPrompt != null) 'subPrompt': subPrompt,
        if (subPromptHi != null) 'subPromptHi': subPromptHi,
        if (matrixCells != null)
          'matrixCells': matrixCells!.map((c) => c?.toJson()).toList(),
        if (stimulusVisual != null) 'stimulusVisual': stimulusVisual!.toJson(),
        if (memoryTokens != null) 'memoryTokens': memoryTokens,
        if (audioContour != null) 'audioContour': audioContour,
        if (matchingPairs != null) 'matchingPairs': matchingPairs,
        if (acceptedAnswers != null) 'acceptedAnswers': acceptedAnswers,
        if (targetSymbol != null) 'targetSymbol': targetSymbol,
        if (huntGrid != null) 'huntGrid': huntGrid,
        'options': options.map((o) => o.toJson()).toList(),
        'correctId': correctId,
        'hint': hint,
        if (hintHi != null) 'hintHi': hintHi,
        'explanation': explanation,
        if (explanationHi != null) 'explanationHi': explanationHi,
        'preserveOptionOrder': preserveOptionOrder,
        'generatorName': generatorName,
        'generatorVersion': generatorVersion,
        'seed': seed,
        'reviewerTag': reviewerTag,
      };

  factory QuestionItem.fromJson(Map<String, dynamic> json) => QuestionItem(
        itemId: json['itemId'] as String? ?? 'unknown',
        parentBaseId: json['parentBaseId'] as String? ?? 'unknown',
        field: CognitiveField.fromName(json['field'] as String?),
        mechanic: QuestionMechanic.fromName(json['mechanic'] as String?),
        difficultyTier: (json['difficultyTier'] as num?)?.toInt() ?? 2,
        subBand: (json['subBand'] as num?)?.toInt() ?? 1,
        eloRating: (json['eloRating'] as num?)?.toDouble() ?? 1150.0,
        irtA: (json['irtA'] as num?)?.toDouble() ?? 1.2,
        irtB: (json['irtB'] as num?)?.toDouble() ?? 0.0,
        prompt: json['prompt'] as String? ?? '',
        promptHi: json['promptHi'] as String?,
        subPrompt: json['subPrompt'] as String?,
        subPromptHi: json['subPromptHi'] as String?,
        matrixCells: (json['matrixCells'] as List<dynamic>?)
            ?.map((c) => c is Map<String, dynamic> ? VisualCell.fromJson(c) : null)
            .toList(),
        stimulusVisual: json['stimulusVisual'] is Map<String, dynamic>
            ? VisualCell.fromJson(json['stimulusVisual'] as Map<String, dynamic>)
            : null,
        memoryTokens: (json['memoryTokens'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList(),
        audioContour: (json['audioContour'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList(),
        matchingPairs: (json['matchingPairs'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, v.toString()),
        ),
        acceptedAnswers: (json['acceptedAnswers'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList(),
        targetSymbol: json['targetSymbol'] as String?,
        huntGrid: (json['huntGrid'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList(),
        options: (json['options'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(QuestionOption.fromJson)
            .toList(),
        correctId: json['correctId'] as String? ?? 'A',
        hint: json['hint'] as String? ?? '',
        hintHi: json['hintHi'] as String?,
        explanation: json['explanation'] as String? ?? '',
        explanationHi: json['explanationHi'] as String?,
        preserveOptionOrder: json['preserveOptionOrder'] as bool? ?? false,
        generatorName: json['generatorName'] as String? ?? 'curated',
        generatorVersion: json['generatorVersion'] as String? ?? '3.0',
        seed: (json['seed'] as num?)?.toInt() ?? 0,
        reviewerTag: json['reviewerTag'] as String? ?? 'reviewed_v3',
      );
}
