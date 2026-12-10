import '../../../core/utils/seeded_rng.dart';
import '../domain/cognitive_field.dart';
import '../domain/procedural_generators.dart';
import '../domain/question_item.dart';

/// Compact reviewed catalog record expanding synchronously into a full [QuestionItem].
/// Supports all 2,700 (9 x 300) items with English + Hindi localization and reproducibility metadata.
class BankEntry {
  final String id;
  final CognitiveField field;
  final QuestionMechanic mechanic;
  final int tier; // 1=Easy, 2=Medium, 3=Hard
  final int subBand; // 1..3
  final double elo;
  final String prompt;
  final String promptHi;
  final String? subPrompt;
  final String? subPromptHi;
  final List<String> options;
  final List<String>? optionsHi;
  final int correctIdx;
  final String hint;
  final String hintHi;
  final String explanation;
  final String explanationHi;
  final bool preserveOrder;
  final int seed;
  final List<String>? memoryTokens;
  final Map<String, String>? matchingPairs;
  final List<String>? acceptedAnswers;
  final String? targetSymbol;
  final List<String>? huntGrid;
  final String? generatorKind; // Optional visual builder hook

  const BankEntry({
    required this.id,
    required this.field,
    required this.mechanic,
    required this.tier,
    required this.subBand,
    required this.elo,
    required this.prompt,
    required this.promptHi,
    this.subPrompt,
    this.subPromptHi,
    this.options = const [],
    this.optionsHi,
    this.correctIdx = 0,
    required this.hint,
    required this.hintHi,
    required this.explanation,
    required this.explanationHi,
    this.preserveOrder = false,
    this.seed = 0,
    this.memoryTokens,
    this.matchingPairs,
    this.acceptedAnswers,
    this.targetSymbol,
    this.huntGrid,
    this.generatorKind,
  });

  QuestionItem toQuestionItem() {
    if (generatorKind != null) {
      return ProceduralGenerators.fromCatalogSpec(this);
    }
    const ids = ['A', 'B', 'C', 'D', 'E', 'F'];
    final opts = <QuestionOption>[
      for (var i = 0; i < options.length; i++)
        QuestionOption(
          id: ids[i],
          label: options[i],
          labelHi: (optionsHi != null && i < optionsHi!.length)
              ? optionsHi![i]
              : null,
        ),
    ];
    final safeCorrect =
        options.isEmpty ? 'A' : ids[correctIdx.clamp(0, options.length - 1)];

    return QuestionItem(
      itemId: id,
      parentBaseId: _canonicalParentBaseId(),
      field: field,
      mechanic: mechanic,
      difficultyTier: tier,
      subBand: subBand,
      eloRating: elo,
      irtA: 1.2 + (subBand - 1) * 0.1,
      irtB: (tier - 2) * 0.85 + (subBand - 2) * 0.25,
      prompt: prompt,
      promptHi: promptHi,
      subPrompt: subPrompt,
      subPromptHi: subPromptHi,
      memoryTokens: memoryTokens,
      matchingPairs: matchingPairs,
      acceptedAnswers: acceptedAnswers,
      targetSymbol: targetSymbol,
      huntGrid: huntGrid,
      options: opts,
      correctId: safeCorrect,
      hint: hint,
      hintHi: hintHi,
      explanation: explanation,
      explanationHi: explanationHi,
      preserveOptionOrder: preserveOrder,
      generatorName: 'curated_v3',
      generatorVersion: '3.0',
      seed: seed,
      reviewerTag: 'reviewed_v3',
    );
  }

  /// Computes a canonical template ID so identical static entries repeated
  /// across tiers/sets share one cooldown key in [exposureHistory].
  String _canonicalParentBaseId() {
    String norm(String? raw) => (raw ?? '')
        .replaceAll(RegExp(r'\(Set\s*#?\d+\)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\(#?\d+\)'), '')
        .replaceAll(RegExp(r'#\d+'), '#')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
    final pairsPart = matchingPairs == null || matchingPairs!.isEmpty
        ? ''
        : (matchingPairs!.entries.map((e) => '${e.key}:${e.value}').toList()
              ..sort())
            .join('|');
    final acceptedPart = acceptedAnswers == null || acceptedAnswers!.isEmpty
        ? ''
        : acceptedAnswers!.map((a) => a.trim().toLowerCase()).join('|');
    final sig =
        '${field.id}|${mechanic.name}|${norm(prompt)}|${norm(subPrompt)}|$pairsPart|$acceptedPart';
    return 'bank_${field.id}_${SeededRng.hashSeed(sig).toRadixString(36)}';
  }
}
