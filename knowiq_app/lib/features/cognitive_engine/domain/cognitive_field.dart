/// Unified 12-field Cognitive Training Taxonomy merging both CHC domains
/// and KnowIQ? Research Blueprint domains.
enum CognitiveField {
  logicalReasoning(
    id: 1,
    title: 'Logical Reasoning',
    shortName: 'Logic',
    chcMapping: 'CHC Gl / Blueprint Logical',
    summary: 'Deduction, conditionals, syllogisms, and contradiction spotting.',
  ),
  numericalReasoning(
    id: 2,
    title: 'Numerical & Quantitative',
    shortName: 'Numbers',
    chcMapping: 'CHC Gq / Blueprint Numerical',
    summary: 'Number series, ratios, arithmetic balance, and comparisons.',
  ),
  patternRecognition(
    id: 3,
    title: 'Pattern Recognition',
    shortName: 'Patterns',
    chcMapping: 'CHC Gv/Gf / Blueprint Pattern',
    summary: 'Visual sequences, multi-attribute shifts, and odd-one-out.',
  ),
  fluidAbstract(
    id: 4,
    title: 'Fluid & Abstract Reasoning',
    shortName: 'Abstract',
    chcMapping: 'CHC Gf / Blueprint Abstract',
    summary: '2x2 and 3x3 rule matrices and novel symbolic transformations.',
  ),
  workingMemory(
    id: 5,
    title: 'Working Memory',
    shortName: 'Work Mem',
    chcMapping: 'CHC Gwm / Blueprint Working Memory',
    summary: 'Hold and manipulate sequences backward or track updates.',
  ),
  shortTermMemory(
    id: 6,
    title: 'Short-Term Memory',
    shortName: 'Short Mem',
    chcMapping: 'CHC Gsm (Span)',
    summary: 'Immediate ordered recall of visual items and locations.',
  ),
  longTermRetrieval(
    id: 7,
    title: 'Long-Term Retrieval',
    shortName: 'Retrieval',
    chcMapping: 'CHC Glr / Blueprint Long-Term',
    summary: 'Delayed pair-associate recall and semantic fluency.',
  ),
  visualSpatial(
    id: 8,
    title: 'Visual-Spatial Reasoning',
    shortName: 'Spatial',
    chcMapping: 'CHC Gv / Blueprint Spatial',
    summary: 'Mental rotation, mirror symmetry, folding, and 3D views.',
  ),
  verbalComprehension(
    id: 9,
    title: 'Verbal Comprehension',
    shortName: 'Verbal',
    chcMapping: 'CHC Gc (Verbal) / Blueprint Verbal',
    summary: 'Analogies, contextual meaning, and semantic categorization.',
  ),
  crystallizedKnowledge(
    id: 10,
    title: 'Crystallized Knowledge',
    shortName: 'Knowledge',
    chcMapping: 'CHC Gc (General Info)',
    summary: 'Everyday science, measurement, and functional reasoning.',
  ),
  processingSpeed(
    id: 11,
    title: 'Processing Speed',
    shortName: 'Speed',
    chcMapping: 'CHC Gs / Blueprint Speed',
    summary: 'Rapid accurate symbol matching and target discrimination.',
  ),
  auditoryProcessing(
    id: 12,
    title: 'Auditory Processing',
    shortName: 'Auditory',
    chcMapping: 'CHC Ga / Blueprint Auditory',
    summary: 'Tone/rhythm patterns with mandatory visual waveform fallback.',
  );

  final int id;
  final String title;
  final String shortName;
  final String chcMapping;
  final String summary;

  const CognitiveField({
    required this.id,
    required this.title,
    required this.shortName,
    required this.chcMapping,
    required this.summary,
  });

  static CognitiveField byId(int id) =>
      CognitiveField.values.firstWhere((f) => f.id == id);
}
