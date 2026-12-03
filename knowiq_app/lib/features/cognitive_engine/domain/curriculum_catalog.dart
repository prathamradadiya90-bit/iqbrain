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
  });

  final int chapterIndex; // 1..10
  final int unitIndex; // 1..10
  final int taskIndex; // 1..10
  final String title;
  final String competitionName;
  final bool isMegaTask;
  final int questionCount; // Always 10 questions per task
  final CognitiveField field;

  /// Deterministic global task number (1..1000).
  int get globalTaskIndex =>
      (chapterIndex - 1) * 100 + (unitIndex - 1) * 10 + taskIndex;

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

  static List<CurriculumUnitSpec> unitsForChapter(int chapterIndex) {
    final chapter = chapterAt(chapterIndex);
    final fields = CognitiveField.values;
    return List<CurriculumUnitSpec>.generate(unitsPerChapter, (uIdx) {
      final unitNumber = uIdx + 1;
      final unitName = chapter.unitNames[uIdx];
      final tasks = List<CurriculumTaskSpec>.generate(tasksPerUnit, (tIdx) {
        final taskNumber = tIdx + 1;
        final isMega = taskNumber == 5 || taskNumber == 10;
        final field = fields[(chapterIndex + uIdx + tIdx) % fields.length];
        final taskVerb = switch (taskNumber) {
          1 => 'Warmup',
          2 => 'Sprint',
          3 => 'Pattern Drill',
          4 => 'Speed Check',
          5 => 'Mid-Unit Mega Boss',
          6 => 'Logic Twist',
          7 => 'Cross-Field Mix',
          8 => 'Precision Run',
          9 => 'Qualifier Heat',
          _ => '${chapter.competitionTitle} (Mega)',
        };
        return CurriculumTaskSpec(
          chapterIndex: chapter.chapterIndex,
          unitIndex: unitNumber,
          taskIndex: taskNumber,
          title: '$unitName • $taskVerb',
          competitionName: isMega
              ? '${chapter.competitionTitle} • U$unitNumber'
              : '$unitName Challenge #$taskNumber',
          isMegaTask: isMega,
          questionCount: questionsPerTask,
          field: field,
        );
      });
      return CurriculumUnitSpec(
        chapterIndex: chapter.chapterIndex,
        unitIndex: unitNumber,
        title: 'Unit $unitNumber: $unitName',
        subtitle: '${chapter.title} • ${chapter.eraLabel}',
        tasks: tasks,
      );
    });
  }
}
