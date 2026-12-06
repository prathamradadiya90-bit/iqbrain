import 'package:flutter/material.dart';

import 'cognitive_field.dart';

/// Visual era theme for each of the 10 KnowIQ? chapters.
enum ChapterScene {
  jungle,
  ancient,
  school,
  college,
  hospital,
  modern,
  cyber,
  ocean,
  mountain,
  cosmic,
}

/// Organic visual path layout assigned per chapter world.
enum ChapterPathStyle {
  riverCrossing,
  squareLabyrinth,
  zigzagSwitchback,
  planetOrbit,
}

@immutable
class CurriculumTaskSpec {
  const CurriculumTaskSpec({
    required this.chapterIndex,
    required this.unitIndex,
    required this.taskIndex,
    required this.title,
    required this.competitionName,
    required this.isMegaTask,
    required this.questionCount,
    required this.field,
    int? globalTaskIndex,
  }) : _globalTaskIndex = globalTaskIndex;

  final int chapterIndex; // 1..10
  final int unitIndex; // 1..20
  final int taskIndex; // 1..25
  final String title;
  final String competitionName;
  final bool isMegaTask;
  final int questionCount; // Variable 7..18 questions per task
  final CognitiveField field;
  final int? _globalTaskIndex;

  /// Deterministic global task number across all variable chapters/units.
  int get globalTaskIndex =>
      _globalTaskIndex ??
      ((chapterIndex - 1) * 200 + (unitIndex - 1) * 20 + taskIndex);

  String get id => 'ch${chapterIndex}_u${unitIndex}_t$taskIndex';
}

@immutable
class CurriculumUnitSpec {
  const CurriculumUnitSpec({
    required this.chapterIndex,
    required this.unitIndex,
    required this.title,
    required this.subtitle,
    required this.tasks,
  });

  final int chapterIndex;
  final int unitIndex;
  final String title;
  final String subtitle;
  final List<CurriculumTaskSpec> tasks; // Always 10 tasks
}

@immutable
class ChapterThemeSpec {
  const ChapterThemeSpec({
    required this.chapterIndex,
    required this.id,
    required this.title,
    required this.eraLabel,
    required this.competitionTitle,
    required this.scene,
    required this.lightGradient,
    required this.darkGradient,
    required this.accentColor,
    required this.badgeIcon,
    required this.unitNames,
  });

  final int chapterIndex; // 1..10
  final String id;
  final String title;
  final String eraLabel;
  final String competitionTitle;
  final ChapterScene scene;
  final List<Color> lightGradient;
  final List<Color> darkGradient;
  final Color accentColor;
  final IconData badgeIcon;
  final List<String> unitNames; // 10 distinct sub-variations of the era
}

/// Complete 10 Chapters × 10 Units × 10 Tasks × 10 Questions curriculum engine
/// (1,000 structured tasks / 10,000 seeded question slots).
abstract final class CurriculumCatalog {
  static const int chaptersCount = 10;
  static const int unitsPerChapter = 10;
  static const int tasksPerUnit = 10;
  static const int questionsPerTask = 10;

  static const List<ChapterThemeSpec> chapters = [
    ChapterThemeSpec(
      chapterIndex: 1,
      id: 'jungle',
      title: 'Emerald Jungle',
      eraLabel: 'Mystical Canopy Era',
      competitionTitle: 'Canopy Logic Sprint',
      scene: ChapterScene.jungle,
      lightGradient: [Color(0xFFDCFCE7), Color(0xFF99F6E4), Color(0xFFFEF3C7)],
      darkGradient: [Color(0xFF072318), Color(0xFF114B44), Color(0xFF1B6855)],
      accentColor: Color(0xFF10B981),
      badgeIcon: Icons.forest_rounded,
      unitNames: [
        'Fern Trailhouse',
        'River Crossing',
        'Vine Bridge Ratios',
        'Canopy Lookouts',
        'Waterfall Echoes',
        'Amber Cavern Clues',
        'Firefly Patterns',
        'Banyan Memory Roots',
        'Bamboo Maze Logic',
        'Jungle Grand Prix',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 2,
      id: 'ancient',
      title: 'Ancient Era Citadel',
      eraLabel: 'Sun-Baked Sandstone Era',
      competitionTitle: 'Sandstone Logic Olympiad',
      scene: ChapterScene.ancient,
      lightGradient: [Color(0xFFFFFBEB), Color(0xFFFDE68A), Color(0xFFFED7AA)],
      darkGradient: [Color(0xFF241409), Color(0xFF4C2A12), Color(0xFF6B3D1A)],
      accentColor: Color(0xFFD97706),
      badgeIcon: Icons.account_balance_rounded,
      unitNames: [
        'Sundial Courtyard',
        'Papyrus Scrolls',
        'Mosaic Tiles',
        'Abacus Market',
        'Star Archway',
        'Scribe Library',
        'Pyramidal Geometry',
        'Bronze Scales',
        'Oracle Riddles',
        'Ancient Olympiad',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 3,
      id: 'school',
      title: 'Bright Schoolhouse',
      eraLabel: 'Chalk & Twilight Era',
      competitionTitle: 'Chalkboard Speed Cup',
      scene: ChapterScene.school,
      lightGradient: [Color(0xFFF8FAFC), Color(0xFFE0E7FF), Color(0xFFFFEDD5)],
      darkGradient: [Color(0xFF131B3A), Color(0xFF232E62), Color(0xFF334155)],
      accentColor: Color(0xFF2563EB),
      badgeIcon: Icons.school_rounded,
      unitNames: [
        'Homeroom Warmups',
        'Chalkboard Fractions',
        'Bell Tower Timers',
        'Geometry Compasses',
        'Science Bench',
        'Spelling & Code',
        'Library Study Desk',
        'Math Relay Hall',
        'Quiz Bowl Stage',
        'Honors Assembly Cup',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 4,
      id: 'college',
      title: 'Grand College Quad',
      eraLabel: 'Amethyst Scholarship Era',
      competitionTitle: 'Campus Matrix Grand Prix',
      scene: ChapterScene.college,
      lightGradient: [Color(0xFFF5F3FF), Color(0xFFDDD6FE), Color(0xFFFCE7F3)],
      darkGradient: [Color(0xFF190D36), Color(0xFF2E1A5E), Color(0xFF4A237A)],
      accentColor: Color(0xFF7C3AED),
      badgeIcon: Icons.domain_rounded,
      unitNames: [
        'Clocktower Quadrangle',
        'Calculus Amphitheatre',
        'Logic Seminar Room',
        'Archives Wing',
        'Chess Society',
        'Probability Studio',
        'Statistics Commons',
        'Debate Auditorium',
        'Thesis Defense',
        'Dean’s Fellowship Cup',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 5,
      id: 'hospital',
      title: 'Pulse Med Center',
      eraLabel: 'Clinical Precision Era',
      competitionTitle: 'Diagnostic Precision Cup',
      scene: ChapterScene.hospital,
      lightGradient: [Color(0xFFF0FDFA), Color(0xFFCCFBF1), Color(0xFFE0F2FE)],
      darkGradient: [Color(0xFF062026), Color(0xFF0E3C45), Color(0xFF155E75)],
      accentColor: Color(0xFF0891B2),
      badgeIcon: Icons.local_hospital_rounded,
      unitNames: [
        'Triage Rapid Check',
        'Vitals Waveforms',
        'Pharmacy Dosages',
        'Scan Imaging Suite',
        'Lab Microscopes',
        'Pulse Telemetry',
        'Memory Ward Rounds',
        'Surgical Planning',
        'Emergency Dispatch',
        'Chief Resident Cup',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 6,
      id: 'modern',
      title: 'Modern Metropolis',
      eraLabel: 'Golden Skyline Era',
      competitionTitle: 'Skyline Quickfire Duel',
      scene: ChapterScene.modern,
      lightGradient: [Color(0xFFFFF1F2), Color(0xFFFFE4E6), Color(0xFFF3E8FF)],
      darkGradient: [Color(0xFF280D1C), Color(0xFF4C1333), Color(0xFF3B1B54)],
      accentColor: Color(0xFFE11D48),
      badgeIcon: Icons.location_city_rounded,
      unitNames: [
        'Metro Transit Grid',
        'FinTech Trading Floor',
        'Skybridge Blueprints',
        'Newsroom Deadlines',
        'Design Studio',
        'Autonomous Traffic',
        'Solar Rooftops',
        'Airport Control',
        'Innovation Hub',
        'Metropolis Masters Cup',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 7,
      id: 'cyber',
      title: 'Cyber & AI Lab',
      eraLabel: 'Neon Quantum Era',
      competitionTitle: 'Quantum Logic Hackathon',
      scene: ChapterScene.cyber,
      lightGradient: [Color(0xFFEEF2FF), Color(0xFFCFFAFE), Color(0xFFFAE8FF)],
      darkGradient: [Color(0xFF09061C), Color(0xFF1E1B4B), Color(0xFF31105E)],
      accentColor: Color(0xFF5C11ED),
      badgeIcon: Icons.memory_rounded,
      unitNames: [
        'Binary Gateways',
        'Tensor Pipelines',
        'Cipher Vaults',
        'Hologram Matrices',
        'Signal Filters',
        'Latency Routers',
        'Vector Embeddings',
        'Recursion Loops',
        'Kernel Stress Test',
        'AI Grand Hackathon',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 8,
      id: 'ocean',
      title: 'Deep Ocean Trench',
      eraLabel: 'Acoustic Turquoise Era',
      competitionTitle: 'Abyssal Memory Relay',
      scene: ChapterScene.ocean,
      lightGradient: [Color(0xFFE0F2FE), Color(0xFFBAE6FD), Color(0xFFCCFBF1)],
      darkGradient: [Color(0xFF031526), Color(0xFF082F49), Color(0xFF0F4C5C)],
      accentColor: Color(0xFF0284C7),
      badgeIcon: Icons.waves_rounded,
      unitNames: [
        'Coral Lagoon',
        'Tidal Currents',
        'Submarine Sonar',
        'Bioluminescent Reef',
        'Kelp Corridor',
        'Pressure Chamber',
        'Trench Mapping',
        'Pearl Sequence',
        'Whale Song Codes',
        'Mariana Depth Cup',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 9,
      id: 'mountain',
      title: 'Alpine Peak',
      eraLabel: 'Glacier Sapphire Era',
      competitionTitle: 'Summit Spatial Challenge',
      scene: ChapterScene.mountain,
      lightGradient: [Color(0xFFF1F5F9), Color(0xFFDBEAFE), Color(0xFFE0E7FF)],
      darkGradient: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF312E81)],
      accentColor: Color(0xFF4F46E5),
      badgeIcon: Icons.terrain_rounded,
      unitNames: [
        'Basecamp Briefing',
        'Pine Switchbacks',
        'Glacier Vectors',
        'Rope Bridge Span',
        'Eagle Thermals',
        'Echoing Ridge',
        'Compass Whiteout',
        'Summit Cairn',
        'Aurora Overlook',
        'Everest Mind Cup',
      ],
    ),
    ChapterThemeSpec(
      chapterIndex: 10,
      id: 'cosmic',
      title: 'Cosmic Observatory',
      eraLabel: 'Deep Nebula Era',
      competitionTitle: 'Galactic Genius Finale',
      scene: ChapterScene.cosmic,
      lightGradient: [Color(0xFFF5F3FF), Color(0xFFE9D5FF), Color(0xFFFFE4E6)],
      darkGradient: [Color(0xFF030712), Color(0xFF3B0764), Color(0xFF581C87)],
      accentColor: Color(0xFF9333EA),
      badgeIcon: Icons.auto_awesome_rounded,
      unitNames: [
        'Launchpad Countdown',
        'Lunar Orbit Mechanics',
        'Solar Flare Timing',
        'Asteroid Slingshot',
        'Saturn Ring Ratios',
        'Pulsar Frequencies',
        'Nebula Symmetries',
        'Wormhole Paradox',
        'Event Horizon Logic',
        'Universal Genius Cup',
      ],
    ),
  ];

  static ChapterThemeSpec chapterAt(int chapterIndex) {
    final idx = chapterIndex.clamp(1, chaptersCount) - 1;
    return chapters[idx];
  }

  /// 10 progressive atmospheric sub-themes inside each main Chapter (Unit 1 -> Unit 10).
  static String unitSubThemeLabel(int unitIndex) => switch (unitIndex.clamp(1, 10)) {
        1 => 'Dawn Overlook',
        2 => 'Sunlit Clearing',
        3 => 'Windward Crossing',
        4 => 'Luminous Midday',
        5 => 'Amber Cup Horizon',
        6 => 'Cobalt Shadow',
        7 => 'Bioluminescent Dusk',
        8 => 'Sonic Twilight',
        9 => 'Aurora Surge',
        _ => 'Apex Crown Arena',
      };

  static final Map<String, List<Color>> _gradientCache = {};
  static final Map<int, List<CurriculumUnitSpec>> _unitsCache = {};

  /// Color-grades each Chapter gradient subtly across all 10 Units (100 unique sub-themes).
  static List<Color> unitGradient(
    ChapterThemeSpec chapter,
    int unitIndex,
    bool isDark,
  ) {
    final clampedUnit = unitIndex.clamp(1, 10);
    final key = '${chapter.chapterIndex}_${clampedUnit}_$isDark';
    final cached = _gradientCache[key];
    if (cached != null) return cached;

    final base = isDark ? chapter.darkGradient : chapter.lightGradient;
    final shift = (clampedUnit - 1) * 8.5;
    if (shift == 0) {
      _gradientCache[key] = base;
      return base;
    }
    final result = List<Color>.unmodifiable([
      for (final col in base)
        () {
          final hsl = HSLColor.fromColor(col);
          final nextHue = (hsl.hue + shift) % 360.0;
          final sat = (hsl.saturation + (clampedUnit - 1) * 0.012)
              .clamp(0.08, 0.92);
          return hsl.withHue(nextHue).withSaturation(sat).toColor();
        }(),
    ]);
    _gradientCache[key] = result;
    return result;
  }

  /// Distinct Unit accent tint correlated to Unit 1..10 progression.
  static Color unitAccent(ChapterThemeSpec chapter, int unitIndex) {
    final shift = (unitIndex.clamp(1, 10) - 1) * 7.5;
    if (shift == 0) return chapter.accentColor;
    final hsl = HSLColor.fromColor(chapter.accentColor);
    return hsl.withHue((hsl.hue + shift) % 360.0).toColor();
  }

  static const List<int> _chapterUnitCounts = [
    8,  // Ch.1 Emerald Jungle: 8 units × 25 = 200 tasks
    9,  // Ch.2 Ancient Citadel: 9 units × 24 = 216 tasks
    10, // Ch.3 Bright Schoolhouse: 10 units × 23 = 230 tasks
    11, // Ch.4 Grand College: 11 units × 22 = 242 tasks
    12, // Ch.5 Brain Hospital: 12 units × 21 = 252 tasks
    14, // Ch.6 Modern Studio: 14 units × 19 = 266 tasks
    15, // Ch.7 Cyber Matrix: 15 units × 18 = 270 tasks
    16, // Ch.8 Deep Ocean: 16 units × 18 = 288 tasks
    18, // Ch.9 Alpine Summit: 18 units × 16 = 288 tasks
    20, // Ch.10 Cosmic Galaxy: 20 units × 15 = 300 tasks
  ];

  static const List<int> _chapterTasksPerUnit = [
    25, 24, 23, 22, 21, 19, 18, 18, 16, 15,
  ];

  static int unitCountForChapter(int chapterIndex) =>
      _chapterUnitCounts[chapterIndex.clamp(1, chaptersCount) - 1];

  static int tasksPerUnitForChapter(int chapterIndex) =>
      _chapterTasksPerUnit[chapterIndex.clamp(1, chaptersCount) - 1];

  static ChapterPathStyle pathStyleForChapter(int chapterIndex) =>
      switch (chapterAt(chapterIndex).scene) {
        ChapterScene.jungle || ChapterScene.ocean => ChapterPathStyle.riverCrossing,
        ChapterScene.ancient ||
        ChapterScene.cyber ||
        ChapterScene.modern =>
          ChapterPathStyle.squareLabyrinth,
        ChapterScene.cosmic => ChapterPathStyle.planetOrbit,
        _ => ChapterPathStyle.zigzagSwitchback,
      };

  static int questionCountForTask(
    int chapterIndex,
    int unitIndex,
    int taskIndex,
    int totalTasksInUnit,
  ) {
    if (taskIndex == totalTasksInUnit) {
      return chapterIndex >= 8 ? 18 : 16;
    }
    if (taskIndex % 5 == 0) {
      return (12 + (chapterIndex ~/ 2)).clamp(12, 17);
    }
    if (taskIndex % 4 == 1) {
      return 7;
    }
    if (taskIndex % 4 == 2) {
      return 8;
    }
    return 10 + ((unitIndex + taskIndex) % 3); // 10..12
  }

  /// Total standard tasks across all 10 variable chapters (2,552).
  static final int totalStandardTasks = () {
    var sum = 0;
    for (var ch = 1; ch <= chaptersCount; ch++) {
      sum += unitCountForChapter(ch) * tasksPerUnitForChapter(ch);
    }
    return sum;
  }();

  /// Total bonus expeditions across all 133 units (2 per unit = 266).
  static final int totalBonusTasks = () {
    var sum = 0;
    for (var ch = 1; ch <= chaptersCount; ch++) {
      sum += unitCountForChapter(ch) * 2;
    }
    return sum;
  }();

  /// Resolves the unlocked (chapterIndex, unitIndex, taskIndexInUnit, unitTaskOffset)
  /// from total completed sessions across variable-size chapters.
  static ({
    int chapterIndex,
    int unitIndex,
    int taskIndexInUnit,
    int chapterStartOffset,
    int unitStartOffset,
  }) progressPositionForSessions(int sessionsCompleted) {
    var remaining = sessionsCompleted < 0 ? 0 : sessionsCompleted;
    var offset = 0;
    for (var ch = 1; ch <= chaptersCount; ch++) {
      final uCount = unitCountForChapter(ch);
      final tPerUnit = tasksPerUnitForChapter(ch);
      final chTotal = uCount * tPerUnit;
      if (remaining < chTotal || ch == chaptersCount) {
        final clamped = remaining.clamp(0, chTotal - 1);
        final uIdx = (clamped ~/ tPerUnit) + 1;
        final tIdx = (clamped % tPerUnit) + 1;
        return (
          chapterIndex: ch,
          unitIndex: uIdx,
          taskIndexInUnit: tIdx,
          chapterStartOffset: offset,
          unitStartOffset: offset + (uIdx - 1) * tPerUnit,
        );
      }
      remaining -= chTotal;
      offset += chTotal;
    }
    return (
      chapterIndex: 1,
      unitIndex: 1,
      taskIndexInUnit: 1,
      chapterStartOffset: 0,
      unitStartOffset: 0,
    );
  }

  static List<CurriculumUnitSpec> unitsForChapter(int chapterIndex) {
    final idx = chapterIndex.clamp(1, chaptersCount);
    final cached = _unitsCache[idx];
    if (cached != null) return cached;
    final chapter = chapterAt(idx);
    final uCount = unitCountForChapter(idx);
    final tPerUnit = tasksPerUnitForChapter(idx);
    var globalCursor = 0;
    for (var prev = 1; prev < idx; prev++) {
      globalCursor += unitCountForChapter(prev) * tasksPerUnitForChapter(prev);
    }

    const tierSuffixes = [
      'Inner Circle',
      'Outer Rim',
      'Deep Sector',
      'Ridge Crossing',
      'Beacon Outpost',
      'Twilight Pass',
      'Crystal Vault',
      'Horizon Gate',
      'Nebula Trail',
      'Apex Summit',
    ];

    final units = List<CurriculumUnitSpec>.unmodifiable(
      List<CurriculumUnitSpec>.generate(uCount, (uIdx) {
        final unitNumber = uIdx + 1;
        final baseName = chapter.unitNames[uIdx % chapter.unitNames.length];
        final unitName = uIdx < chapter.unitNames.length
            ? baseName
            : '$baseName · ${tierSuffixes[(uIdx - chapter.unitNames.length) % tierSuffixes.length]}';
        final tasks = List<CurriculumTaskSpec>.generate(tPerUnit, (tIdx) {
          final taskNumber = tIdx + 1;
          final isMega = taskNumber % 5 == 0 || taskNumber == tPerUnit;
          final stageSlot = ((taskNumber - 1) % 10) + 1;
          final stageSpec = switch (stageSlot) {
            1 => (name: 'Word Spark', field: CognitiveField.verbalComprehension),
            2 => (name: 'Matrix Link', field: CognitiveField.fluidReasoning),
            3 => (name: 'Memory Echo', field: CognitiveField.workingMemory),
            4 => (name: 'Flash Scan', field: CognitiveField.processingSpeed),
            5 => (name: 'Silver Cup', field: CognitiveField.fluidReasoning),
            6 => (name: '3D Spin', field: CognitiveField.visualSpatial),
            7 => (name: 'Number Rush', field: CognitiveField.quantitativeReasoning),
            8 => (name: 'Sound Wave', field: CognitiveField.crystallizedKnowledge),
            9 => (name: 'Logic Leap', field: CognitiveField.logicalAbstract),
            _ => (name: 'Gold Crown', field: CognitiveField.logicalAbstract),
          };
          final globalIdx = globalCursor + uIdx * tPerUnit + taskNumber;
          return CurriculumTaskSpec(
            chapterIndex: chapter.chapterIndex,
            unitIndex: unitNumber,
            taskIndex: taskNumber,
            title: '$unitName • ${stageSpec.name}',
            competitionName: stageSpec.name,
            isMegaTask: isMega,
            questionCount: questionCountForTask(
              chapter.chapterIndex,
              unitNumber,
              taskNumber,
              tPerUnit,
            ),
            field: stageSpec.field,
            globalTaskIndex: globalIdx,
          );
        });
        return CurriculumUnitSpec(
          chapterIndex: chapter.chapterIndex,
          unitIndex: unitNumber,
          title: 'Unit $unitNumber: $unitName',
          subtitle: '${chapter.title} • ${chapter.eraLabel}',
          tasks: tasks,
        );
      }),
    );
    _unitsCache[idx] = units;
    return units;
  }

  /// 2 chapter-themed Bonus Expeditions per Unit (200 total across 100 units).
  static List<CurriculumTaskSpec> bonusTasksForUnit(
    int chapterIndex,
    int unitIndex,
  ) {
    final ch = chapterAt(chapterIndex);
    final pair = switch (ch.scene) {
      ChapterScene.jungle => (
          a: 'Canopy Mystery',
          b: 'Temple Cipher',
        ),
      ChapterScene.ancient => (
          a: 'Sphinx Riddle',
          b: 'Obelisk Sequence',
        ),
      ChapterScene.school => (
          a: 'Library Vault',
          b: 'Science Fair Trial',
        ),
      ChapterScene.college => (
          a: "Dean's Logic",
          b: 'Thesis Synthesis',
        ),
      ChapterScene.hospital => (
          a: 'Neural Pulse',
          b: 'Diagnostic Relay',
        ),
      ChapterScene.modern => (
          a: 'Studio Sprint',
          b: 'Design Matrix',
        ),
      ChapterScene.cyber => (
          a: 'Firewall Cipher',
          b: 'Neural Core',
        ),
      ChapterScene.ocean => (
          a: 'Abyssal Echo',
          b: 'Trench Compass',
        ),
      ChapterScene.mountain => (
          a: 'Glacier Ridge',
          b: 'Summit Ascent',
        ),
      ChapterScene.cosmic => (
          a: 'Galaxy Expedition',
          b: 'Black Hole Paradox',
        ),
    };
    return [
      CurriculumTaskSpec(
        chapterIndex: ch.chapterIndex,
        unitIndex: unitIndex,
        taskIndex: 5,
        title: '${ch.title} · ${pair.a}',
        competitionName: pair.a,
        isMegaTask: true,
        questionCount: questionsPerTask,
        field: CognitiveField.fluidReasoning,
      ),
      CurriculumTaskSpec(
        chapterIndex: ch.chapterIndex,
        unitIndex: unitIndex,
        taskIndex: 10,
        title: '${ch.title} · ${pair.b}',
        competitionName: pair.b,
        isMegaTask: true,
        questionCount: questionsPerTask,
        field: CognitiveField.logicalAbstract,
      ),
    ];
  }
}
