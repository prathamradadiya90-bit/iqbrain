/// Unified 12-field Cognitive Training Taxonomy merging both CHC domains
/// and KnowIQ? Research Blueprint domains.
enum CognitiveField {
  logicalReasoning(
    id: 1,
    title: 'Logic',
    shortName: 'Logic',
    chcMapping: 'Logic puzzles',
    summary: 'Spot rules and find what makes sense.',
  ),
  numericalReasoning(
    id: 2,
    title: 'Numbers',
    shortName: 'Numbers',
    chcMapping: 'Number puzzles',
    summary: 'Number patterns and quick math.',
  ),
  patternRecognition(
    id: 3,
    title: 'Patterns',
    shortName: 'Patterns',
    chcMapping: 'Pattern puzzles',
    summary: 'Find the matching shape or rule.',
  ),
  fluidAbstract(
    id: 4,
    title: 'Shape Puzzles',
    shortName: 'Shapes',
    chcMapping: 'Shape grids',
    summary: 'Complete the missing piece in a grid.',
  ),
  workingMemory(
    id: 5,
    title: 'Working Memory',
    shortName: 'Memory',
    chcMapping: 'Active memory',
    summary: 'Hold items in mind and flip the order.',
  ),
  shortTermMemory(
    id: 6,
    title: 'Quick Memory',
    shortName: 'Recall',
    chcMapping: 'Short memory',
    summary: 'Remember items shown for a moment.',
  ),
  longTermRetrieval(
    id: 7,
    title: 'Word Pairs',
    shortName: 'Words',
    chcMapping: 'Word memory',
    summary: 'Remember matching word pairs.',
  ),
  visualSpatial(
    id: 8,
    title: 'Mental Rotation',
    shortName: 'Rotation',
    chcMapping: '3D & rotation',
    summary: 'Turn and match shapes in your mind.',
  ),
  verbalComprehension(
    id: 9,
    title: 'Word Meaning',
    shortName: 'Verbal',
    chcMapping: 'Vocabulary',
    summary: 'Connect words and find meanings.',
  ),
  crystallizedKnowledge(
    id: 10,
    title: 'Everyday Facts',
    shortName: 'Facts',
    chcMapping: 'General knowledge',
    summary: 'Simple everyday science and facts.',
  ),
  processingSpeed(
    id: 11,
    title: 'Fast Matching',
    shortName: 'Speed',
    chcMapping: 'Quick focus',
    summary: 'Spot the exact match quickly.',
  ),
  auditoryProcessing(
    id: 12,
    title: 'Sound Patterns',
    shortName: 'Sound',
    chcMapping: 'Tone & rhythm',
    summary: 'Match high and low sound notes.',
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
