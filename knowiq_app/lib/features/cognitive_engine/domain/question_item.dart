import 'cognitive_field.dart';

/// Polymorphic UI template rendered by the single DRY QuestionCanvasScreen.
enum QuestionMechanic {
  mcqChip,
  matrixGrid,
  sequenceStrip,
  memorySpan,
  spatialRotate,
  audioVisual,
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
  final VisualCell? visual;
  final List<int>? toneSteps;

  const QuestionOption({
    required this.id,
    required this.label,
    this.visual,
    this.toneSteps,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        if (visual != null) 'visual': visual!.toJson(),
        if (toneSteps != null) 'toneSteps': toneSteps,
      };

  factory QuestionOption.fromJson(Map<String, dynamic> json) => QuestionOption(
        id: json['id'] as String? ?? 'A',
        label: json['label'] as String? ?? '',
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
  final int difficultyTier; // 1..5
  final double irtA;
  final double irtB;
  final String prompt;
  final String? subPrompt;
  final List<VisualCell?>? matrixCells; // 4 or 9 cells (last null for '?')
  final VisualCell? stimulusVisual; // For spatialRotate single reference shape
  final List<String>? memoryTokens; // For memorySpan flash sequence
  final List<int>? audioContour; // Pitch levels 1..4 for audioVisual
  final List<QuestionOption> options;
  final String correctId;
  final String hint;
  final String explanation;
  final bool preserveOptionOrder;

  const QuestionItem({
    required this.itemId,
    required this.parentBaseId,
    required this.field,
    required this.mechanic,
    required this.difficultyTier,
    required this.irtA,
    required this.irtB,
    required this.prompt,
    this.subPrompt,
    this.matrixCells,
    this.stimulusVisual,
    this.memoryTokens,
    this.audioContour,
    required this.options,
    required this.correctId,
    required this.hint,
    required this.explanation,
    this.preserveOptionOrder = false,
  });

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'parentBaseId': parentBaseId,
        'field': field.id,
        'mechanic': mechanic.name,
        'difficultyTier': difficultyTier,
        'irtA': irtA,
        'irtB': irtB,
        'prompt': prompt,
        if (subPrompt != null) 'subPrompt': subPrompt,
        if (matrixCells != null)
          'matrixCells': matrixCells!.map((c) => c?.toJson()).toList(),
        if (stimulusVisual != null) 'stimulusVisual': stimulusVisual!.toJson(),
        if (memoryTokens != null) 'memoryTokens': memoryTokens,
        if (audioContour != null) 'audioContour': audioContour,
        'options': options.map((o) => o.toJson()).toList(),
        'correctId': correctId,
        'hint': hint,
        'explanation': explanation,
        'preserveOptionOrder': preserveOptionOrder,
      };

  factory QuestionItem.fromJson(Map<String, dynamic> json) => QuestionItem(
        itemId: json['itemId'] as String? ?? '',
        parentBaseId: json['parentBaseId'] as String? ?? '',
        field: CognitiveField.values.firstWhere(
          (f) => f.id == (json['field'] as num?)?.toInt(),
          orElse: () => CognitiveField.logicalReasoning,
        ),
        mechanic: QuestionMechanic.values.firstWhere(
          (m) => m.name == json['mechanic'],
          orElse: () => QuestionMechanic.mcqChip,
        ),
        difficultyTier: (json['difficultyTier'] as num?)?.toInt() ?? 2,
        irtA: (json['irtA'] as num?)?.toDouble() ?? 1.2,
        irtB: (json['irtB'] as num?)?.toDouble() ?? 0.0,
        prompt: json['prompt'] as String? ?? '',
        subPrompt: json['subPrompt'] as String?,
        matrixCells: (json['matrixCells'] as List<dynamic>?)
            ?.map(
              (c) => c is Map<String, dynamic> ? VisualCell.fromJson(c) : null,
            )
            .toList(),
        stimulusVisual: json['stimulusVisual'] is Map<String, dynamic>
            ? VisualCell.fromJson(
                json['stimulusVisual'] as Map<String, dynamic>,
              )
            : null,
        memoryTokens: (json['memoryTokens'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList(),
        audioContour: (json['audioContour'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList(),
        options: (json['options'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(QuestionOption.fromJson)
            .toList(),
        correctId: json['correctId'] as String? ?? 'A',
        hint: json['hint'] as String? ?? '',
        explanation: json['explanation'] as String? ?? '',
        preserveOptionOrder: json['preserveOptionOrder'] as bool? ?? false,
      );
}
