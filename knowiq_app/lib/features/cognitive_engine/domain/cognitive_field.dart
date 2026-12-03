import 'package:flutter/material.dart';

/// Unified 9-field Cognitive Practice Taxonomy (KnowIQ? Blueprint v3.0, Section 5.1).
/// Short-term memory is merged into Working & Short-Term Memory.
enum CognitiveField {
  verbalComprehension(
    id: 1,
    title: 'Verbal Comprehension',
    titleHi: 'शब्द और अर्थ समझ',
    shortName: 'Verbal',
    shortNameHi: 'शाब्दिक',
    chcMapping: 'Verbal & meaning',
    summary: 'Meanings, similarities, opposites, and short passages.',
    summaryHi: 'शब्दों के अर्थ, समानार्थी, विलोम और छोटे गद्यांश।',
  ),
  fluidReasoning(
    id: 2,
    title: 'Fluid Reasoning',
    titleHi: 'पैटर्न और तार्किक सोच',
    shortName: 'Fluid',
    shortNameHi: 'पैटर्न',
    chcMapping: 'Matrices & rules',
    summary: 'Matrices, pattern rules, and odd-one-out puzzles.',
    summaryHi: 'ग्रिड पैटर्न, नियम और अलग आकृति पहचानना।',
  ),
  workingMemory(
    id: 3,
    title: 'Working & Short-Term Memory',
    titleHi: 'कार्यशील और अल्पकालिक स्मृति',
    shortName: 'Memory',
    shortNameHi: 'स्मृति',
    chcMapping: 'Active & short memory',
    summary: 'Recall what was shown, reverse order, and update items.',
    summaryHi: 'दिखाए गए क्रम को याद रखना और उल्टे क्रम में बताना।',
  ),
  processingSpeed(
    id: 4,
    title: 'Processing Speed',
    titleHi: 'तीव्र पहचान गति',
    shortName: 'Speed',
    shortNameHi: 'गति',
    chcMapping: 'Quick search & match',
    summary: 'Symbol match and rapid visual search tasks.',
    summaryHi: 'प्रतीक मिलान और तेज़ खोज कार्य।',
  ),
  visualSpatial(
    id: 5,
    title: 'Visual-Spatial',
    titleHi: 'दृश्य-स्थानिक समझ',
    shortName: 'Spatial',
    shortNameHi: 'स्थानिक',
    chcMapping: 'Rotation & folding',
    summary: 'Mental rotation, paper folding, and block patterns.',
    summaryHi: 'आकृति को घुमाना, मोड़ना और स्थानिक मिलान।',
  ),
  quantitativeReasoning(
    id: 6,
    title: 'Quantitative Reasoning',
    titleHi: 'संख्यात्मक तर्क',
    shortName: 'Numbers',
    shortNameHi: 'संख्याएँ',
    chcMapping: 'Series & quantities',
    summary: 'Number series, quantities, and everyday word problems.',
    summaryHi: 'संख्या श्रृंखला, मात्रा और रोज़मर्रा के गणित प्रश्न।',
  ),
  crystallizedKnowledge(
    id: 7,
    title: 'Crystallized Knowledge',
    titleHi: 'व्यावहारिक ज्ञान',
    shortName: 'Knowledge',
    shortNameHi: 'ज्ञान',
    chcMapping: 'Age-fitted knowledge',
    summary: 'Age-fitted general knowledge and everyday facts.',
    summaryHi: 'आयु के अनुसार सामान्य ज्ञान और दैनिक तथ्य।',
  ),
  longTermRetrieval(
    id: 8,
    title: 'Long-Term Retrieval',
    titleHi: 'दीर्घकालिक स्मरण',
    shortName: 'Retrieval',
    shortNameHi: 'स्मरण',
    chcMapping: 'Pairs & word fluency',
    summary: 'Learn pairs, recall later, and word fluency rules.',
    summaryHi: 'जोड़ियाँ याद करके बाद में बताना और शब्द प्रवाह।',
  ),
  logicalAbstract(
    id: 9,
    title: 'Logical & Abstract',
    titleHi: 'तर्क और अमूर्त चिंतन',
    shortName: 'Logic',
    shortNameHi: 'तर्क',
    chcMapping: 'Analogies & deductions',
    summary: 'Analogies, deductions, and category logic.',
    summaryHi: 'सादृश्य, निष्कर्ष और श्रेणी तर्क।',
  );

  final int id;
  final String title;
  final String titleHi;
  final String shortName;
  final String shortNameHi;
  final String chcMapping;
  final String summary;
  final String summaryHi;

  const CognitiveField({
    required this.id,
    required this.title,
    required this.titleHi,
    required this.shortName,
    required this.shortNameHi,
    required this.chcMapping,
    required this.summary,
    required this.summaryHi,
  });

  String localizedTitle(String langCode) => langCode == 'hi' ? titleHi : title;
  String localizedShortName(String langCode) =>
      langCode == 'hi' ? shortNameHi : shortName;
  String localizedSummary(String langCode) =>
      langCode == 'hi' ? summaryHi : summary;

  IconData get icon => switch (this) {
        CognitiveField.verbalComprehension => Icons.menu_book_rounded,
        CognitiveField.fluidReasoning => Icons.grid_view_rounded,
        CognitiveField.workingMemory => Icons.psychology_rounded,
        CognitiveField.processingSpeed => Icons.bolt_rounded,
        CognitiveField.visualSpatial => Icons.rotate_right_rounded,
        CognitiveField.quantitativeReasoning => Icons.calculate_rounded,
        CognitiveField.crystallizedKnowledge => Icons.public_rounded,
        CognitiveField.longTermRetrieval => Icons.bookmarks_rounded,
        CognitiveField.logicalAbstract => Icons.account_tree_rounded,
      };

  static CognitiveField byId(int id) => CognitiveField.values.firstWhere(
        (f) => f.id == id,
        orElse: () => CognitiveField.logicalAbstract,
      );

  /// Resolves both v3.0 9-field names and legacy v1/v2 12-field enum names safely.
  static CognitiveField fromName(String? name) {
    if (name == null || name.isEmpty) return CognitiveField.logicalAbstract;
    for (final f in CognitiveField.values) {
      if (f.name == name) return f;
    }
    return switch (name) {
      'logicalReasoning' => CognitiveField.logicalAbstract,
      'numericalReasoning' => CognitiveField.quantitativeReasoning,
      'patternRecognition' || 'fluidAbstract' => CognitiveField.fluidReasoning,
      'shortTermMemory' || 'auditoryProcessing' => CognitiveField.workingMemory,
      _ => CognitiveField.logicalAbstract,
    };
  }
}
