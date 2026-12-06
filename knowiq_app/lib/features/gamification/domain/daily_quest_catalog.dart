import '../../../core/utils/seeded_rng.dart';
import 'reward_engine.dart';

enum QuestCategory {
  progression('Progression'),
  accuracy('Accuracy'),
  skillDevelopment('Skill Development'),
  interactivePuzzle('Interactive Puzzle'),
  revision('Revision'),
  exploration('Exploration');

  final String label;
  const QuestCategory(this.label);
}

enum QuestDifficultyTier { easy, medium, challenging }

class DailyQuestTemplate {
  final String id;
  final QuestCategory category;
  final QuestDifficultyTier difficulty;
  final String title;
  final int target;
  final int bonusXp;
  final EngagementEventType triggerEvent;
  final String? puzzleFamily;
  final bool requiresMistakes;
  final bool requiresChapter2;
  final String actionRoute; // 'home_task', 'sound', 'puzzle', 'revision', 'mystery'

  const DailyQuestTemplate({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.title,
    required this.target,
    required this.bonusXp,
    required this.triggerEvent,
    this.puzzleFamily,
    this.requiresMistakes = false,
    this.requiresChapter2 = false,
    this.actionRoute = 'home_task',
  });
}

class DailyQuestProgress {
  final DailyQuestTemplate template;
  final int current;
  final bool rewarded;

  const DailyQuestProgress({
    required this.template,
    this.current = 0,
    this.rewarded = false,
  });

  bool get done => current >= template.target;
  double get ratio => (current / template.target).clamp(0.0, 1.0);

  DailyQuestProgress copyWith({int? current, bool? rewarded}) =>
      DailyQuestProgress(
        template: template,
        current: (current ?? this.current).clamp(0, template.target),
        rewarded: rewarded ?? this.rewarded,
      );

  Map<String, dynamic> toJson() => {
        'id': template.id,
        'current': current,
        'rewarded': rewarded,
      };

  factory DailyQuestProgress.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final tpl = DailyQuestCatalog.byId(id) ?? DailyQuestCatalog.allTemplates.first;
    return DailyQuestProgress(
      template: tpl,
      current: (json['current'] as num?)?.toInt() ?? 0,
      rewarded: json['rewarded'] as bool? ?? false,
    );
  }
}

/// 64 measurable, deterministic daily quest templates across 6 categories
/// matching unlocked content and user ability level.
abstract final class DailyQuestCatalog {
  static const List<DailyQuestTemplate> allTemplates = [
    // Progression Quests (12)
    DailyQuestTemplate(id: 'prog_01', category: QuestCategory.progression, difficulty: QuestDifficultyTier.easy, title: 'Complete 1 learning task today', target: 1, bonusXp: 15, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'prog_02', category: QuestCategory.progression, difficulty: QuestDifficultyTier.medium, title: 'Complete 2 tasks on your path', target: 2, bonusXp: 25, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'prog_03', category: QuestCategory.progression, difficulty: QuestDifficultyTier.challenging, title: 'Complete 3 tasks in one day', target: 3, bonusXp: 35, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'prog_04', category: QuestCategory.progression, difficulty: QuestDifficultyTier.easy, title: 'Answer 7 questions today', target: 7, bonusXp: 15, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'prog_05', category: QuestCategory.progression, difficulty: QuestDifficultyTier.medium, title: 'Answer 14 questions today', target: 14, bonusXp: 25, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'prog_06', category: QuestCategory.progression, difficulty: QuestDifficultyTier.challenging, title: 'Earn 60 XP from practice', target: 60, bonusXp: 30, triggerEvent: EngagementEventType.xpEarned),
    DailyQuestTemplate(id: 'prog_07', category: QuestCategory.progression, difficulty: QuestDifficultyTier.easy, title: 'Earn 30 XP today', target: 30, bonusXp: 15, triggerEvent: EngagementEventType.xpEarned),
    DailyQuestTemplate(id: 'prog_08', category: QuestCategory.progression, difficulty: QuestDifficultyTier.medium, title: 'Earn 90 XP today', target: 90, bonusXp: 30, triggerEvent: EngagementEventType.xpEarned),
    DailyQuestTemplate(id: 'prog_09', category: QuestCategory.progression, difficulty: QuestDifficultyTier.challenging, title: 'Earn 120 XP across any mode', target: 120, bonusXp: 40, triggerEvent: EngagementEventType.xpEarned),
    DailyQuestTemplate(id: 'prog_10', category: QuestCategory.progression, difficulty: QuestDifficultyTier.easy, title: 'Finish your daily warm-up session', target: 1, bonusXp: 15, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'prog_11', category: QuestCategory.progression, difficulty: QuestDifficultyTier.medium, title: 'Advance 2 steps in your chapter', target: 2, bonusXp: 25, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'prog_12', category: QuestCategory.progression, difficulty: QuestDifficultyTier.challenging, title: 'Complete 20 total questions', target: 20, bonusXp: 35, triggerEvent: EngagementEventType.questionAnswered),

    // Accuracy Quests (11)
    DailyQuestTemplate(id: 'acc_01', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.medium, title: 'Score 80%+ accuracy in a session', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.accuracyTargetReached),
    DailyQuestTemplate(id: 'acc_02', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.easy, title: 'Answer 5 questions correctly', target: 5, bonusXp: 15, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'acc_03', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.medium, title: 'Answer 10 questions correctly', target: 10, bonusXp: 25, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'acc_04', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.challenging, title: 'Hit 80%+ accuracy twice today', target: 2, bonusXp: 40, triggerEvent: EngagementEventType.accuracyTargetReached),
    DailyQuestTemplate(id: 'acc_05', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.easy, title: 'Complete a clean 80%+ round', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.accuracyTargetReached),
    DailyQuestTemplate(id: 'acc_06', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.medium, title: 'Solve 12 questions cleanly', target: 12, bonusXp: 25, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'acc_07', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.challenging, title: 'Complete 2 high-accuracy runs', target: 2, bonusXp: 35, triggerEvent: EngagementEventType.accuracyTargetReached),
    DailyQuestTemplate(id: 'acc_08', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.easy, title: 'Get 6 answers right today', target: 6, bonusXp: 15, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'acc_09', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.medium, title: 'Keep accuracy 80%+ in 1 session', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.accuracyTargetReached),
    DailyQuestTemplate(id: 'acc_10', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.challenging, title: 'Solve 18 questions today', target: 18, bonusXp: 35, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'acc_11', category: QuestCategory.accuracy, difficulty: QuestDifficultyTier.medium, title: 'Finish 2 steady sessions', target: 2, bonusXp: 25, triggerEvent: EngagementEventType.taskCompleted),

    // Skill Development Quests (11)
    DailyQuestTemplate(id: 'skill_01', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.medium, title: 'Complete 1 Acoustic IQ challenge', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.soundChallengeCompleted, actionRoute: 'sound'),
    DailyQuestTemplate(id: 'skill_02', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.challenging, title: 'Train ears with Sound IQ Suite', target: 1, bonusXp: 30, triggerEvent: EngagementEventType.soundChallengeCompleted, actionRoute: 'sound'),
    DailyQuestTemplate(id: 'skill_03', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.easy, title: 'Warm up Fluid & Logic skills', target: 1, bonusXp: 15, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'skill_04', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.medium, title: 'Boost working memory in 1 session', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'skill_05', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.challenging, title: 'Build processing agility (2 sessions)', target: 2, bonusXp: 30, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'skill_06', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.easy, title: 'Earn 25 XP in cognitive training', target: 25, bonusXp: 15, triggerEvent: EngagementEventType.xpEarned),
    DailyQuestTemplate(id: 'skill_07', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.medium, title: 'Earn 50 XP across any domain', target: 50, bonusXp: 25, triggerEvent: EngagementEventType.xpEarned),
    DailyQuestTemplate(id: 'skill_08', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.challenging, title: 'Finish Acoustic Suite cleanly', target: 1, bonusXp: 30, triggerEvent: EngagementEventType.soundChallengeCompleted, actionRoute: 'sound'),
    DailyQuestTemplate(id: 'skill_09', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.easy, title: 'Practice 8 brain items today', target: 8, bonusXp: 15, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'skill_10', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.medium, title: 'Achieve 80%+ on a skill check', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.accuracyTargetReached),
    DailyQuestTemplate(id: 'skill_11', category: QuestCategory.skillDevelopment, difficulty: QuestDifficultyTier.challenging, title: 'Earn 100 XP for mastery growth', target: 100, bonusXp: 35, triggerEvent: EngagementEventType.xpEarned),

    // Interactive Puzzle Quests (10)
    DailyQuestTemplate(id: 'puz_01', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.easy, title: 'Solve 1 interactive tactile puzzle', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_02', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.medium, title: 'Solve 2 tactile puzzles today', target: 2, bonusXp: 30, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_03', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.medium, title: 'Complete a Sliding Tile puzzle', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.puzzleCompleted, puzzleFamily: 'slidingTile', actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_04', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.medium, title: 'Complete a Circuit Connection puzzle', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.puzzleCompleted, puzzleFamily: 'circuitConnect', actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_05', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.easy, title: 'Solve a Balance Scale puzzle', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.puzzleCompleted, puzzleFamily: 'balanceScale', actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_06', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.easy, title: 'Complete a Shape Rotation exercise', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.puzzleCompleted, puzzleFamily: 'shapeRotation', actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_07', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.challenging, title: 'Solve 3 interactive puzzles', target: 3, bonusXp: 40, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_08', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.medium, title: 'Solve a tactile logic board', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_09', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.challenging, title: 'Solve 2 advanced tactile boards', target: 2, bonusXp: 35, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'puz_10', category: QuestCategory.interactivePuzzle, difficulty: QuestDifficultyTier.easy, title: 'Explore Interactive Puzzle Studio', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),

    // Revision Quests (10)
    DailyQuestTemplate(id: 'rev_01', category: QuestCategory.revision, difficulty: QuestDifficultyTier.easy, title: 'Review 1 missed puzzle cleanly', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.revisionCompleted, requiresMistakes: true, actionRoute: 'revision'),
    DailyQuestTemplate(id: 'rev_02', category: QuestCategory.revision, difficulty: QuestDifficultyTier.medium, title: 'Master 2 spaced-review items', target: 2, bonusXp: 30, triggerEvent: EngagementEventType.revisionCompleted, requiresMistakes: true, actionRoute: 'revision'),
    DailyQuestTemplate(id: 'rev_03', category: QuestCategory.revision, difficulty: QuestDifficultyTier.easy, title: 'Clear a retry queue item', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.revisionCompleted, requiresMistakes: true, actionRoute: 'revision'),
    DailyQuestTemplate(id: 'rev_04', category: QuestCategory.revision, difficulty: QuestDifficultyTier.medium, title: 'Practice spaced-recall cards', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.revisionCompleted, requiresMistakes: true, actionRoute: 'revision'),
    DailyQuestTemplate(id: 'rev_05', category: QuestCategory.revision, difficulty: QuestDifficultyTier.challenging, title: 'Clear 3 review puzzles today', target: 3, bonusXp: 35, triggerEvent: EngagementEventType.revisionCompleted, requiresMistakes: true, actionRoute: 'revision'),
    DailyQuestTemplate(id: 'rev_06', category: QuestCategory.revision, difficulty: QuestDifficultyTier.easy, title: 'Replay a completed path node', target: 1, bonusXp: 15, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'rev_07', category: QuestCategory.revision, difficulty: QuestDifficultyTier.medium, title: 'Reinforce foundation accuracy (80%+)', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.accuracyTargetReached),
    DailyQuestTemplate(id: 'rev_08', category: QuestCategory.revision, difficulty: QuestDifficultyTier.challenging, title: 'Complete 2 steady revision steps', target: 2, bonusXp: 30, triggerEvent: EngagementEventType.revisionCompleted, requiresMistakes: true, actionRoute: 'revision'),
    DailyQuestTemplate(id: 'rev_09', category: QuestCategory.revision, difficulty: QuestDifficultyTier.easy, title: 'Lock in 5 review answers', target: 5, bonusXp: 15, triggerEvent: EngagementEventType.questionAnswered),
    DailyQuestTemplate(id: 'rev_10', category: QuestCategory.revision, difficulty: QuestDifficultyTier.medium, title: 'Resolve 1 weak-spot question', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.revisionCompleted, requiresMistakes: true, actionRoute: 'revision'),

    // Exploration Quests (10)
    DailyQuestTemplate(id: 'exp_01', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.easy, title: 'Solve today’s Daily Mystery Puzzle', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.bonusTaskCompleted, actionRoute: 'mystery'),
    DailyQuestTemplate(id: 'exp_02', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.medium, title: 'Explore a Bonus or Mystery task', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.bonusTaskCompleted, actionRoute: 'mystery'),
    DailyQuestTemplate(id: 'exp_03', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.challenging, title: 'Discover Chapter 2+ terrain', target: 1, bonusXp: 30, triggerEvent: EngagementEventType.taskCompleted, requiresChapter2: true),
    DailyQuestTemplate(id: 'exp_04', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.easy, title: 'Open Interactive Puzzle Studio', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),
    DailyQuestTemplate(id: 'exp_05', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.medium, title: 'Try Sound IQ & Acoustic Suite', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.soundChallengeCompleted, actionRoute: 'sound'),
    DailyQuestTemplate(id: 'exp_06', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.challenging, title: 'Complete a Seeded Friend Duel', target: 1, bonusXp: 35, triggerEvent: EngagementEventType.duelCompleted),
    DailyQuestTemplate(id: 'exp_07', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.easy, title: 'Finish any daily bonus riddle set', target: 1, bonusXp: 20, triggerEvent: EngagementEventType.bonusTaskCompleted, actionRoute: 'mystery'),
    DailyQuestTemplate(id: 'exp_08', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.medium, title: 'Reach 40 XP exploring modes', target: 40, bonusXp: 25, triggerEvent: EngagementEventType.xpEarned),
    DailyQuestTemplate(id: 'exp_09', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.challenging, title: 'Explore 2 different challenge modes', target: 2, bonusXp: 35, triggerEvent: EngagementEventType.taskCompleted),
    DailyQuestTemplate(id: 'exp_10', category: QuestCategory.exploration, difficulty: QuestDifficultyTier.medium, title: 'Try a tactile spatial challenge', target: 1, bonusXp: 25, triggerEvent: EngagementEventType.puzzleCompleted, actionRoute: 'puzzle'),
  ];

  static DailyQuestTemplate? byId(String id) {
    for (final q in allTemplates) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// Generates 3 non-repeating, eligibility-filtered quests (Easy, Medium, Challenging).
  static List<DailyQuestProgress> generateForDay({
    required String dateStamp,
    required int currentChapter,
    required int sessionsCompleted,
    required bool hasMistakesQueue,
    List<String> previousDayQuestIds = const [],
  }) {
    final seed = SeededRng.hashSeed('quests_${dateStamp}_ch$currentChapter');
    final rng = SeededRng(seed);

    bool isEligible(DailyQuestTemplate t) {
      if (t.requiresMistakes && !hasMistakesQueue) return false;
      if (t.requiresChapter2 && currentChapter < 2) return false;
      if (sessionsCompleted == 0 && t.triggerEvent == EngagementEventType.duelCompleted) {
        return false; // Let brand new users finish onboarding/home tasks before duels
      }
      return true;
    }

    DailyQuestTemplate pickTier(
      QuestDifficultyTier desired,
      Set<QuestCategory> usedCategories,
    ) {
      final eligible = allTemplates.where(isEligible).toList();
      var candidates = eligible
          .where((t) =>
              t.difficulty == desired &&
              !usedCategories.contains(t.category) &&
              !previousDayQuestIds.contains(t.id))
          .toList();
      if (candidates.isEmpty) {
        candidates = eligible
            .where((t) =>
                t.difficulty == desired && !usedCategories.contains(t.category))
            .toList();
      }
      if (candidates.isEmpty) {
        candidates = eligible
            .where((t) => !usedCategories.contains(t.category))
            .toList();
      }
      if (candidates.isEmpty) {
        candidates = eligible;
      }
      final shuffled = rng.shuffled(candidates);
      return shuffled.first;
    }

    final usedCats = <QuestCategory>{};
    // New learners start with Easy + Easy/Medium mix
    final q1 = pickTier(QuestDifficultyTier.easy, usedCats);
    usedCats.add(q1.category);
    final q2 = pickTier(QuestDifficultyTier.medium, usedCats);
    usedCats.add(q2.category);
    final q3 = pickTier(
      sessionsCompleted < 2
          ? QuestDifficultyTier.medium
          : QuestDifficultyTier.challenging,
      usedCats,
    );

    return [
      DailyQuestProgress(template: q1),
      DailyQuestProgress(template: q2),
      DailyQuestProgress(template: q3),
    ];
  }

  /// Applies an [EngagementEvent] across active daily quests immutably.
  static List<DailyQuestProgress> applyEvent(
    List<DailyQuestProgress> quests,
    EngagementEvent event,
  ) {
    return quests.map((q) {
      final tpl = q.template;
      if (q.done || tpl.triggerEvent != event.type) return q;
      if (tpl.puzzleFamily != null &&
          event.puzzleFamily != null &&
          tpl.puzzleFamily != event.puzzleFamily) {
        return q;
      }
      return q.copyWith(current: q.current + event.value);
    }).toList();
  }
}
