import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/sound_fx_service.dart';
import '../../core/widgets/know_brand_widgets.dart';
import '../cognitive_engine/domain/cognitive_field.dart';
import '../cognitive_engine/domain/curriculum_catalog.dart';
import '../cognitive_engine/domain/elo_engine.dart';
import '../cognitive_engine/domain/irt_engine.dart';
import '../cognitive_engine/domain/question_item.dart';
import '../cognitive_engine/data/item_repository.dart';
import '../gamification/domain/collectibles_catalog.dart';
import '../gamification/domain/daily_quest_catalog.dart';
import '../gamification/domain/reward_engine.dart';
import '../puzzles/domain/tactile_puzzle_engine.dart';
import '../monetization/data/ad_consent_service.dart';
import '../monetization/domain/ad_policy_guard.dart';

class MistakeRecord {
  final QuestionItem item;
  final DateTime nextDue;
  final int stage; // 1 (+1d), 2 (+3d), 3 (+7d)

  const MistakeRecord({
    required this.item,
    required this.nextDue,
    this.stage = 1,
  });

  Map<String, dynamic> toJson() => {
        'item': item.toJson(),
        'nextDue': nextDue.toIso8601String(),
        'stage': stage,
      };

  factory MistakeRecord.fromJson(Map<String, dynamic> json) => MistakeRecord(
        item: QuestionItem.fromJson(json['item'] as Map<String, dynamic>),
        nextDue: DateTime.tryParse(json['nextDue'] as String? ?? '') ??
            DateTime.now(),
        stage: (json['stage'] as num?)?.toInt() ?? 1,
      );
}

class WeeklyPoint {
  final String label;
  final int index;
  final int margin;
  final DateTime? recordedAt;
  const WeeklyPoint(this.label, this.index, this.margin, [this.recordedAt]);

  Map<String, dynamic> toJson() => {
        'label': label,
        'index': index,
        'margin': margin,
        if (recordedAt != null) 'recordedAt': recordedAt!.toIso8601String(),
      };

  factory WeeklyPoint.fromJson(Map<String, dynamic> json) => WeeklyPoint(
        json['label'] as String? ?? 'S1',
        (json['index'] as num?)?.toInt() ?? 100,
        (json['margin'] as num?)?.toInt() ?? 12,
        DateTime.tryParse(json['recordedAt'] as String? ?? ''),
      );
}

class PausedWorkoutSnapshot {
  final String title;
  final int questionIndex;
  final List<QuestionItem> items;
  final List<bool> outcomes;
  final List<QuestionItem> missedItems;
  final bool countsAsTry;
  final bool untimed;
  final bool advancesPath;

  const PausedWorkoutSnapshot({
    required this.title,
    required this.questionIndex,
    required this.items,
    this.outcomes = const [],
    this.missedItems = const [],
    this.countsAsTry = true,
    this.untimed = true,
    this.advancesPath = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'questionIndex': questionIndex,
        'items': items.map((q) => q.toJson()).toList(),
        'outcomes': outcomes,
        'missedItems': missedItems.map((q) => q.toJson()).toList(),
        'countsAsTry': countsAsTry,
        'untimed': untimed,
        'advancesPath': advancesPath,
      };

  factory PausedWorkoutSnapshot.fromJson(Map<String, dynamic> json) =>
      PausedWorkoutSnapshot(
        title: json['title'] as String? ?? 'Daily Workout',
        questionIndex: (json['questionIndex'] as num?)?.toInt() ?? 0,
        items: (json['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(QuestionItem.fromJson)
            .toList(),
        outcomes: (json['outcomes'] as List<dynamic>? ?? const [])
            .map((e) => e == true)
            .toList(),
        missedItems: (json['missedItems'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(QuestionItem.fromJson)
            .toList(),
        countsAsTry: json['countsAsTry'] as bool? ?? true,
        untimed: json['untimed'] as bool? ?? true,
        advancesPath: json['advancesPath'] as bool? ?? false,
      );
}

class AchievementBadge {
  final String id;
  final String title;
  final String subtitle;
  final bool unlocked;
  final String category;
  final double progress;
  final String progressLabel;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.unlocked,
    this.category = 'Milestone',
    this.progress = 0.0,
    this.progressLabel = '',
  });
}

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool unread;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.unread = true,
  });

  AppNotificationItem copyWith({bool? unread}) => AppNotificationItem(
        id: id,
        title: title,
        body: body,
        timeLabel: timeLabel,
        unread: unread ?? this.unread,
      );
}

class FriendConnection {
  final String id;
  final String nickname;
  final int sharedStreakDays;
  final int weeklySessions;
  final bool nudgedToday;

  const FriendConnection({
    required this.id,
    required this.nickname,
    this.sharedStreakDays = 1,
    this.weeklySessions = 3,
    this.nudgedToday = false,
  });

  FriendConnection copyWith({
    int? sharedStreakDays,
    int? weeklySessions,
    bool? nudgedToday,
  }) =>
      FriendConnection(
        id: id,
        nickname: nickname,
        sharedStreakDays: sharedStreakDays ?? this.sharedStreakDays,
        weeklySessions: weeklySessions ?? this.weeklySessions,
        nudgedToday: nudgedToday ?? this.nudgedToday,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nickname': nickname,
        'sharedStreakDays': sharedStreakDays,
        'weeklySessions': weeklySessions,
        'nudgedToday': nudgedToday,
      };

  factory FriendConnection.fromJson(Map<String, dynamic> json) =>
      FriendConnection(
        id: json['id'] as String? ?? 'f1',
        nickname: json['nickname'] as String? ?? 'Friend',
        sharedStreakDays: (json['sharedStreakDays'] as num?)?.toInt() ?? 1,
        weeklySessions: (json['weeklySessions'] as num?)?.toInt() ?? 0,
        nudgedToday: json['nudgedToday'] as bool? ?? false,
      );
}

/// Seeded 7-question "Beat My Score" Friend Mini-Duel record.
class FriendDuelRecord {
  final String id;
  final String opponentName;
  final int seed;
  final int myScore;
  final int friendScore;
  final int totalQuestions;
  final String createdIso;

  const FriendDuelRecord({
    required this.id,
    required this.opponentName,
    required this.seed,
    required this.myScore,
    required this.friendScore,
    this.totalQuestions = 7,
    required this.createdIso,
  });

  bool get isWin => myScore > friendScore;
  bool get isTie => myScore == friendScore;

  Map<String, dynamic> toJson() => {
        'id': id,
        'opponentName': opponentName,
        'seed': seed,
        'myScore': myScore,
        'friendScore': friendScore,
        'totalQuestions': totalQuestions,
        'createdIso': createdIso,
      };

  factory FriendDuelRecord.fromJson(Map<String, dynamic> json) =>
      FriendDuelRecord(
        id: json['id'] as String? ?? 'duel_1',
        opponentName: json['opponentName'] as String? ?? 'Friend',
        seed: (json['seed'] as num?)?.toInt() ?? 1001,
        myScore: (json['myScore'] as num?)?.toInt() ?? 0,
        friendScore: (json['friendScore'] as num?)?.toInt() ?? 0,
        totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 7,
        createdIso: json['createdIso'] as String? ?? '',
      );
}

class NotificationPrefs {
  final bool masterEnabled;
  final bool dailyReminder;
  final bool streakAtRisk;
  final bool freezeUsed;
  final bool achievement;
  final bool mistakesRevision;
  final bool dailyPuzzle;
  final bool friendActivity;
  final bool weeklySummary;
  final bool monthlyCheck;
  final bool welcomeBack;
  final bool promoOffers; // 18+ separate opt-in only
  final bool weekdaysOnly;
  final String? pausedUntilIso;

  const NotificationPrefs({
    this.masterEnabled = true,
    this.dailyReminder = true,
    this.streakAtRisk = true,
    this.freezeUsed = true,
    this.achievement = true,
    this.mistakesRevision = true,
    this.dailyPuzzle = false,
    this.friendActivity = true,
    this.weeklySummary = true,
    this.monthlyCheck = true,
    this.welcomeBack = true,
    this.promoOffers = false,
    this.weekdaysOnly = false,
    this.pausedUntilIso,
  });

  NotificationPrefs copyWith({
    bool? masterEnabled,
    bool? dailyReminder,
    bool? streakAtRisk,
    bool? freezeUsed,
    bool? achievement,
    bool? mistakesRevision,
    bool? dailyPuzzle,
    bool? friendActivity,
    bool? weeklySummary,
    bool? monthlyCheck,
    bool? welcomeBack,
    bool? promoOffers,
    bool? weekdaysOnly,
    String? pausedUntilIso,
    bool clearPause = false,
  }) =>
      NotificationPrefs(
        masterEnabled: masterEnabled ?? this.masterEnabled,
        dailyReminder: dailyReminder ?? this.dailyReminder,
        streakAtRisk: streakAtRisk ?? this.streakAtRisk,
        freezeUsed: freezeUsed ?? this.freezeUsed,
        achievement: achievement ?? this.achievement,
        mistakesRevision: mistakesRevision ?? this.mistakesRevision,
        dailyPuzzle: dailyPuzzle ?? this.dailyPuzzle,
        friendActivity: friendActivity ?? this.friendActivity,
        weeklySummary: weeklySummary ?? this.weeklySummary,
        monthlyCheck: monthlyCheck ?? this.monthlyCheck,
        welcomeBack: welcomeBack ?? this.welcomeBack,
        promoOffers: promoOffers ?? this.promoOffers,
        weekdaysOnly: weekdaysOnly ?? this.weekdaysOnly,
        pausedUntilIso:
            clearPause ? null : (pausedUntilIso ?? this.pausedUntilIso),
      );

  Map<String, dynamic> toJson() => {
        'masterEnabled': masterEnabled,
        'dailyReminder': dailyReminder,
        'streakAtRisk': streakAtRisk,
        'freezeUsed': freezeUsed,
        'achievement': achievement,
        'mistakesRevision': mistakesRevision,
        'dailyPuzzle': dailyPuzzle,
        'friendActivity': friendActivity,
        'weeklySummary': weeklySummary,
        'monthlyCheck': monthlyCheck,
        'welcomeBack': welcomeBack,
        'promoOffers': promoOffers,
        'weekdaysOnly': weekdaysOnly,
        if (pausedUntilIso != null) 'pausedUntilIso': pausedUntilIso,
      };

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) =>
      NotificationPrefs(
        masterEnabled: json['masterEnabled'] as bool? ?? true,
        dailyReminder: json['dailyReminder'] as bool? ?? true,
        streakAtRisk: json['streakAtRisk'] as bool? ?? true,
        freezeUsed: json['freezeUsed'] as bool? ?? true,
        achievement: json['achievement'] as bool? ?? true,
        mistakesRevision: json['mistakesRevision'] as bool? ?? true,
        dailyPuzzle: json['dailyPuzzle'] as bool? ?? false,
        friendActivity: json['friendActivity'] as bool? ?? true,
        weeklySummary: json['weeklySummary'] as bool? ?? true,
        monthlyCheck: json['monthlyCheck'] as bool? ?? true,
        welcomeBack: json['welcomeBack'] as bool? ?? true,
        promoOffers: json['promoOffers'] as bool? ?? false,
        weekdaysOnly: json['weekdaysOnly'] as bool? ?? false,
        pausedUntilIso: json['pausedUntilIso'] as String?,
      );
}

class AppState {
  final bool isHydrated;
  final String? userName;
  final String? userGender;
  final String? userDob;
  final String? userCountry;
  final String? userLanguage;
  final bool isGoogleAuth;
  final String? userEmail;
  final int? userAge;
  final AgeBand ageBand;
  final bool hasCompletedBaseline;
  final bool pendingPlacementQuiz;
  final bool hasDismissedFirstTimeGuide;
  final bool comfortMode;
  final bool highContrast;
  final bool reducedMotion;
  final bool audioGuidance;
  final bool simplifiedInterface;
  final bool darkMode;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool celebrationEffectsEnabled;
  final bool useAlternateIcon;
  final KnowAvatarConfig avatarConfig;
  final List<String> interests;
  final String learningPreference;
  final bool remindersEnabled;
  final int reminderHour;
  final bool quietHoursEnabled;
  final bool parentConsentGranted;
  final String childName;
  final int childAge;
  final int childDailyCapMinutes;
  final int streakDays;
  final int streakFreezes;
  final List<bool> weekCompletion; // Mon..Sun
  final bool dailyMysteryCompleted;
  final List<bool> mysteryOutcomes;
  final TryEconomyState tryEconomy;
  final Map<CognitiveField, IrtEstimate> fieldEstimates;
  final Map<CognitiveField, int> fieldTiers;
  final Map<CognitiveField, List<bool>> recentWindows;
  final Map<String, DateTime> exposureHistory;
  final List<MistakeRecord> mistakesQueue;
  final List<WeeklyPoint> trendHistory;
  final int totalXp;
  final int sessionsCompleted;
  final int dailyGoal; // 1..3 sessions/day
  final int sessionsCompletedToday;
  final String lastSessionDate;
  final String lastCompletionDate;
  final String lastWeekStamp;
  final bool timedChallengeEnabled;
  final int? pausedQuestionIndex;
  final String? pausedSessionTitle;
  final PausedWorkoutSnapshot? pausedWorkout;
  final List<AppNotificationItem> notifications;
  final String photoBase64;
  final String cartoonPhotoBase64;
  final bool preferCartoonPhoto;
  final String? streakPausedUntilIso;
  final List<String> recentTierUps;
  final List<String> coachQuestionTimestampsIso;
  // v3.0 fields
  final String interfaceLang; // 'en' or 'hi'
  final String questionLang; // 'en' or 'hi'
  final String motivation; // 'focus', 'school', 'career', 'puzzles', 'fun'
  final int dailyMinutes; // 1 (Casual), 2 (Regular), 3 (Serious)
  final Map<CognitiveField, FieldEloState> fieldElos;
  final Map<String, ItemHealthStats> itemHealthMap;
  final List<String> reportedItemIds;
  final NotificationPrefs notificationPrefs;
  final List<FriendConnection> friendsList;
  final List<FriendDuelRecord> friendDuels;
  final String inviteCode;
  final int dailyHighAccSessions;
  final int dailySoundSessions;
  final bool dailyChestClaimed;
  final List<DailyQuestProgress> activeDailyQuests;
  final List<String> previousQuestIds;
  final String highestSeenClockIso;
  final List<String> processedEventIds;
  final List<RewardTransaction> rewardLedger;
  final int hintTokens;
  final String equippedThemeId;
  final List<String> blockedFriendIds;
  final bool leaguesEnabled;
  final bool lowPressureMode;
  final bool isGuest;
  final bool widgetPromptShown;
  final List<String> seenMechanicTips;
  final String? lastStreakBrokenAtIso;
  final int brokenStreakDays;
  final int dailyPlaySecondsUsed;
  final String joinDateIso;

  const AppState({
    this.isHydrated = false,
    this.userName,
    this.userGender,
    this.userDob,
    this.userCountry,
    this.userLanguage,
    this.isGoogleAuth = false,
    this.userEmail,
    this.userAge,
    this.ageBand = AgeBand.unknown,
    this.hasCompletedBaseline = false,
    this.pendingPlacementQuiz = false,
    this.hasDismissedFirstTimeGuide = false,
    this.comfortMode = false,
    this.highContrast = false,
    this.reducedMotion = false,
    this.audioGuidance = false,
    this.simplifiedInterface = false,
    this.darkMode = false,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.celebrationEffectsEnabled = true,
    this.useAlternateIcon = false,
    this.avatarConfig = const KnowAvatarConfig(),
    this.photoBase64 = '',
    this.cartoonPhotoBase64 = '',
    this.preferCartoonPhoto = true,
    this.streakPausedUntilIso,
    this.recentTierUps = const [],
    this.coachQuestionTimestampsIso = const [],
    this.interfaceLang = 'en',
    this.questionLang = 'en',
    this.motivation = 'focus',
    this.dailyMinutes = 2,
    this.fieldElos = const {},
    this.itemHealthMap = const {},
    this.reportedItemIds = const [],
    this.notificationPrefs = const NotificationPrefs(),
    this.friendsList = const [
      FriendConnection(
          id: 'fr_aman', nickname: 'Aman (India)', sharedStreakDays: 14, weeklySessions: 9),
      FriendConnection(
          id: 'fr_priya', nickname: 'Priya (India)', sharedStreakDays: 11, weeklySessions: 8),
      FriendConnection(
          id: 'fr_kenji', nickname: 'Kenji (Japan)', sharedStreakDays: 19, weeklySessions: 12),
      FriendConnection(
          id: 'fr_sophia', nickname: 'Sophia (USA)', sharedStreakDays: 8, weeklySessions: 7),
      FriendConnection(
          id: 'fr_lucas', nickname: 'Lucas (Brazil)', sharedStreakDays: 6, weeklySessions: 5),
      FriendConnection(
          id: 'fr_minjun', nickname: 'Min-Jun (S. Korea)', sharedStreakDays: 22, weeklySessions: 14),
      FriendConnection(
          id: 'fr_chloe', nickname: 'Chloé (France)', sharedStreakDays: 9, weeklySessions: 6),
      FriendConnection(
          id: 'fr_omar', nickname: 'Omar (UAE)', sharedStreakDays: 5, weeklySessions: 4),
    ],
    this.friendDuels = const [],
    this.inviteCode = 'KNOW-9042',
    this.dailyHighAccSessions = 0,
    this.dailySoundSessions = 0,
    this.dailyChestClaimed = false,
    this.activeDailyQuests = const [],
    this.previousQuestIds = const [],
    this.highestSeenClockIso = '',
    this.processedEventIds = const [],
    this.rewardLedger = const [],
    this.hintTokens = 2,
    this.equippedThemeId = '',
    this.blockedFriendIds = const [],
    this.leaguesEnabled = true,
    this.lowPressureMode = false,
    this.isGuest = true,
    this.widgetPromptShown = false,
    this.seenMechanicTips = const [],
    this.lastStreakBrokenAtIso,
    this.brokenStreakDays = 0,
    this.dailyPlaySecondsUsed = 0,
    this.joinDateIso = '2026-12-03',
    this.interests = const ['Logic & Puzzles', 'Pattern Recognition', 'Memory Boost'],
    this.learningPreference = 'Mixed Challenges',
    this.remindersEnabled = true,
    this.reminderHour = 18,
    this.quietHoursEnabled = true,
    this.parentConsentGranted = false,
    this.childName = 'Leo',
    this.childAge = 9,
    this.childDailyCapMinutes = 15,
    this.streakDays = 0,
    this.streakFreezes = 1,
    this.weekCompletion = const [false, false, false, false, false, false, false],
    this.dailyMysteryCompleted = false,
    this.mysteryOutcomes = const [],
    this.tryEconomy = const TryEconomyState(),
    this.fieldEstimates = const {},
    this.fieldTiers = const {},
    this.recentWindows = const {},
    this.exposureHistory = const {},
    this.mistakesQueue = const [],
    this.trendHistory = const [],
    this.totalXp = 0,
    this.sessionsCompleted = 0,
    this.dailyGoal = 1,
    this.sessionsCompletedToday = 0,
    this.lastSessionDate = '',
    this.lastCompletionDate = '',
    this.lastWeekStamp = '',
    this.timedChallengeEnabled = false,
    this.pausedQuestionIndex,
    this.pausedSessionTitle,
    this.pausedWorkout,
    this.notifications = const [
      AppNotificationItem(
        id: 'n1',
        title: 'Your 2 minutes are ready',
        body: 'One short task keeps your daily habit moving calmly.',
        timeLabel: 'Today',
      ),
      AppNotificationItem(
        id: 'n2',
        title: 'Honest Progress Tracking',
        body: 'Skill trends update after every finished session.',
        timeLabel: 'Info',
      ),
    ],
  });

  bool get isStreakPaused {
    final iso = streakPausedUntilIso;
    if (iso == null || iso.isEmpty) return false;
    final until = DateTime.tryParse(iso);
    return until != null && until.isAfter(DateTime.now());
  }

  String get activePhotoBase64 => !avatarConfig.usePhoto
      ? ''
      : (preferCartoonPhoto && cartoonPhotoBase64.isNotEmpty)
          ? cartoonPhotoBase64
          : photoBase64;

  AgeTier get ageTier => AgeTier.fromAge(userAge);

  bool get hasCompletedOnboarding =>
      (userAge != null && userAge! > 0);

  bool get effectiveTimedMode =>
      timedChallengeEnabled &&
      !comfortMode &&
      !ageTier.untimedDefault &&
      !ageBand.isChildOrUnknown;

  int get goalProgressCount => sessionsCompletedToday.clamp(0, dailyGoal);

  int get currentLevel => 1 + (totalXp ~/ 200);
  int get xpIntoLevel => totalXp % 200;
  double get levelProgress => xpIntoLevel / 200.0;
  int get xpToNextLevel => 200 - xpIntoLevel;

  int get exploredSkillCount =>
      fieldEstimates.values.where((e) => e.attemptCount > 0).length;

  int get weeklyActiveDays => weekCompletion.where((d) => d).length;
  bool get earnedWeeklyRingBadge => weeklyActiveDays >= 5;

  /// Highest reached chapter index (1..10) driving collectible Chapter Crests & Frames.
  int get highestUnlockedChapter =>
      CurriculumCatalog.progressPositionForSessions(sessionsCompleted).chapterIndex;

  /// Frame 0 is starter; frames 1..9 unlock by reaching chapter (i+1) or building a streak >= i*3.
  bool isFrameUnlocked(int frameIndex) {
    if (frameIndex <= 0) return true;
    return (frameIndex + 1) <= highestUnlockedChapter ||
        streakDays >= frameIndex * 3;
  }

  /// Personalized 3 daily missions from the 64-template [DailyQuestCatalog],
  /// auto-filtered for unlocked content and ability level.
  List<DailyQuestProgress> get effectiveDailyQuests {
    if (activeDailyQuests.isNotEmpty) return activeDailyQuests;
    final stamp = lastSessionDate.isNotEmpty
        ? lastSessionDate
        : DateTime.now().toIso8601String().substring(0, 10);
    return DailyQuestCatalog.generateForDay(
      dateStamp: stamp,
      currentChapter: highestUnlockedChapter,
      sessionsCompleted: sessionsCompleted,
      hasMistakesQueue: mistakesQueue.isNotEmpty,
      previousDayQuestIds: previousQuestIds,
    );
  }

  /// Backwards-compatible summary tuples used by Home cards.
  List<({String id, String title, int current, int target, bool done})>
      get dailyChestMissions {
    return [
      for (final q in effectiveDailyQuests)
        (
          id: q.template.id,
          title: q.template.title,
          current: q.current,
          target: q.template.target,
          done: q.done,
        ),
    ];
  }

  bool get allDailyQuestsDone => effectiveDailyQuests.every((q) => q.done);
  bool get canClaimDailyChest => allDailyQuestsDone && !dailyChestClaimed;

  static const int maxCoachQuestionsPer24Hours = 3;

  List<DateTime> recentCoachQuestions(DateTime now) =>
      coachQuestionTimestampsIso
          .map(DateTime.tryParse)
          .whereType<DateTime>()
          .where((t) => now.difference(t) < const Duration(hours: 24))
          .toList()
        ..sort();

  int coachQuestionsRemaining24h(DateTime now) =>
      (maxCoachQuestionsPer24Hours - recentCoachQuestions(now).length)
          .clamp(0, maxCoachQuestionsPer24Hours);

  Duration? timeUntilNextCoachSlot(DateTime now) {
    final recent = recentCoachQuestions(now);
    if (recent.length < maxCoachQuestionsPer24Hours) return null;
    final unlock = recent.first.add(const Duration(hours: 24));
    return unlock.isAfter(now) ? unlock.difference(now) : Duration.zero;
  }

  bool get canRepairStreak {
    final iso = lastStreakBrokenAtIso;
    if (iso == null || iso.isEmpty) return false;
    if (brokenStreakDays <= 0 && streakDays > 0) return false;
    final brokenAt = DateTime.tryParse(iso);
    if (brokenAt == null) return false;
    return DateTime.now().difference(brokenAt).inHours <= 48;
  }

  bool get isChildDailyCapReached =>
      ageBand.isChildOrUnknown &&
      dailyPlaySecondsUsed >= childDailyCapMinutes * 60;

  int get childCapRemainingSeconds =>
      (childDailyCapMinutes * 60 - dailyPlaySecondsUsed)
          .clamp(0, childDailyCapMinutes * 60);

  /// Returns mistakes prioritized with due/overdue spaced-repetition items first.
  List<MistakeRecord> sortedMistakesByDue([DateTime? nowOverride]) {
    final now = nowOverride ?? DateTime.now();
    final due = <MistakeRecord>[];
    final upcoming = <MistakeRecord>[];
    for (final m in mistakesQueue) {
      if (!m.nextDue.isAfter(now)) {
        due.add(m);
      } else {
        upcoming.add(m);
      }
    }
    due.sort((a, b) => a.nextDue.compareTo(b.nextDue));
    upcoming.sort((a, b) => a.nextDue.compareTo(b.nextDue));
    return [...due, ...upcoming];
  }

  int dueMistakesCount([DateTime? nowOverride]) {
    final now = nowOverride ?? DateTime.now();
    return mistakesQueue.where((m) => !m.nextDue.isAfter(now)).length;
  }

  CognitiveField get weakestField {
    final sorted = CognitiveField.values.toList()
      ..sort((a, b) => (fieldElos[a]?.rating ?? 1150.0)
          .compareTo(fieldElos[b]?.rating ?? 1150.0));
    return sorted.first;
  }

  List<AchievementBadge> get achievements {
    final explored = exploredSkillCount;
    final totalFields = CognitiveField.values.length;
    return [
      AchievementBadge(
        id: 'first_session',
        title: 'First Step',
        subtitle: 'Finish your first brain practice session',
        unlocked: sessionsCompleted >= 1,
        category: 'Effort',
        progress: sessionsCompleted >= 1 ? 1.0 : 0.0,
        progressLabel: '${sessionsCompleted.clamp(0, 1)} / 1',
      ),
      AchievementBadge(
        id: 'weekly_ring',
        title: '5-of-7 Weekly Ring',
        subtitle: 'Practise 5 days in a week',
        unlocked: earnedWeeklyRingBadge,
        category: 'Consistency',
        progress: (weeklyActiveDays / 5).clamp(0.0, 1.0),
        progressLabel: '${weeklyActiveDays.clamp(0, 5)} / 5 days',
      ),
      AchievementBadge(
        id: 'streak_7',
        title: '7-Day Habit',
        subtitle: 'Practise 7 days in a row',
        unlocked: streakDays >= 7,
        category: 'Milestone',
        progress: (streakDays / 7).clamp(0.0, 1.0),
        progressLabel: '${streakDays.clamp(0, 7)} / 7 days',
      ),
      AchievementBadge(
        id: 'mystery_solver',
        title: 'Daily Puzzle Solver',
        subtitle: 'Finish the shared Daily KnowIQ Puzzle',
        unlocked: dailyMysteryCompleted,
        category: 'Curiosity',
        progress: dailyMysteryCompleted ? 1.0 : 0.0,
        progressLabel: dailyMysteryCompleted ? '1 / 1' : '0 / 1',
      ),
      AchievementBadge(
        id: 'all_9',
        title: '9-Field Explorer',
        subtitle: 'Try all 9 cognitive fields ($explored of $totalFields)',
        unlocked: explored >= totalFields,
        category: 'Mastery',
        progress: (explored / totalFields).clamp(0.0, 1.0),
        progressLabel: '$explored / $totalFields',
      ),
      AchievementBadge(
        id: 'xp_400',
        title: 'Steady Growth',
        subtitle: 'Earn 400+ practice points',
        unlocked: totalXp >= 400,
        category: 'Growth',
        progress: (totalXp / 400).clamp(0.0, 1.0),
        progressLabel: '${totalXp.clamp(0, 400)} / 400 XP',
      ),
    ];
  }

  List<({String title, bool done, int bonusXp})> get dailyQuests => [
        (
          title: dailyGoal == 1
              ? 'Finish 1 daily workout'
              : 'Finish $dailyGoal workouts today',
          done: goalProgressCount >= dailyGoal,
          bonusXp: 25,
        ),
        (
          title: 'Solve today\'s 4-riddle Daily Mystery',
          done: dailyMysteryCompleted,
          bonusXp: 15,
        ),
        (
          title: mistakesQueue.isNotEmpty
              ? 'Clear your retry queue (${mistakesQueue.length} waiting)'
              : 'Keep your retry queue at zero',
          done: sessionsCompleted > 0 && mistakesQueue.isEmpty,
          bonusXp: 10,
        ),
      ];

  CognitiveField get recommendedField {
    final matching = CognitiveField.values.where((f) {
      final text = '${f.title} ${f.shortName}'.toLowerCase();
      return interests.any((tag) =>
          text.contains(tag.split(' ').first.toLowerCase()));
    }).toList();
    final pool = List<CognitiveField>.from(
      matching.isNotEmpty ? matching : CognitiveField.values,
    );
    pool.sort((a, b) => (fieldEstimates[a]?.attemptCount ?? 0)
        .compareTo(fieldEstimates[b]?.attemptCount ?? 0));
    return pool.first;
  }

  List<AppNotificationItem> get dynamicNotifications {
    final items = <AppNotificationItem>[
      if (pausedWorkout != null)
        AppNotificationItem(
          id: 'dyn_paused',
          title: 'Workout Paused',
          body:
              '${pausedWorkout!.title} saved at puzzle ${pausedWorkout!.questionIndex + 1}/${pausedWorkout!.items.length}.',
          timeLabel: 'In progress',
          unread: false,
        ),
      if (mistakesQueue.isNotEmpty)
        AppNotificationItem(
          id: 'dyn_retry',
          title: '${mistakesQueue.length} Puzzles Ready to Retry',
          body: 'A quick review turns missed puzzles into lasting mastery.',
          timeLabel: 'Ready',
          unread: false,
        ),
      if (!dailyMysteryCompleted)
        AppNotificationItem(
          id: 'dyn_mystery',
          title: 'Daily Mystery Unlocked',
          body: '4 free bonus riddles are waiting on Home today.',
          timeLabel: 'Today',
          unread: false,
        ),
      for (final notif in AppStrings.engagingNotifications(
        interfaceLang,
        streakDays,
        CurriculumCatalog.progressPositionForSessions(sessionsCompleted)
            .unitIndex,
      ).asMap().entries)
        AppNotificationItem(
          id: 'dyn_playful_${notif.key}',
          title: notif.value['title']!,
          body: notif.value['body']!,
          timeLabel: notif.key == 0 ? 'Now' : 'Today',
          unread: notif.key == 0,
        ),
      for (final n in notifications) n,
    ];
    return items;
  }

  IrtEstimate get overallEstimate {
    if (fieldEstimates.isEmpty) return IrtEstimate.initial;
    final avgTheta = fieldEstimates.values
            .map((e) => e.thetaHat)
            .reduce((a, b) => a + b) /
        fieldEstimates.length;
    final totalItems = fieldEstimates.values
        .map((e) => e.attemptCount)
        .reduce((a, b) => a + b);
    final avgSe = fieldEstimates.values
            .map((e) => e.standardError)
            .reduce((a, b) => a + b) /
        fieldEstimates.length;
    return IrtEstimate(
      thetaHat: avgTheta,
      standardError: avgSe,
      attemptCount: totalItems,
    );
  }

  /// Rotates 2 cognitive fields per day across all 9 fields (5-day cycle),
  /// giving the user's weakest field an extra slot (Section 5.3).
  List<CognitiveField> todayFields(DateTime now) {
    final dayIdx = (now.difference(DateTime(2026, 1, 1)).inDays % 5).abs();
    final fields = CognitiveField.values;
    final f1 = fields[(dayIdx * 2) % fields.length];
    final secondIdx = (dayIdx * 2 + 1);
    final f2 = secondIdx < fields.length ? fields[secondIdx] : weakestField;
    return f1 == f2 ? [f1, fields[(f1.index + 1) % fields.length]] : [f1, f2];
  }

  AppState copyWith({
    bool? isHydrated,
    String? userName,
    String? userGender,
    String? userDob,
    String? userCountry,
    String? userLanguage,
    bool? isGoogleAuth,
    String? userEmail,
    int? userAge,
    bool clearAge = false,
    AgeBand? ageBand,
    bool? hasCompletedBaseline,
    bool? pendingPlacementQuiz,
    bool? hasDismissedFirstTimeGuide,
    bool? comfortMode,
    bool? highContrast,
    bool? reducedMotion,
    bool? audioGuidance,
    bool? simplifiedInterface,
    bool? darkMode,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? celebrationEffectsEnabled,
    bool? useAlternateIcon,
    KnowAvatarConfig? avatarConfig,
    String? photoBase64,
    String? cartoonPhotoBase64,
    bool? preferCartoonPhoto,
    String? streakPausedUntilIso,
    bool clearStreakPause = false,
    List<String>? recentTierUps,
    List<String>? coachQuestionTimestampsIso,
    String? interfaceLang,
    String? questionLang,
    String? motivation,
    int? dailyMinutes,
    Map<CognitiveField, FieldEloState>? fieldElos,
    Map<String, ItemHealthStats>? itemHealthMap,
    List<String>? reportedItemIds,
    NotificationPrefs? notificationPrefs,
    List<FriendConnection>? friendsList,
    List<FriendDuelRecord>? friendDuels,
    String? inviteCode,
    int? dailyHighAccSessions,
    int? dailySoundSessions,
    bool? dailyChestClaimed,
    List<DailyQuestProgress>? activeDailyQuests,
    List<String>? previousQuestIds,
    String? highestSeenClockIso,
    List<String>? processedEventIds,
    List<RewardTransaction>? rewardLedger,
    int? hintTokens,
    String? equippedThemeId,
    List<String>? blockedFriendIds,
    bool? leaguesEnabled,
    bool? lowPressureMode,
    bool? isGuest,
    bool? widgetPromptShown,
    List<String>? seenMechanicTips,
    String? lastStreakBrokenAtIso,
    bool clearStreakBroken = false,
    int? brokenStreakDays,
    int? dailyPlaySecondsUsed,
    String? joinDateIso,
    List<String>? interests,
    String? learningPreference,
    bool? remindersEnabled,
    int? reminderHour,
    bool? quietHoursEnabled,
    bool? parentConsentGranted,
    String? childName,
    int? childAge,
    int? childDailyCapMinutes,
    int? streakDays,
    int? streakFreezes,
    List<bool>? weekCompletion,
    bool? dailyMysteryCompleted,
    List<bool>? mysteryOutcomes,
    TryEconomyState? tryEconomy,
    Map<CognitiveField, IrtEstimate>? fieldEstimates,
    Map<CognitiveField, int>? fieldTiers,
    Map<CognitiveField, List<bool>>? recentWindows,
    Map<String, DateTime>? exposureHistory,
    List<MistakeRecord>? mistakesQueue,
    List<WeeklyPoint>? trendHistory,
    int? totalXp,
    int? sessionsCompleted,
    int? dailyGoal,
    int? sessionsCompletedToday,
    String? lastSessionDate,
    String? lastCompletionDate,
    String? lastWeekStamp,
    bool? timedChallengeEnabled,
    int? pausedQuestionIndex,
    String? pausedSessionTitle,
    PausedWorkoutSnapshot? pausedWorkout,
    bool clearPausedSession = false,
    List<AppNotificationItem>? notifications,
  }) {
    return AppState(
      isHydrated: isHydrated ?? this.isHydrated,
      userName: userName ?? this.userName,
      userGender: userGender ?? this.userGender,
      userDob: userDob ?? this.userDob,
      userCountry: userCountry ?? this.userCountry,
      userLanguage: userLanguage ?? this.userLanguage,
      isGoogleAuth: isGoogleAuth ?? this.isGoogleAuth,
      userEmail: userEmail ?? this.userEmail,
      userAge: clearAge ? null : (userAge ?? this.userAge),
      ageBand: ageBand ?? this.ageBand,
      hasCompletedBaseline: hasCompletedBaseline ?? this.hasCompletedBaseline,
      pendingPlacementQuiz: pendingPlacementQuiz ?? this.pendingPlacementQuiz,
      hasDismissedFirstTimeGuide:
          hasDismissedFirstTimeGuide ?? this.hasDismissedFirstTimeGuide,
      comfortMode: comfortMode ?? this.comfortMode,
      highContrast: highContrast ?? this.highContrast,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      audioGuidance: audioGuidance ?? this.audioGuidance,
      simplifiedInterface: simplifiedInterface ?? this.simplifiedInterface,
      darkMode: darkMode ?? this.darkMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      celebrationEffectsEnabled:
          celebrationEffectsEnabled ?? this.celebrationEffectsEnabled,
      useAlternateIcon: useAlternateIcon ?? this.useAlternateIcon,
      avatarConfig: avatarConfig ?? this.avatarConfig,
      photoBase64: photoBase64 ?? this.photoBase64,
      cartoonPhotoBase64: cartoonPhotoBase64 ?? this.cartoonPhotoBase64,
      preferCartoonPhoto: preferCartoonPhoto ?? this.preferCartoonPhoto,
      streakPausedUntilIso: clearStreakPause
          ? null
          : (streakPausedUntilIso ?? this.streakPausedUntilIso),
      recentTierUps: recentTierUps ?? this.recentTierUps,
      coachQuestionTimestampsIso:
          coachQuestionTimestampsIso ?? this.coachQuestionTimestampsIso,
      interfaceLang: interfaceLang ?? this.interfaceLang,
      questionLang: questionLang ?? this.questionLang,
      motivation: motivation ?? this.motivation,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      fieldElos: fieldElos ?? this.fieldElos,
      itemHealthMap: itemHealthMap ?? this.itemHealthMap,
      reportedItemIds: reportedItemIds ?? this.reportedItemIds,
      notificationPrefs: notificationPrefs ?? this.notificationPrefs,
      friendsList: friendsList ?? this.friendsList,
      friendDuels: friendDuels ?? this.friendDuels,
      inviteCode: inviteCode ?? this.inviteCode,
      dailyHighAccSessions: dailyHighAccSessions ?? this.dailyHighAccSessions,
      dailySoundSessions: dailySoundSessions ?? this.dailySoundSessions,
      dailyChestClaimed: dailyChestClaimed ?? this.dailyChestClaimed,
      activeDailyQuests: activeDailyQuests ?? this.activeDailyQuests,
      previousQuestIds: previousQuestIds ?? this.previousQuestIds,
      highestSeenClockIso: highestSeenClockIso ?? this.highestSeenClockIso,
      processedEventIds: processedEventIds ?? this.processedEventIds,
      rewardLedger: rewardLedger ?? this.rewardLedger,
      hintTokens: hintTokens ?? this.hintTokens,
      equippedThemeId: equippedThemeId ?? this.equippedThemeId,
      blockedFriendIds: blockedFriendIds ?? this.blockedFriendIds,
      leaguesEnabled: leaguesEnabled ?? this.leaguesEnabled,
      lowPressureMode: lowPressureMode ?? this.lowPressureMode,
      isGuest: isGuest ?? this.isGuest,
      widgetPromptShown: widgetPromptShown ?? this.widgetPromptShown,
      seenMechanicTips: seenMechanicTips ?? this.seenMechanicTips,
      lastStreakBrokenAtIso: clearStreakBroken
          ? null
          : (lastStreakBrokenAtIso ?? this.lastStreakBrokenAtIso),
      brokenStreakDays: clearStreakBroken
          ? 0
          : (brokenStreakDays ?? this.brokenStreakDays),
      dailyPlaySecondsUsed: dailyPlaySecondsUsed ?? this.dailyPlaySecondsUsed,
      joinDateIso: joinDateIso ?? this.joinDateIso,
      interests: interests ?? this.interests,
      learningPreference: learningPreference ?? this.learningPreference,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      parentConsentGranted: parentConsentGranted ?? this.parentConsentGranted,
      childName: childName ?? this.childName,
      childAge: childAge ?? this.childAge,
      childDailyCapMinutes: childDailyCapMinutes ?? this.childDailyCapMinutes,
      streakDays: streakDays ?? this.streakDays,
      streakFreezes: streakFreezes ?? this.streakFreezes,
      weekCompletion: weekCompletion ?? this.weekCompletion,
      dailyMysteryCompleted:
          dailyMysteryCompleted ?? this.dailyMysteryCompleted,
      mysteryOutcomes: mysteryOutcomes ?? this.mysteryOutcomes,
      tryEconomy: tryEconomy ?? this.tryEconomy,
      fieldEstimates: fieldEstimates ?? this.fieldEstimates,
      fieldTiers: fieldTiers ?? this.fieldTiers,
      recentWindows: recentWindows ?? this.recentWindows,
      exposureHistory: exposureHistory ?? this.exposureHistory,
      mistakesQueue: mistakesQueue ?? this.mistakesQueue,
      trendHistory: trendHistory ?? this.trendHistory,
      totalXp: totalXp ?? this.totalXp,
      sessionsCompleted: sessionsCompleted ?? this.sessionsCompleted,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      sessionsCompletedToday:
          sessionsCompletedToday ?? this.sessionsCompletedToday,
      lastSessionDate: lastSessionDate ?? this.lastSessionDate,
      lastCompletionDate: lastCompletionDate ?? this.lastCompletionDate,
      lastWeekStamp: lastWeekStamp ?? this.lastWeekStamp,
      timedChallengeEnabled:
          timedChallengeEnabled ?? this.timedChallengeEnabled,
      pausedQuestionIndex: clearPausedSession
          ? null
          : (pausedQuestionIndex ?? this.pausedQuestionIndex),
      pausedSessionTitle: clearPausedSession
          ? null
          : (pausedSessionTitle ?? this.pausedSessionTitle),
      pausedWorkout: clearPausedSession
          ? null
          : (pausedWorkout ?? this.pausedWorkout),
      notifications: notifications ?? this.notifications,
    );
  }
}

final adGatewayProvider = Provider<AdGateway>((ref) {
  final gateway = createPlatformAdGateway();
  ref.onDispose(gateway.dispose);
  return gateway;
});

final itemRepositoryProvider = Provider<ItemRepository>((ref) => ItemRepository());

final appControllerProvider =
    NotifierProvider<AppController, AppState>(AppController.new);

class AppController extends Notifier<AppState> {
  static const _prefsKey = 'knowiq_profile_v2';
  static const _widgetChannel = MethodChannel('com.knowiq.knowiq_app/widget');
  static const _reminderChannel = MethodChannel('com.knowiq.knowiq_app/reminders');
  Future<void> _persistChain = Future<void>.value();
  int _dataEpoch = 0;
  bool _mutatedBeforeHydrate = false;
  bool _claimingRewarded = false;

  static Future<void> _notifyHomeWidgetPlatform() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _widgetChannel.invokeMethod<void>('updateHomeWidget');
    } on MissingPluginException {
      // Headless unit/widget tests do not register Android platform channels.
    } catch (_) {}
  }

  static Future<void> _syncDailyReminderPlatform(AppState s) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final active = s.remindersEnabled &&
        s.notificationPrefs.masterEnabled &&
        s.notificationPrefs.dailyReminder &&
        !s.ageBand.isChildOrUnknown;
    try {
      await _reminderChannel.invokeMethod<void>(
        active ? 'scheduleDailyReminder' : 'cancelDailyReminder',
        active ? {'hour': s.reminderHour, 'enabled': true} : null,
      );
    } on MissingPluginException {
      // Headless unit/widget tests do not register Android platform channels.
    } catch (_) {}
  }

  /// Requests the Android 8.0+ home-screen widget pin prompt when supported.
  Future<bool> requestPinHomeWidget() async {
    markWidgetPromptShown();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final pinned = await _widgetChannel.invokeMethod<bool>('pinHomeWidget');
      return pinned ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static ({
    int streakDays,
    int streakFreezes,
    String? lastStreakBrokenAtIso,
    int brokenStreakDays,
  }) _computeStreakRollover({
    required DateTime now,
    required String lastCompletionDate,
    required int streakDays,
    required int streakFreezes,
    required String? streakPausedUntilIso,
    required String? lastStreakBrokenAtIso,
    int brokenStreakDays = 0,
  }) {
    if (streakDays <= 0 || lastCompletionDate.isEmpty) {
      return (
        streakDays: streakDays,
        streakFreezes: streakFreezes,
        lastStreakBrokenAtIso: lastStreakBrokenAtIso,
        brokenStreakDays: brokenStreakDays,
      );
    }
    final prevComp = DateTime.tryParse(lastCompletionDate);
    if (prevComp == null) {
      return (
        streakDays: streakDays,
        streakFreezes: streakFreezes,
        lastStreakBrokenAtIso: lastStreakBrokenAtIso,
        brokenStreakDays: brokenStreakDays,
      );
    }
    final todayCal = DateTime(now.year, now.month, now.day);
    final prevCal = DateTime(prevComp.year, prevComp.month, prevComp.day);
    final missedDays = todayCal.difference(prevCal).inDays - 1;
    if (missedDays <= 0) {
      return (
        streakDays: streakDays,
        streakFreezes: streakFreezes,
        lastStreakBrokenAtIso: lastStreakBrokenAtIso,
        brokenStreakDays: brokenStreakDays,
      );
    }
    final pauseUntil = streakPausedUntilIso == null
        ? null
        : DateTime.tryParse(streakPausedUntilIso);
    if (pauseUntil != null && !pauseUntil.isBefore(todayCal)) {
      return (
        streakDays: streakDays,
        streakFreezes: streakFreezes,
        lastStreakBrokenAtIso: lastStreakBrokenAtIso,
        brokenStreakDays: brokenStreakDays,
      );
    }
    if (streakFreezes >= missedDays) {
      return (
        streakDays: streakDays,
        streakFreezes: streakFreezes - missedDays,
        lastStreakBrokenAtIso: lastStreakBrokenAtIso,
        brokenStreakDays: brokenStreakDays,
      );
    }
    return (
      streakDays: 0,
      streakFreezes: 0,
      lastStreakBrokenAtIso: now.toIso8601String(),
      brokenStreakDays: streakDays,
    );
  }

  @override
  AppState build() {
    Future.microtask(_hydrate);
    return AppState(
      fieldEstimates: {
        for (final f in CognitiveField.values) f: IrtEstimate.initial,
      },
      fieldElos: {
        for (final f in CognitiveField.values) f: const FieldEloState(),
      },
      fieldTiers: {for (final f in CognitiveField.values) f: 2},
      trendHistory: const [],
    );
  }

  static String _dateStamp(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static String _weekStamp(DateTime dt) {
    final monday = dt.subtract(Duration(days: dt.weekday - 1));
    return _dateStamp(monday);
  }

  Future<void> _hydrate() async {
    final epoch = _dataEpoch;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _mutatedBeforeHydrate || epoch != _dataEpoch) return;
    final raw = prefs.getString(_prefsKey);
    if (raw == null) {
            state = state.copyWith(isHydrated: true);
      return;
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final now = RewardEngine.authoritativeNow(
        deviceNow: DateTime.now(),
        highestSeenIso: map['highestSeenClockIso'] as String?,
      );
      final age = map['userAge'] as int?;
      final band = AgeBand.fromAge(age);
      final isPrem = map['isPremium'] as bool? ?? false;
      final todayStamp = _dateStamp(now);
      final currentWeek = _weekStamp(now);
      final savedDate = map['lastSessionDate'] as String? ?? '';
      final savedSessionsTotal = map['sessionsCompleted'] as int? ?? 0;
      final savedCompletionDate = map['lastCompletionDate'] as String? ??
          (savedSessionsTotal > 0 ? savedDate : '');
      final savedWeek = map['lastWeekStamp'] as String? ?? '';
      final isSameDay = savedDate == todayStamp;
      final dayChanged = savedDate.isNotEmpty && !isSameDay;
      final savedTodayCount =
          isSameDay ? (map['sessionsCompletedToday'] as int? ?? 0) : 0;
      final savedGoal = (map['dailyGoal'] as int? ?? 1).clamp(1, 3);

      final parsedWeek = (savedWeek == currentWeek &&
              map['weekCompletion'] is List &&
              (map['weekCompletion'] as List).length == 7)
          ? (map['weekCompletion'] as List).map((e) => e == true).toList()
          : const [false, false, false, false, false, false, false];

      final savedEstimates = Map<CognitiveField, IrtEstimate>.from(
        state.fieldEstimates,
      );
      if (map['fieldEstimates'] is Map<String, dynamic>) {
        final estMap = map['fieldEstimates'] as Map<String, dynamic>;
        for (final entry in estMap.entries) {
          final id = int.tryParse(entry.key);
          final val = entry.value;
          if (id != null && val is Map<String, dynamic>) {
            final field = CognitiveField.values.where((f) => f.id == id);
            if (field.isNotEmpty) {
              savedEstimates[field.first] = IrtEstimate(
                thetaHat: (val['theta'] as num?)?.toDouble() ?? 0.0,
                standardError: (val['se'] as num?)?.toDouble() ?? 0.85,
                attemptCount: (val['count'] as num?)?.toInt() ?? 0,
              );
            }
          }
        }
      }

      final savedTiers = Map<CognitiveField, int>.from(state.fieldTiers);
      if (map['fieldTiers'] is Map<String, dynamic>) {
        final tierMap = map['fieldTiers'] as Map<String, dynamic>;
        for (final entry in tierMap.entries) {
          final id = int.tryParse(entry.key);
          if (id != null && entry.value is num) {
            final field = CognitiveField.values.where((f) => f.id == id);
            if (field.isNotEmpty) {
              savedTiers[field.first] = (entry.value as num).toInt().clamp(1, 5);
            }
          }
        }
      }

      final savedWindows = <CognitiveField, List<bool>>{};
      if (map['recentWindows'] is Map<String, dynamic>) {
        final winMap = map['recentWindows'] as Map<String, dynamic>;
        for (final entry in winMap.entries) {
          final id = int.tryParse(entry.key);
          if (id != null && entry.value is List) {
            final field = CognitiveField.values.where((f) => f.id == id);
            if (field.isNotEmpty) {
              final list = (entry.value as List).map((e) => e == true).toList();
              savedWindows[field.first] =
                  list.length > 20 ? list.sublist(list.length - 20) : list;
            }
          }
        }
      }

      PausedWorkoutSnapshot? savedPausedWorkout;
      if (map['pausedWorkout'] is Map<String, dynamic>) {
        try {
          final parsed = PausedWorkoutSnapshot.fromJson(
            map['pausedWorkout'] as Map<String, dynamic>,
          );
          if (parsed.items.isNotEmpty) {
            savedPausedWorkout = parsed;
          }
        } catch (_) {}
      }

      final savedExposures = <String, DateTime>{};
      if (map['exposureHistory'] is Map<String, dynamic>) {
        for (final e in (map['exposureHistory'] as Map<String, dynamic>).entries) {
          final dt = DateTime.tryParse(e.value.toString());
          if (dt != null) savedExposures[e.key] = dt;
        }
      }

      final savedMistakes = <MistakeRecord>[];
      if (map['mistakesQueue'] is List) {
        for (final item in (map['mistakesQueue'] as List)) {
          if (item is Map<String, dynamic>) {
            try {
              savedMistakes.add(MistakeRecord.fromJson(item));
            } catch (_) {}
          }
        }
      }

      final rawTs = map['testTimestampsIso'];
      final savedTs = rawTs is List
          ? [for (final s in rawTs) if (s is String) s]
          : <String>[];
      final savedTryEconomy = TryEconomyState(
        freeTriesUsedToday:
            isSameDay ? (map['freeTriesUsedToday'] as int? ?? 0) : 0,
        rewardedTriesGrantedToday:
            isSameDay ? (map['rewardedTriesGrantedToday'] as int? ?? 0) : 0,
        rewardedTriesUsedToday:
            isSameDay ? (map['rewardedTriesUsedToday'] as int? ?? 0) : 0,
        heartsUsedToday:
            isSameDay ? (map['heartsUsedToday'] as int? ?? 0) : 0,
        sessionsToday: isSameDay ? (map['sessionsToday'] as int? ?? 0) : 0,
        adBreaksShownToday:
            isSameDay ? (map['adBreaksShownToday'] as int? ?? 0) : 0,
        isPremium: isPrem,
        heartsRemaining: map['heartsRemaining'] as int? ?? TryEconomyState.maxHearts,
        lastHeartRegenAtIso: map['lastHeartRegenAtIso'] as String?,
        testTimestampsIso: savedTs,
      ).withRegeneratedHearts(now);

      final savedElos = Map<CognitiveField, FieldEloState>.from(state.fieldElos);
      if (map['fieldElos'] is Map<String, dynamic>) {
        for (final entry in (map['fieldElos'] as Map<String, dynamic>).entries) {
          final id = int.tryParse(entry.key);
          if (id != null && entry.value is Map<String, dynamic>) {
            final field = CognitiveField.values.where((f) => f.id == id);
            if (field.isNotEmpty) {
              savedElos[field.first] = FieldEloState.fromJson(
                entry.value as Map<String, dynamic>,
              );
            }
          }
        }
      }

      final savedHealth = <String, ItemHealthStats>{};
      if (map['itemHealthMap'] is Map<String, dynamic>) {
        for (final e in (map['itemHealthMap'] as Map<String, dynamic>).entries) {
          if (e.value is Map<String, dynamic>) {
            savedHealth[e.key] =
                ItemHealthStats.fromJson(e.value as Map<String, dynamic>);
          }
        }
      }

      final savedFriends = <FriendConnection>[];
      if (map['friendsList'] is List) {
        for (final item in (map['friendsList'] as List)) {
          if (item is Map<String, dynamic>) {
            savedFriends.add(FriendConnection.fromJson(item));
          }
        }
      }

      final savedNotifPrefs = map['notificationPrefs'] is Map<String, dynamic>
          ? NotificationPrefs.fromJson(
              map['notificationPrefs'] as Map<String, dynamic>,
            )
          : const NotificationPrefs();

      final savedMysteryOutcomes = isSameDay && map['mysteryOutcomes'] is List
          ? (map['mysteryOutcomes'] as List).map((e) => e == true).toList()
          : const <bool>[];

      final savedTrends = <WeeklyPoint>[];
      if (map['trendHistory'] is List) {
        for (final pt in (map['trendHistory'] as List)) {
          if (pt is Map<String, dynamic>) {
            savedTrends.add(WeeklyPoint.fromJson(pt));
          }
        }
      }

      final savedAvatar = map['avatarConfig'] is Map<String, dynamic>
          ? KnowAvatarConfig.fromJson(map['avatarConfig'] as Map<String, dynamic>)
          : const KnowAvatarConfig();

      final savedInterests = map['interests'] is List
          ? (map['interests'] as List).map((e) => e.toString()).toList()
          : const ['Logic & Puzzles', 'Pattern Recognition', 'Memory Boost'];

      final readIds = map['readNotificationIds'] is List
          ? (map['readNotificationIds'] as List).map((e) => e.toString()).toSet()
          : const <String>{};

      final restoredNotifications = [
        for (final n in state.notifications)
          readIds.contains(n.id) ? n.copyWith(unread: false) : n,
      ];

      final rawSavedQuests = (map['activeDailyQuests'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(DailyQuestProgress.fromJson)
          .toList();
      final savedPrevQuestIds =
          (map['previousQuestIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList();
      final nextPrevQuestIds = dayChanged && rawSavedQuests.isNotEmpty
          ? rawSavedQuests.map((q) => q.template.id).toList()
          : savedPrevQuestIds;
      final streakRoll = dayChanged
          ? _computeStreakRollover(
              now: now,
              lastCompletionDate: savedCompletionDate,
              streakDays: map['streakDays'] as int? ?? 0,
              streakFreezes: map['streakFreezes'] as int? ?? 1,
              streakPausedUntilIso: map['streakPausedUntilIso'] as String?,
              lastStreakBrokenAtIso: map['lastStreakBrokenAtIso'] as String?,
              brokenStreakDays: (map['brokenStreakDays'] as num?)?.toInt() ?? 0,
            )
          : (
              streakDays: map['streakDays'] as int? ?? 0,
              streakFreezes: map['streakFreezes'] as int? ?? 1,
              lastStreakBrokenAtIso: map['lastStreakBrokenAtIso'] as String?,
              brokenStreakDays: (map['brokenStreakDays'] as num?)?.toInt() ?? 0,
            );

      state = state.copyWith(
        isHydrated: true,
        userName: map['userName'] as String?,
        userGender: map['userGender'] as String?,
        userDob: map['userDob'] as String?,
        userCountry: map['userCountry'] as String? ?? 'United States',
        userLanguage: map['userLanguage'] as String? ?? 'English',
        isGoogleAuth: map['isGoogleAuth'] as bool? ?? false,
        userEmail: map['userEmail'] as String?,
        userAge: age,
        ageBand: band,
        hasCompletedBaseline: map['hasCompletedBaseline'] as bool? ?? false,
        hasDismissedFirstTimeGuide:
            map['hasDismissedFirstTimeGuide'] as bool? ?? false,
        comfortMode: map['comfortMode'] as bool? ?? (age != null && age >= 50),
        highContrast: map['highContrast'] as bool? ?? false,
        reducedMotion: map['reducedMotion'] as bool? ?? false,
        audioGuidance: map['audioGuidance'] as bool? ?? false,
        simplifiedInterface: map['simplifiedInterface'] as bool? ?? false,
        darkMode: map['darkMode'] as bool? ?? false,
        soundEnabled: map['soundEnabled'] as bool? ?? true,
        hapticsEnabled: map['hapticsEnabled'] as bool? ?? true,
        celebrationEffectsEnabled:
            map['celebrationEffectsEnabled'] as bool? ?? true,
        useAlternateIcon: map['useAlternateIcon'] as bool? ?? false,
        avatarConfig: savedAvatar,
        photoBase64: map['photoBase64'] as String? ?? '',
        cartoonPhotoBase64: map['cartoonPhotoBase64'] as String? ?? '',
        preferCartoonPhoto: map['preferCartoonPhoto'] as bool? ?? true,
        streakPausedUntilIso: map['streakPausedUntilIso'] as String?,
        coachQuestionTimestampsIso:
            (map['coachQuestionTimestampsIso'] as List?)
                    ?.map((e) => e.toString())
                    .toList() ??
                const [],
        interfaceLang: map['interfaceLang'] as String? ?? 'en',
        questionLang: map['questionLang'] as String? ?? 'en',
        motivation: map['motivation'] as String? ?? 'focus',
        dailyMinutes: (map['dailyMinutes'] as int? ?? 2).clamp(1, 3),
        fieldElos: savedElos,
        itemHealthMap: savedHealth,
        reportedItemIds: (map['reportedItemIds'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        notificationPrefs: savedNotifPrefs,
        friendsList: () {
          final base =
              savedFriends.isNotEmpty ? savedFriends : state.friendsList;
          return isSameDay
              ? base
              : [for (final f in base) f.copyWith(nudgedToday: false)];
        }(),
        friendDuels: (map['friendDuels'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(FriendDuelRecord.fromJson)
            .toList(),
        inviteCode: map['inviteCode'] as String? ?? state.inviteCode,
        dailyHighAccSessions: isSameDay
            ? ((map['dailyHighAccSessions'] as num?)?.toInt() ?? 0)
            : 0,
        dailySoundSessions: isSameDay
            ? ((map['dailySoundSessions'] as num?)?.toInt() ?? 0)
            : 0,
        dailyChestClaimed:
            isSameDay ? (map['dailyChestClaimed'] as bool? ?? false) : false,
        activeDailyQuests: isSameDay ? rawSavedQuests : const [],
        previousQuestIds: nextPrevQuestIds,
        highestSeenClockIso: map['highestSeenClockIso'] as String? ?? '',
        processedEventIds: (map['processedEventIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        rewardLedger: (map['rewardLedger'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(RewardTransaction.fromJson)
            .toList(),
        hintTokens: ((map['hintTokens'] as num?)?.toInt() ?? 2)
            .clamp(0, RewardConfig.maxHintTokens),
        equippedThemeId: map['equippedThemeId'] as String? ?? '',
        blockedFriendIds: (map['blockedFriendIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        leaguesEnabled: map['leaguesEnabled'] as bool? ?? true,
        lowPressureMode: map['lowPressureMode'] as bool? ?? false,
        isGuest: map['isGuest'] as bool? ?? true,
        widgetPromptShown: map['widgetPromptShown'] as bool? ?? false,
        seenMechanicTips: (map['seenMechanicTips'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        lastStreakBrokenAtIso: streakRoll.lastStreakBrokenAtIso,
        brokenStreakDays: streakRoll.brokenStreakDays,
        dailyPlaySecondsUsed: isSameDay
            ? ((map['dailyPlaySecondsUsed'] as num?)?.toInt() ?? 0)
            : 0,
        joinDateIso: map['joinDateIso'] as String? ?? state.joinDateIso,
        interests: savedInterests,
        learningPreference:
            map['learningPreference'] as String? ?? 'Mixed Challenges',
        remindersEnabled: map['remindersEnabled'] as bool? ?? true,
        reminderHour: map['reminderHour'] as int? ?? 20,
        quietHoursEnabled: map['quietHoursEnabled'] as bool? ?? true,
        parentConsentGranted: map['parentConsentGranted'] as bool? ?? false,
        childName: map['childName'] as String? ?? 'Leo',
        childAge: map['childAge'] as int? ?? 9,
        childDailyCapMinutes: map['childDailyCapMinutes'] as int? ?? 15,
        streakDays: streakRoll.streakDays,
        streakFreezes: streakRoll.streakFreezes,
        weekCompletion: parsedWeek,
        totalXp: map['totalXp'] as int? ?? 0,
        sessionsCompleted: savedSessionsTotal,
        dailyGoal: savedGoal,
        sessionsCompletedToday: savedTodayCount,
        lastSessionDate: todayStamp,
        lastCompletionDate: savedCompletionDate,
        lastWeekStamp: currentWeek,
        timedChallengeEnabled: map['timedChallengeEnabled'] as bool? ?? false,
        pausedQuestionIndex: (map['pausedQuestionIndex'] as num?)?.toInt(),
        pausedSessionTitle: map['pausedSessionTitle'] as String?,
        pausedWorkout: savedPausedWorkout,
        notifications: restoredNotifications,
        dailyMysteryCompleted:
            isSameDay ? (map['dailyMysteryCompleted'] as bool? ?? false) : false,
        mysteryOutcomes: savedMysteryOutcomes,
        tryEconomy: savedTryEconomy,
        fieldEstimates: savedEstimates,
        fieldTiers: savedTiers,
        recentWindows: savedWindows,
        exposureHistory: savedExposures,
        mistakesQueue: savedMistakes,
        trendHistory: savedTrends,
      );
      unawaited(_syncDailyReminderPlatform(state));
      await ref
          .read(adGatewayProvider)
          .configureForAgeBand(band, isPremium: isPrem);
    } catch (_) {
      if (ref.mounted) {
              state = state.copyWith(isHydrated: true);
      }
    }
  }

  String _encodePayload(AppState s, DateTime now) {
    return jsonEncode({
      'userName': s.userName,
      'userGender': s.userGender,
      'userDob': s.userDob,
      'userCountry': s.userCountry,
      'userLanguage': s.userLanguage,
      'isGoogleAuth': s.isGoogleAuth,
      'userEmail': s.userEmail,
      'userAge': s.userAge,
      'hasCompletedBaseline': s.hasCompletedBaseline,
      'hasDismissedFirstTimeGuide': s.hasDismissedFirstTimeGuide,
      'comfortMode': s.comfortMode,
      'highContrast': s.highContrast,
      'reducedMotion': s.reducedMotion,
      'audioGuidance': s.audioGuidance,
      'simplifiedInterface': s.simplifiedInterface,
      'darkMode': s.darkMode,
      'soundEnabled': s.soundEnabled,
      'hapticsEnabled': s.hapticsEnabled,
      'celebrationEffectsEnabled': s.celebrationEffectsEnabled,
      'useAlternateIcon': s.useAlternateIcon,
      'avatarConfig': s.avatarConfig.toJson(),
      'photoBase64': s.photoBase64,
      'cartoonPhotoBase64': s.cartoonPhotoBase64,
      'preferCartoonPhoto': s.preferCartoonPhoto,
      'coachQuestionTimestampsIso': s.coachQuestionTimestampsIso,
      if (s.streakPausedUntilIso != null)
        'streakPausedUntilIso': s.streakPausedUntilIso,
      'interfaceLang': s.interfaceLang,
      'questionLang': s.questionLang,
      'motivation': s.motivation,
      'dailyMinutes': s.dailyMinutes,
      'fieldElos': {
        for (final e in s.fieldElos.entries) '${e.key.id}': e.value.toJson(),
      },
      'itemHealthMap': {
        for (final e in s.itemHealthMap.entries) e.key: e.value.toJson(),
      },
      'reportedItemIds': s.reportedItemIds,
      'notificationPrefs': s.notificationPrefs.toJson(),
      'friendsList': s.friendsList.map((f) => f.toJson()).toList(),
      'friendDuels': s.friendDuels.map((d) => d.toJson()).toList(),
      'inviteCode': s.inviteCode,
      'dailyHighAccSessions': s.dailyHighAccSessions,
      'dailySoundSessions': s.dailySoundSessions,
      'dailyChestClaimed': s.dailyChestClaimed,
      'activeDailyQuests': s.activeDailyQuests.map((q) => q.toJson()).toList(),
      'previousQuestIds': s.previousQuestIds,
      'highestSeenClockIso': s.highestSeenClockIso,
      'processedEventIds': s.processedEventIds,
      'rewardLedger': s.rewardLedger.map((t) => t.toJson()).toList(),
      'hintTokens': s.hintTokens,
      'equippedThemeId': s.equippedThemeId,
      'blockedFriendIds': s.blockedFriendIds,
      'leaguesEnabled': s.leaguesEnabled,
      'lowPressureMode': s.lowPressureMode,
      'isGuest': s.isGuest,
      'widgetPromptShown': s.widgetPromptShown,
      'seenMechanicTips': s.seenMechanicTips,
      if (s.lastStreakBrokenAtIso != null)
        'lastStreakBrokenAtIso': s.lastStreakBrokenAtIso,
      'brokenStreakDays': s.brokenStreakDays,
      'dailyPlaySecondsUsed': s.dailyPlaySecondsUsed,
      'joinDateIso': s.joinDateIso,
      'sessionsToday': s.tryEconomy.sessionsToday,
      'adBreaksShownToday': s.tryEconomy.adBreaksShownToday,
      'pausedQuestionIndex': s.pausedQuestionIndex,
      'pausedSessionTitle': s.pausedSessionTitle,
      if (s.pausedWorkout != null) 'pausedWorkout': s.pausedWorkout!.toJson(),
      'readNotificationIds': [
        for (final n in s.notifications)
          if (!n.unread) n.id,
      ],
      'interests': s.interests,
      'learningPreference': s.learningPreference,
      'remindersEnabled': s.remindersEnabled,
      'reminderHour': s.reminderHour,
      'quietHoursEnabled': s.quietHoursEnabled,
      'parentConsentGranted': s.parentConsentGranted,
      'childName': s.childName,
      'childAge': s.childAge,
      'childDailyCapMinutes': s.childDailyCapMinutes,
      'streakDays': s.streakDays,
      'streakFreezes': s.streakFreezes,
      'weekCompletion': s.weekCompletion,
      'lastWeekStamp': _weekStamp(now),
      'totalXp': s.totalXp,
      'sessionsCompleted': s.sessionsCompleted,
      'dailyGoal': s.dailyGoal,
      'sessionsCompletedToday': s.sessionsCompletedToday,
      'lastSessionDate':
          s.lastSessionDate.isNotEmpty ? s.lastSessionDate : _dateStamp(now),
      'lastCompletionDate': s.lastCompletionDate,
      'timedChallengeEnabled': s.timedChallengeEnabled,
      'dailyMysteryCompleted': s.dailyMysteryCompleted,
      'mysteryOutcomes': s.mysteryOutcomes,
      'freeTriesUsedToday': s.tryEconomy.freeTriesUsedToday,
      'rewardedTriesGrantedToday': s.tryEconomy.rewardedTriesGrantedToday,
      'rewardedTriesUsedToday': s.tryEconomy.rewardedTriesUsedToday,
      'heartsUsedToday': s.tryEconomy.heartsUsedToday,
      'heartsRemaining': s.tryEconomy.heartsRemaining,
      if (s.tryEconomy.lastHeartRegenAtIso != null)
        'lastHeartRegenAtIso': s.tryEconomy.lastHeartRegenAtIso,
      'testTimestampsIso': s.tryEconomy.testTimestampsIso,
      'isPremium': s.tryEconomy.isPremium,
      'fieldEstimates': {
        for (final entry in s.fieldEstimates.entries)
          '${entry.key.id}': {
            'theta': entry.value.thetaHat,
            'se': entry.value.standardError,
            'count': entry.value.attemptCount,
          },
      },
      'fieldTiers': {
        for (final entry in s.fieldTiers.entries) '${entry.key.id}': entry.value,
      },
      'recentWindows': {
        for (final entry in s.recentWindows.entries)
          '${entry.key.id}': entry.value,
      },
      'exposureHistory': {
        for (final entry in s.exposureHistory.entries)
          entry.key: entry.value.toIso8601String(),
      },
      'mistakesQueue': s.mistakesQueue.map((m) => m.toJson()).toList(),
      'trendHistory': s.trendHistory.map((p) => p.toJson()).toList(),
    });
  }

  Future<void> _persist() {
    final s = state;
    final epoch = _dataEpoch;
    final now = RewardEngine.authoritativeNow(
      deviceNow: DateTime.now(),
      highestSeenIso: s.highestSeenClockIso,
    );
    final weekdayIdx = (now.weekday - 1).clamp(0, 6);
    final payload = _encodePayload(s, now);
    _persistChain = _persistChain.then((_) async {
      if (epoch != _dataEpoch) return;
      final prefs = await SharedPreferences.getInstance();
      if (epoch != _dataEpoch) return;
      await prefs.setInt('streak_days', s.streakDays);
      await prefs.setBool('done_today', s.weekCompletion[weekdayIdx]);
      await prefs.setString(_prefsKey, payload);
      await _notifyHomeWidgetPlatform();
    });
    return _persistChain;
  }

  /// Exports all local progress, streaks, estimates, and settings as JSON.
  String exportProfileBackupJson() {
    final now = RewardEngine.authoritativeNow(
      deviceNow: DateTime.now(),
      highestSeenIso: state.highestSeenClockIso,
    );
    final profileMap = jsonDecode(_encodePayload(state, now)) as Map<String, dynamic>;
    return jsonEncode({
      'knowiqBackupVersion': 1,
      'exportedAtIso': DateTime.now().toIso8601String(),
      'profile': profileMap,
    });
  }

  /// Restores local progress from an exported KnowIQ? backup JSON payload.
  Future<bool> importProfileBackupJson(String rawJson) async {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return false;
      final profileMap = decoded['profile'] is Map<String, dynamic>
          ? decoded['profile'] as Map<String, dynamic>
          : decoded;
      final hasKnownKeys = profileMap.containsKey('totalXp') ||
          profileMap.containsKey('sessionsCompleted') ||
          profileMap.containsKey('userAge');
      if (!hasKnownKeys) return false;

      _dataEpoch++;
      await _persistChain;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(profileMap));
      _mutatedBeforeHydrate = false;
      await _hydrate();
      await _notifyHomeWidgetPlatform();
      return ref.mounted;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveUserProfile({
    required String name,
    required String gender,
    required DateTime dob,
    required String country,
    required String language,
    bool isGoogleAuth = false,
    String? email,
  }) async {
    final now = DateTime.now();
    var calculatedAge = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      calculatedAge--;
    }
    calculatedAge = calculatedAge.clamp(3, 105);
    final band = AgeBand.fromAge(calculatedAge);
    final dobStr = _dateStamp(dob);

    _mutatedBeforeHydrate = true;
    state = state.copyWith(
      userName: name.trim(),
      userGender: gender,
      userDob: dobStr,
      userCountry: country,
      userLanguage: language,
      isGoogleAuth: isGoogleAuth,
      userEmail: email,
      userAge: calculatedAge,
      ageBand: band,
      childName: band.isMinor && name.trim().isNotEmpty
          ? name.trim()
          : state.childName,
      childAge: band.isMinor ? calculatedAge : state.childAge,
      comfortMode: calculatedAge >= 50 || calculatedAge <= 5
          ? true
          : state.comfortMode,
      audioGuidance: calculatedAge <= 7 || calculatedAge >= 60
          ? true
          : state.audioGuidance,
      timedChallengeEnabled:
          (calculatedAge >= 50 || band.isChildOrUnknown)
              ? false
              : state.timedChallengeEnabled,
    );
    await _persist();
    if (!ref.mounted) return;
    unawaited(_syncDailyReminderPlatform(state));
    await ref
        .read(adGatewayProvider)
        .configureForAgeBand(band, isPremium: state.tryEconomy.isPremium);
  }

  Future<void> setAge(int age) async {
    _mutatedBeforeHydrate = true;
    final band = AgeBand.fromAge(age);
    state = state.copyWith(
      userAge: age,
      ageBand: band,
      childAge: band.isMinor ? age : state.childAge,
      childName: band.isMinor && (state.userName?.trim().isNotEmpty ?? false)
          ? state.userName!.trim()
          : state.childName,
      comfortMode: age >= 50 ? true : state.comfortMode,
      audioGuidance: (age <= 7 || age >= 60) ? true : state.audioGuidance,
      timedChallengeEnabled:
          (age >= 50 || band.isChildOrUnknown) ? false : state.timedChallengeEnabled,
    );
    await _persist();
    if (!ref.mounted) return;
    unawaited(_syncDailyReminderPlatform(state));
    await ref
        .read(adGatewayProvider)
        .configureForAgeBand(band, isPremium: state.tryEconomy.isPremium);
  }

  void updateBasicProfile({
    String? name,
    String? gender,
    String? country,
    String? language,
    String? email,
  }) {
    final normalizedGender = gender?.toLowerCase();
    final updatedAvatar = (normalizedGender == 'male' || normalizedGender == 'female')
        ? state.avatarConfig.copyWith(genderStyle: normalizedGender)
        : state.avatarConfig;
    state = state.copyWith(
      userName: name?.trim().isNotEmpty == true ? name!.trim() : state.userName,
      userGender: gender ?? state.userGender,
      userCountry: country ?? state.userCountry,
      userLanguage: language ?? state.userLanguage,
      userEmail: email ?? state.userEmail,
      childName: state.ageBand.isMinor && name?.trim().isNotEmpty == true
          ? name!.trim()
          : state.childName,
      avatarConfig: updatedAvatar,
    );
    _persist();
  }

  void updateAvatarConfig(KnowAvatarConfig config) {
    state = state.copyWith(avatarConfig: config);
    _persist();
  }

  void toggleStreakPause() {
    if (state.isStreakPaused) {
            state = state.copyWith(clearStreakPause: true);
    } else {
      final until = DateTime.now().add(const Duration(days: 14));
            state = state.copyWith(streakPausedUntilIso: until.toIso8601String());
    }
    _persist();
  }

  Future<void> updateIdentityPhoto({
    String? photoBase64,
    String? cartoonPhotoBase64,
    bool? preferCartoonPhoto,
    bool? usePhoto,
  }) async {
    state = state.copyWith(
      photoBase64: photoBase64,
      cartoonPhotoBase64: cartoonPhotoBase64,
      preferCartoonPhoto: preferCartoonPhoto,
      avatarConfig: usePhoto != null
          ? state.avatarConfig.copyWith(usePhoto: usePhoto)
          : null,
    );
    await _persist();
  }

  void updateOnboardingPreferences({
    List<String>? interests,
    String? learningPreference,
    int? dailyGoal,
  }) {
    state = state.copyWith(
      interests: interests ?? state.interests,
      learningPreference: learningPreference ?? state.learningPreference,
      dailyGoal: dailyGoal?.clamp(1, 3) ?? state.dailyGoal,
    );
    _persist();
  }

  void markBaselineSkipped() {
    state = state.copyWith(hasCompletedBaseline: true);
    _persist();
  }

  void dismissFirstTimeGuide() {
    state = state.copyWith(hasDismissedFirstTimeGuide: true);
    _persist();
  }

  void toggleComfortMode(bool value) {
    state = state.copyWith(
      comfortMode: value,
      timedChallengeEnabled: value ? false : state.timedChallengeEnabled,
    );
    _persist();
  }

  void updateAccessibility({
    bool? highContrast,
    bool? reducedMotion,
    bool? audioGuidance,
    bool? simplifiedInterface,
    bool? hapticsEnabled,
    bool? celebrationEffectsEnabled,
  }) {
    final nextHaptics = hapticsEnabled ?? state.hapticsEnabled;
    SoundFxService.hapticsEnabled = nextHaptics;
    state = state.copyWith(
      highContrast: highContrast ?? state.highContrast,
      reducedMotion: reducedMotion ?? state.reducedMotion,
      audioGuidance: audioGuidance ?? state.audioGuidance,
      simplifiedInterface: simplifiedInterface ?? state.simplifiedInterface,
      hapticsEnabled: nextHaptics,
      celebrationEffectsEnabled:
          celebrationEffectsEnabled ?? state.celebrationEffectsEnabled,
    );
    _persist();
  }

  void updateReminderSettings({
    bool? enabled,
    int? hour,
    bool? quietHours,
  }) {
    state = state.copyWith(
      remindersEnabled: enabled ?? state.remindersEnabled,
      reminderHour: hour ?? state.reminderHour,
      quietHoursEnabled: quietHours ?? state.quietHoursEnabled,
    );
    _persist();
    unawaited(_syncDailyReminderPlatform(state));
  }

  void updateFamilySettings({
    bool? consentGranted,
    String? childName,
    int? childAge,
    int? dailyCapMinutes,
  }) {
    state = state.copyWith(
      parentConsentGranted: consentGranted ?? state.parentConsentGranted,
      childName: childName ?? state.childName,
      childAge: childAge ?? state.childAge,
      childDailyCapMinutes: dailyCapMinutes ?? state.childDailyCapMinutes,
    );
    _persist();
  }

  void markNotificationsRead() {
    state = state.copyWith(
      notifications: [
        for (final n in state.notifications) n.copyWith(unread: false),
      ],
    );
    _persist();
  }

  void savePausedWorkout(int questionIndex, String title) {
    state = state.copyWith(
      pausedQuestionIndex: questionIndex,
      pausedSessionTitle: title,
    );
    _persist();
  }

  void savePausedSession(PausedWorkoutSnapshot snapshot) {
    state = state.copyWith(
      pausedQuestionIndex: snapshot.questionIndex,
      pausedSessionTitle: snapshot.title,
      pausedWorkout: snapshot,
    );
    _persist();
  }

  void clearPausedWorkout() {
    state = state.copyWith(clearPausedSession: true);
    _persist();
  }

  AppState _rolledState(DateTime deviceNow) {
    final now = RewardEngine.authoritativeNow(
      deviceNow: deviceNow,
      highestSeenIso: state.highestSeenClockIso,
    );
    final todayStamp = _dateStamp(now);
    final currentWeek = _weekStamp(now);
    final dayChanged =
        state.lastSessionDate.isNotEmpty && state.lastSessionDate != todayStamp;
    final weekChanged =
        state.lastWeekStamp.isNotEmpty && state.lastWeekStamp != currentWeek;
    final refreshedEconomy = state.tryEconomy.withRegeneratedHearts(now);
    final economyChanged = refreshedEconomy.heartsRemaining !=
            state.tryEconomy.heartsRemaining ||
        refreshedEconomy.testTimestampsIso.length !=
            state.tryEconomy.testTimestampsIso.length;
    final needsInitQuests = state.activeDailyQuests.isEmpty;
    if (!dayChanged && !weekChanged && !economyChanged && !needsInitQuests) {
      return state;
    }

    final prevIds = dayChanged
        ? state.effectiveDailyQuests.map((q) => q.template.id).toList()
        : state.previousQuestIds;
    final streakRoll = dayChanged
        ? _computeStreakRollover(
            now: now,
            lastCompletionDate: state.lastCompletionDate,
            streakDays: state.streakDays,
            streakFreezes: state.streakFreezes,
            streakPausedUntilIso: state.streakPausedUntilIso,
            lastStreakBrokenAtIso: state.lastStreakBrokenAtIso,
            brokenStreakDays: state.brokenStreakDays,
          )
        : (
            streakDays: state.streakDays,
            streakFreezes: state.streakFreezes,
            lastStreakBrokenAtIso: state.lastStreakBrokenAtIso,
            brokenStreakDays: state.brokenStreakDays,
          );
    final nextQuests = (dayChanged || needsInitQuests)
        ? DailyQuestCatalog.generateForDay(
            dateStamp: todayStamp,
            currentChapter: state.highestUnlockedChapter,
            sessionsCompleted: state.sessionsCompleted,
            hasMistakesQueue: state.mistakesQueue.isNotEmpty,
            previousDayQuestIds: prevIds,
          )
        : state.activeDailyQuests;

    return state.copyWith(
      streakDays: streakRoll.streakDays,
      streakFreezes: streakRoll.streakFreezes,
      lastStreakBrokenAtIso: streakRoll.lastStreakBrokenAtIso,
      brokenStreakDays: streakRoll.brokenStreakDays,
      dailyPlaySecondsUsed: dayChanged ? 0 : state.dailyPlaySecondsUsed,
      weekCompletion: weekChanged
          ? const [false, false, false, false, false, false, false]
          : state.weekCompletion,
      lastWeekStamp: currentWeek,
      sessionsCompletedToday: dayChanged ? 0 : state.sessionsCompletedToday,
      dailyHighAccSessions: dayChanged ? 0 : state.dailyHighAccSessions,
      dailySoundSessions: dayChanged ? 0 : state.dailySoundSessions,
      dailyChestClaimed: dayChanged ? false : state.dailyChestClaimed,
      activeDailyQuests: nextQuests,
      previousQuestIds: prevIds,
      highestSeenClockIso: now.toIso8601String(),
      dailyMysteryCompleted: dayChanged ? false : state.dailyMysteryCompleted,
      friendsList: dayChanged
          ? [for (final f in state.friendsList) f.copyWith(nudgedToday: false)]
          : state.friendsList,
      mysteryOutcomes: dayChanged ? const [] : state.mysteryOutcomes,
      tryEconomy: dayChanged
          ? refreshedEconomy.copyWith(
              adBreaksShownToday: 0,
              rewardedTriesGrantedToday: 0,
              rewardedTriesUsedToday: 0,
              sessionsToday: 0,
            )
          : refreshedEconomy,
      lastSessionDate: todayStamp,
    );
  }

  /// Ensures midnight / new-week rollovers apply even if the app stayed open.
  void refreshCalendarState([DateTime? nowOverride]) {
    final now = nowOverride ?? DateTime.now();
    final rolled = _rolledState(now);
    if (!identical(rolled, state)) {
      state = rolled;
      _persist();
    }
  }

  void setDailyGoal(int goal) {
    state = state.copyWith(dailyGoal: goal.clamp(1, 3));
    _persist();
  }

  void toggleTimedChallenge(bool value) {
    if (state.comfortMode ||
        state.ageTier.untimedDefault ||
        state.ageBand.isChildOrUnknown) {
            state = state.copyWith(timedChallengeEnabled: false);
    } else {
            state = state.copyWith(timedChallengeEnabled: value);
    }
    _persist();
  }

  void toggleDarkMode(bool value) {
    state = state.copyWith(darkMode: value);
    _persist();
  }

  void toggleSound(bool value) {
    state = state.copyWith(soundEnabled: value);
    _persist();
  }

  void toggleAlternateIcon(bool value) {
    state = state.copyWith(useAlternateIcon: value);
    _persist();
  }

  void setLanguages({String? interfaceLang, String? questionLang}) {
    final nextUi = interfaceLang ?? state.interfaceLang;
    state = state.copyWith(
      interfaceLang: nextUi,
      questionLang: questionLang ?? state.questionLang,
      userLanguage: AppStrings.findLanguage(nextUi).native,
    );
    _persist();
  }

  void setPendingPlacementQuiz(bool pending) {
    state = state.copyWith(pendingPlacementQuiz: pending);
  }

  void setMotivation(String motivation) {
    final mappedInterests = switch (motivation) {
      'focus' => const ['Working & Short-Term Memory', 'Processing Speed'],
      'school' => const ['Logical & Abstract', 'Quantitative Reasoning', 'Verbal Comprehension'],
      'career' => const ['Logical & Abstract', 'Quantitative Reasoning', 'Processing Speed'],
      'puzzles' => const ['Fluid Reasoning', 'Visual-Spatial'],
      _ => const ['Fluid Reasoning', 'Crystallized Knowledge'],
    };
    state = state.copyWith(
      motivation: motivation,
      interests: mappedInterests,
    );
    _persist();
  }

  void setDailyMinutes(int minutes) {
    final m = minutes.clamp(1, 3);
    state = state.copyWith(dailyMinutes: m, dailyGoal: m == 3 ? 2 : 1);
    _persist();
  }

  /// Records a question sent to AI Brain Coach within the 24h rolling window (3/day max).
  void recordCoachQuestion() {
    final now = DateTime.now();
    final recent = [
      for (final d in state.recentCoachQuestions(now)) d.toIso8601String(),
      now.toIso8601String(),
    ];
    state = state.copyWith(coachQuestionTimestampsIso: recent);
    _persist();
  }

  void setAccountMode({required bool isGuest, String? email, String? nickname}) {
    state = state.copyWith(
      isGuest: isGuest,
      userEmail: email ?? state.userEmail,
      userName: nickname?.trim().isNotEmpty == true ? nickname!.trim() : state.userName,
    );
    _persist();
  }

  void markWidgetPromptShown() {
    state = state.copyWith(widgetPromptShown: true);
    _persist();
  }

  void updateNotificationPrefs(NotificationPrefs prefs) {
    state = state.copyWith(
      notificationPrefs: prefs,
      remindersEnabled: prefs.masterEnabled && prefs.dailyReminder,
    );
    _persist();
    unawaited(_syncDailyReminderPlatform(state));
  }

  void toggleLeagues(bool enabled) {
    state = state.copyWith(leaguesEnabled: enabled);
    _persist();
  }

  void toggleLowPressure(bool enabled) {
    state = state.copyWith(
      lowPressureMode: enabled,
      leaguesEnabled: enabled ? false : state.leaguesEnabled,
    );
    _persist();
  }

  bool nudgeFriend(String friendId, {String message = 'Keep learning!'}) {
    if (state.blockedFriendIds.contains(friendId)) return false;
    final match = state.friendsList.where((f) => f.id == friendId);
    if (match.isEmpty || match.first.nudgedToday) return false;
    state = state.copyWith(
      friendsList: [
        for (final f in state.friendsList)
          f.id == friendId ? f.copyWith(nudgedToday: true) : f,
      ],
    );
    _persist();
    return true;
  }

  void addFriendByCode(String codeOrName) {
    final clean = codeOrName.trim();
    if (clean.isEmpty) return;
    final id = 'fr_${DateTime.now().millisecondsSinceEpoch}';
    state = state.copyWith(
      friendsList: [
        ...state.friendsList,
        FriendConnection(id: id, nickname: clean, sharedStreakDays: 1, weeklySessions: 1),
      ],
    );
    _persist();
  }

  void blockOrRemoveFriend(String friendId, {bool block = true}) {
    final nextBlocked = List<String>.from(state.blockedFriendIds);
    if (block && !nextBlocked.contains(friendId)) {
      nextBlocked.add(friendId);
    }
    state = state.copyWith(
      friendsList: state.friendsList.where((f) => f.id != friendId).toList(),
      blockedFriendIds: nextBlocked,
    );
    _persist();
  }

  void unblockFriend(String friendId) {
    state = state.copyWith(
      blockedFriendIds:
          state.blockedFriendIds.where((id) => id != friendId).toList(),
    );
    _persist();
  }

  void reportItem(String itemId, {String reason = 'Confusing or error'}) {
    final health = Map<String, ItemHealthStats>.from(state.itemHealthMap);
    health[itemId] = (health[itemId] ?? const ItemHealthStats()).markReported();
    final reported = List<String>.from(state.reportedItemIds);
    if (!reported.contains(itemId)) reported.add(itemId);
    state = state.copyWith(
      itemHealthMap: health,
      reportedItemIds: reported,
    );
    _persist();
  }

  void repairStreak() {
    if (!state.canRepairStreak) return;
    final restoredDays = state.brokenStreakDays > 0
        ? state.brokenStreakDays
        : state.streakDays + 1;
    state = state.copyWith(
      streakDays: restoredDays,
      lastCompletionDate: _dateStamp(DateTime.now()),
      clearStreakBroken: true,
    );
    _persist();
  }

  void recordPlaySeconds(int seconds) {
    if (seconds <= 0) return;
    final rolled = _rolledState(DateTime.now());
    state = rolled.copyWith(
      dailyPlaySecondsUsed: rolled.dailyPlaySecondsUsed + seconds,
    );
    _persist();
  }

  void recordAdBreakShown() {
    final e = state.tryEconomy;
    state = state.copyWith(
      tryEconomy: e.copyWith(adBreaksShownToday: e.adBreaksShownToday + 1),
    );
    _persist();
  }

  void setPremium(bool isPremium) {
    state = state.copyWith(
      tryEconomy: state.tryEconomy.copyWith(isPremium: isPremium),
    );
    _persist();
    unawaited(
      ref
          .read(adGatewayProvider)
          .configureForAgeBand(state.ageBand, isPremium: isPremium),
    );
  }

  /// Deducts 1 heart on a mistake (starting from 5) and anchors the 5-hour
  /// regeneration timer when dropping below full capacity. Returns remaining hearts.
  int loseHeartOnMistake([DateTime? nowOverride]) {
    final now = nowOverride ?? DateTime.now();
    final rolled = _rolledState(now);
    final refreshed = rolled.tryEconomy.withRegeneratedHearts(now);
    final nextHearts =
        (refreshed.heartsRemaining - 1).clamp(0, TryEconomyState.maxHearts);
    final anchor =
        refreshed.lastHeartRegenAtIso ?? now.toIso8601String();
    state = rolled.copyWith(
      tryEconomy: refreshed.copyWith(
        heartsRemaining: nextHearts,
        lastHeartRegenAtIso: nextHearts < TryEconomyState.maxHearts ? anchor : null,
        clearHeartAnchor: nextHearts >= TryEconomyState.maxHearts,
      ),
    );
    _persist();
    return nextHearts;
  }

  Future<bool> claimRewardedHeartRefill() async {
    if (_claimingRewarded) return false;
    _claimingRewarded = true;
    try {
      refreshCalendarState();
      if (!AdPolicyGuard.canOfferRewardedAd(
        band: state.ageBand,
        economy: state.tryEconomy,
      )) {
        return false;
      }
      final earned = await ref.read(adGatewayProvider).showOptInRewardedAd();
      if (!ref.mounted || !earned) return false;
      final e = state.tryEconomy;
      if (!AdPolicyGuard.canOfferRewardedAd(band: state.ageBand, economy: e)) {
        return false;
      }
      final nextHearts =
          (e.heartsRemaining + 1).clamp(0, TryEconomyState.maxHearts);
            state = state.copyWith(
        tryEconomy: e.copyWith(
          heartsRemaining: nextHearts,
          clearHeartAnchor: nextHearts >= TryEconomyState.maxHearts,
          rewardedTriesGrantedToday: e.rewardedTriesGrantedToday + 1,
        ),
      );
      await _persist();
      return true;
    } finally {
      _claimingRewarded = false;
    }
  }

  Future<bool> claimRewardedExtraTry() => claimRewardedHeartRefill();

  void recordSessionCompletion({
    required bool isBaseline,
    bool countsAsTry = true,
    bool isDailyMystery = false,
    bool isSoundChallenge = false,
    bool advancesPath = true,
    List<bool>? mysteryOutcomes,
    required Map<CognitiveField, List<ObservedResponse>> resultsByField,
    required List<QuestionItem> missedItems,
    List<QuestionItem> completedItems = const [],
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final rolled = _rolledState(now);
    final isMysteryReplay = isDailyMystery && rolled.dailyMysteryCompleted;
    final nextEstimates = Map<CognitiveField, IrtEstimate>.from(
      rolled.fieldEstimates,
    );
    final nextElos = Map<CognitiveField, FieldEloState>.from(rolled.fieldElos);
    final nextHealth = Map<String, ItemHealthStats>.from(rolled.itemHealthMap);
    final nextTiers = Map<CognitiveField, int>.from(rolled.fieldTiers);
    final nextWindows = Map<CognitiveField, List<bool>>.from(
      rolled.recentWindows,
    );
    final nextExposures = Map<String, DateTime>.from(rolled.exposureHistory);

    var correctTotal = 0;
    var itemTotal = 0;
    final tierUps = <String>[];

    for (final entry in resultsByField.entries) {
      final field = entry.key;
      final obs = entry.value;
      if (obs.isEmpty) continue;
      itemTotal += obs.length;
      correctTotal += obs.where((o) => o.isCorrect).length;

      if (isMysteryReplay) continue;

      final prevEst = nextEstimates[field] ?? IrtEstimate.initial;
      final updated = IrtEngine.estimateEap(obs);
      final weight = prevEst.attemptCount == 0 ? 1.0 : 0.45;
      final blendedTheta =
          (1.0 - weight) * prevEst.thetaHat + weight * updated.thetaHat;
      final newCount = prevEst.attemptCount + obs.length;
      final newSe = (prevEst.standardError * 0.85).clamp(0.20, 0.90);

      nextEstimates[field] = IrtEstimate(
        thetaHat: blendedTheta,
        standardError: newSe,
        attemptCount: newCount,
      );

      // Update hidden Elo rating (Section 6.4)
      var eloState = nextElos[field] ?? const FieldEloState();
      for (final r in obs) {
        final approxItemElo = 1150.0 + r.irtB * 180.0;
        eloState = EloEngine.updateAfterAnswer(
          current: eloState,
          itemRating: approxItemElo,
          isCorrect: r.isCorrect,
          isSpeedField: field == CognitiveField.processingSpeed,
        );
      }
      nextElos[field] = eloState;

      final window = <bool>[
        ...(nextWindows[field] ?? const <bool>[]),
        ...obs.map((o) => o.isCorrect),
      ];
      final trimmed =
          window.length > 20 ? window.sublist(window.length - 20) : window;
      nextWindows[field] = trimmed;

      if (!isBaseline) {
        var consWrong = 0;
        for (final r in obs.reversed) {
          if (!r.isCorrect) {
            consWrong++;
          } else {
            break;
          }
        }
        final prevTier = nextTiers[field] ?? 2;
        final updatedTier = IrtEngine.nextAdaptiveTier(
          currentTier: prevTier,
          recentWindow: trimmed,
          consecutiveWrong: consWrong,
        );
        nextTiers[field] = updatedTier;
        if (updatedTier > prevTier) {
          tierUps.add('${field.shortName} Tier $updatedTier');
        }
      }
    }

    final missedIds = {for (final m in missedItems) m.itemId};
    for (final item in completedItems) {
      nextExposures[item.parentBaseId] = now;
      final ok = !missedIds.contains(item.itemId);
      final userElo = nextElos[item.field]?.rating ?? 1150.0;
      final expP = EloEngine.expectedSuccess(
        userRating: userElo,
        itemRating: item.eloRating,
        isFourOption: !item.isOpenAnswer,
      );
      nextHealth[item.itemId] =
          (nextHealth[item.itemId] ?? const ItemHealthStats())
              .record(isCorrect: ok, expectedP: expP);
    }

    final updatedMistakes = List<MistakeRecord>.from(rolled.mistakesQueue);
    for (final m in missedItems) {
      nextExposures[m.parentBaseId] = now;
      final exists =
          updatedMistakes.any((r) => r.item.parentBaseId == m.parentBaseId);
      if (!exists) {
        updatedMistakes.add(MistakeRecord(
          item: m,
          nextDue: now.add(const Duration(days: 1)),
          stage: 1,
        ));
      }
    }

    var economy = rolled.tryEconomy.withRegeneratedHearts(now);
    final nextSessionsToday =
        (!isBaseline && !isMysteryReplay && itemTotal > 0)
            ? economy.sessionsToday + 1
            : economy.sessionsToday;
    final earnedPractice = itemTotal > 0 && !isMysteryReplay;
    final shouldAdvancePath = earnedPractice && !isBaseline && advancesPath;
    final nextTotalCompleted =
        shouldAdvancePath ? rolled.sessionsCompleted + 1 : rolled.sessionsCompleted;

    // Grant +1 bonus heart on every 5th completed task (capped at 5).
    var nextHearts = economy.heartsRemaining;
    if (earnedPractice &&
        nextTotalCompleted > 0 &&
        nextTotalCompleted % TryEconomyState.completionsPerBonusHeart == 0 &&
        nextHearts < TryEconomyState.maxHearts) {
      nextHearts = (nextHearts + 1).clamp(0, TryEconomyState.maxHearts);
    }

    // Track rolling 24h test timestamps for the strict 3-test / 24h cycle limit.
    var nextTs = <String>[];
    for (final raw in economy.testTimestampsIso) {
      final dt = DateTime.tryParse(raw);
      if (dt != null && now.difference(dt).inSeconds < 24 * 3600) {
        nextTs.add(raw);
      }
    }
    if (!isBaseline && countsAsTry && !isMysteryReplay && itemTotal > 0) {
      nextTs.add(now.toIso8601String());
    }
    economy = economy.copyWith(
      freeTriesUsedToday:
          nextTs.length.clamp(0, TryEconomyState.maxTestsPer24Hours),
      sessionsToday: nextSessionsToday,
      heartsRemaining: nextHearts,
      clearHeartAnchor: nextHearts >= TryEconomyState.maxHearts,
      testTimestampsIso: nextTs,
    );

    final weekdayIdx = (now.weekday - 1).clamp(0, 6);
    final nextWeek = List<bool>.from(rolled.weekCompletion);
    final earnedToday = earnedPractice && !nextWeek[weekdayIdx];
    if (earnedPractice) {
      nextWeek[weekdayIdx] = true;
    }

    final newStreak = earnedToday ? rolled.streakDays + 1 : rolled.streakDays;
    // Section 12.2: Earn 1 freeze per 7 completed days; hold up to 2.
    final earnedFreeze = earnedToday &&
        newStreak > 0 &&
        newStreak % 7 == 0 &&
        rolled.streakFreezes < 2;

    final earnedXp = earnedPractice ? (25 + correctTotal * 5 + 10) : 0;
    final todayStamp = _dateStamp(now);
    final currentWeek = _weekStamp(now);
    final prevTodayCount =
        rolled.lastSessionDate == todayStamp ? rolled.sessionsCompletedToday : 0;
    final didCountToday = !isBaseline && itemTotal > 0 && !isMysteryReplay;
    final nextTodayCount = didCountToday ? prevTodayCount + 1 : prevTodayCount;

    final nextTrends = List<WeeklyPoint>.from(rolled.trendHistory);
    if (earnedPractice && nextEstimates.isNotEmpty) {
      final avgTheta = nextEstimates.values
              .map((e) => e.thetaHat)
              .reduce((a, b) => a + b) /
          nextEstimates.length;
      final avgSe = nextEstimates.values
              .map((e) => e.standardError)
              .reduce((a, b) => a + b) /
          nextEstimates.length;
      final nextEst = IrtEstimate(
        thetaHat: avgTheta,
        standardError: avgSe,
        attemptCount: itemTotal,
      );
      nextTrends.add(
        WeeklyPoint(
          shouldAdvancePath
              ? 'S$nextTotalCompleted'
              : 'P${nextTrends.length + 1}',
          nextEst.practiceIndex,
          nextEst.margin95,
          now,
        ),
      );
      if (nextTrends.length > 40) {
        nextTrends.removeAt(0);
      }
    }

    final highAccuracy =
        itemTotal > 0 && (correctTotal / itemTotal) >= 0.80 && !isMysteryReplay;

    var rolledState = rolled;
    var quests = List<DailyQuestProgress>.from(rolledState.effectiveDailyQuests);
    var processed = List<String>.from(rolledState.processedEventIds);
    var questXp = 0;
    var ledger = List<RewardTransaction>.from(rolledState.rewardLedger);

    void applyEv(EngagementEvent ev) {
      if (!RewardEngine.isNewEvent(ev.eventId, processed)) return;
      processed = RewardEngine.recordEventId(ev.eventId, processed);
      final updatedQuests = DailyQuestCatalog.applyEvent(quests, ev);
      for (var i = 0; i < updatedQuests.length; i++) {
        if (updatedQuests[i].done && !updatedQuests[i].rewarded) {
          final bonus = updatedQuests[i].template.bonusXp;
          questXp += bonus;
          ledger = RewardEngine.appendLedger(
            RewardTransaction(
              txId: 'quest_${updatedQuests[i].template.id}_$todayStamp',
              source: 'daily_quest',
              xp: bonus,
              timestamp: now,
            ),
            ledger,
          );
          updatedQuests[i] = updatedQuests[i].copyWith(rewarded: true);
        }
      }
      quests = updatedQuests;
    }

    final sessionTag = '${todayStamp}_${rolled.sessionsCompleted}_${now.microsecondsSinceEpoch}';
    if (earnedPractice && !isBaseline && !isDailyMystery) {
      applyEv(EngagementEvent(
        eventId: 'ev_task_$sessionTag',
        type: EngagementEventType.taskCompleted,
        value: 1,
        timestamp: now,
      ));
    }
    if (correctTotal > 0 && !isMysteryReplay) {
      applyEv(EngagementEvent(
        eventId: 'ev_q_$sessionTag',
        type: EngagementEventType.questionAnswered,
        value: correctTotal,
        timestamp: now,
      ));
    }
    if (highAccuracy) {
      applyEv(EngagementEvent(
        eventId: 'ev_acc_$sessionTag',
        type: EngagementEventType.accuracyTargetReached,
        value: 1,
        timestamp: now,
      ));
    }
    if (isSoundChallenge) {
      applyEv(EngagementEvent(
        eventId: 'ev_snd_$sessionTag',
        type: EngagementEventType.soundChallengeCompleted,
        value: 1,
        timestamp: now,
      ));
    }
    if (isDailyMystery && !isMysteryReplay) {
      applyEv(EngagementEvent(
        eventId: 'ev_mys_$sessionTag',
        type: EngagementEventType.bonusTaskCompleted,
        value: 1,
        timestamp: now,
      ));
    }
    if (earnedXp > 0) {
      applyEv(EngagementEvent(
        eventId: 'ev_xp_$sessionTag',
        type: EngagementEventType.xpEarned,
        value: earnedXp,
        timestamp: now,
      ));
    }

    state = rolled.copyWith(
      hasCompletedBaseline: rolled.hasCompletedBaseline || isBaseline,
      streakDays: newStreak,
      streakFreezes:
          earnedFreeze ? rolled.streakFreezes + 1 : rolled.streakFreezes,
      weekCompletion: nextWeek,
      lastWeekStamp: currentWeek,
      dailyMysteryCompleted: rolled.dailyMysteryCompleted || isDailyMystery,
      dailyHighAccSessions: rolled.dailyHighAccSessions + (highAccuracy ? 1 : 0),
      dailySoundSessions: rolled.dailySoundSessions + (isSoundChallenge ? 1 : 0),
      activeDailyQuests: quests,
      processedEventIds: processed,
      rewardLedger: ledger,
      highestSeenClockIso: now.toIso8601String(),
      mysteryOutcomes: isDailyMystery && mysteryOutcomes != null && !isMysteryReplay
          ? mysteryOutcomes
          : rolled.mysteryOutcomes,
      tryEconomy: economy,
      fieldEstimates: nextEstimates,
      fieldElos: nextElos,
      itemHealthMap: nextHealth,
      fieldTiers: nextTiers,
      recentTierUps: tierUps,
      recentWindows: nextWindows,
      exposureHistory: nextExposures,
      mistakesQueue: updatedMistakes,
      trendHistory: nextTrends,
      totalXp: rolled.totalXp + earnedXp + questXp,
      sessionsCompleted: nextTotalCompleted,
      sessionsCompletedToday: nextTodayCount,
      lastSessionDate: todayStamp,
      lastCompletionDate:
          earnedPractice ? todayStamp : rolled.lastCompletionDate,
      clearPausedSession: true,
    );
    _persist();
  }

  /// Section 5.3: Spaced repetition across 1, 3, and 7 days before clearing.
  void resolveMistakeItem(String parentBaseId, {required bool mastered}) {
    final now = DateTime.now();
    final updated = <MistakeRecord>[];
    for (final m in state.mistakesQueue) {
      if (m.item.parentBaseId != parentBaseId) {
        updated.add(m);
      } else if (!mastered) {
        updated.add(MistakeRecord(
          item: m.item,
          nextDue: now.add(const Duration(days: 1)),
          stage: 1,
        ));
      } else if (m.stage == 1) {
        updated.add(MistakeRecord(
          item: m.item,
          nextDue: now.add(const Duration(days: 3)),
          stage: 2,
        ));
      } else if (m.stage == 2) {
        updated.add(MistakeRecord(
          item: m.item,
          nextDue: now.add(const Duration(days: 7)),
          stage: 3,
        ));
      }
      // stage >= 3 and mastered => graduated from mistakes queue!
    }
    state = state.copyWith(
      mistakesQueue: updated,
      totalXp: state.totalXp + (mastered ? 15 : 5),
    );
    if (mastered) {
      dispatchEngagementEvent(
        EngagementEvent(
          eventId:
              'ev_rev_${parentBaseId}_${_dateStamp(now)}_${now.microsecondsSinceEpoch}',
          type: EngagementEventType.revisionCompleted,
          value: 1,
          timestamp: now,
        ),
      );
    }
    _persist();
  }

  /// Feature 1: Centralized idempotent engagement event dispatcher (prevents duplicate progress).
  bool dispatchEngagementEvent(EngagementEvent event) {
    final rolled = _rolledState(event.timestamp);
    if (!RewardEngine.isNewEvent(event.eventId, rolled.processedEventIds)) {
      return false;
    }
    final nextProcessed =
        RewardEngine.recordEventId(event.eventId, rolled.processedEventIds);
    final updatedQuests =
        DailyQuestCatalog.applyEvent(rolled.effectiveDailyQuests, event);
    var questXp = 0;
    var nextLedger = List<RewardTransaction>.from(rolled.rewardLedger);
    final stamp = _dateStamp(event.timestamp);
    for (var i = 0; i < updatedQuests.length; i++) {
      if (updatedQuests[i].done && !updatedQuests[i].rewarded) {
        final bonus = updatedQuests[i].template.bonusXp;
        questXp += bonus;
        nextLedger = RewardEngine.appendLedger(
          RewardTransaction(
            txId: 'quest_${updatedQuests[i].template.id}_$stamp',
            source: 'daily_quest',
            xp: bonus,
            timestamp: event.timestamp,
          ),
          nextLedger,
        );
        updatedQuests[i] = updatedQuests[i].copyWith(rewarded: true);
      }
    }
    state = rolled.copyWith(
      activeDailyQuests: updatedQuests,
      processedEventIds: nextProcessed,
      rewardLedger: nextLedger,
      totalXp: rolled.totalXp + questXp,
    );
    _persist();
    return true;
  }

  /// Feature 3: Records solved interactive tactile puzzles via idempotent events.
  bool recordInteractivePuzzleSolved(TactilePuzzleSpec spec) {
    final now = DateTime.now();
    final eventId = 'puz_${spec.puzzleId}_${_dateStamp(now)}';
    final accepted = dispatchEngagementEvent(
      EngagementEvent(
        eventId: eventId,
        type: EngagementEventType.puzzleCompleted,
        puzzleFamily: spec.family.name,
        value: 1,
        timestamp: now,
      ),
    );
    if (!accepted) return false;
    final tx = RewardTransaction(
      txId: 'tx_$eventId',
      source: 'interactive_puzzle',
      xp: 15,
      timestamp: now,
    );
    state = state.copyWith(
      totalXp: state.totalXp + 15,
      rewardLedger: RewardEngine.appendLedger(tx, state.rewardLedger),
    );
    _persist();
    return true;
  }

  /// Feature 1: Opens the Mystery Treasure Chest once all 3 daily quests are completed.
  ({int bonusXp, int bonusHearts, int bonusFreezes, int bonusHints})?
      claimDailyQuestChest([DateTime? nowOverride]) {
    final now = RewardEngine.authoritativeNow(
      deviceNow: nowOverride ?? DateTime.now(),
      highestSeenIso: state.highestSeenClockIso,
    );
    final rolled = _rolledState(now);
    final todayStamp = _dateStamp(now);
    final chestTxId = 'chest_$todayStamp';
    if (!rolled.canClaimDailyChest ||
        rolled.rewardLedger.any((t) => t.txId == chestTxId)) {
      return null;
    }

    final nextHearts = (rolled.tryEconomy.heartsRemaining + 1)
        .clamp(0, TryEconomyState.maxHearts);
    final gainedHeart = nextHearts - rolled.tryEconomy.heartsRemaining;
    final nextFreezes = (rolled.streakFreezes + 1).clamp(0, 2);
    final gainedFreeze = nextFreezes - rolled.streakFreezes;
    const bonusXp = RewardConfig.chestBonusXp;
    const bonusHints = RewardConfig.chestHintTokens;
    final nextHints =
        (rolled.hintTokens + bonusHints).clamp(0, RewardConfig.maxHintTokens);

    final tx = RewardTransaction(
      txId: chestTxId,
      source: 'daily_chest',
      xp: bonusXp,
      hearts: gainedHeart,
      freezes: gainedFreeze,
      hintTokens: bonusHints,
      timestamp: now,
    );

    state = rolled.copyWith(
      dailyChestClaimed: true,
      totalXp: rolled.totalXp + bonusXp,
      streakFreezes: nextFreezes,
      hintTokens: nextHints,
      highestSeenClockIso: now.toIso8601String(),
      rewardLedger: RewardEngine.appendLedger(tx, rolled.rewardLedger),
      tryEconomy: rolled.tryEconomy.copyWith(
        heartsRemaining: nextHearts,
        clearHeartAnchor: nextHearts >= TryEconomyState.maxHearts,
      ),
    );
    _persist();
    return (
      bonusXp: bonusXp,
      bonusHearts: gainedHeart,
      bonusFreezes: gainedFreeze,
      bonusHints: bonusHints,
    );
  }

  /// Feature 6: Equips an unlocked Chapter Accent Theme ('' resets to default).
  bool selectTheme(String themeId) {
    if (themeId.isEmpty) {
            state = state.copyWith(equippedThemeId: '');
      _persist();
      return true;
    }
    final item = CollectiblesCatalog.byId(themeId);
    if (item == null || item.kind != CollectibleKind.theme) return false;
    final unlocked = CollectiblesCatalog.isUnlocked(
      item: item,
      highestChapterReached: state.highestUnlockedChapter,
      streakDays: state.streakDays,
      sessionsCompleted: state.sessionsCompleted,
    );
    if (!unlocked) return false;
    state = state.copyWith(equippedThemeId: themeId);
    _persist();
    return true;
  }

  /// Consumes 1 Hint Token when available.
  bool consumeHintToken() {
    if (state.hintTokens <= 0) return false;
    state = state.copyWith(hintTokens: state.hintTokens - 1);
    _persist();
    return true;
  }

  /// Marks a contextual per-mechanic exercise tip as seen so it stays unobtrusive.
  void markMechanicTipSeen(String mechanicName) {
    if (state.seenMechanicTips.contains(mechanicName)) return;
    state = state.copyWith(
      seenMechanicTips: [...state.seenMechanicTips, mechanicName],
    );
    _persist();
  }

  /// Dismisses all contextual mechanic tips across all 12 exercise types.
  void skipAllMechanicTips() {
    state = state.copyWith(
      seenMechanicTips: [for (final m in QuestionMechanic.values) m.name],
    );
    _persist();
  }

  /// Allows learners to replay contextual exercise tips from Profile/Settings.
  void resetMechanicTips() {
    state = state.copyWith(seenMechanicTips: const []);
    _persist();
  }

  /// Feature 6: Equips an unlocked Chapter Avatar Frame.
  bool selectAvatarFrame(int frameIndex) {
    if (!state.isFrameUnlocked(frameIndex)) return false;
    state = state.copyWith(
      avatarConfig: state.avatarConfig.copyWith(photoTintIndex: frameIndex),
    );
    _persist();
    return true;
  }

  /// Feature 5: Builds a compact "Beat My Score" challenge code for a 7-question seed.
  static String buildDuelCode({required int seed, required int myScore}) {
    final codeSeed = (seed.abs() % 9000) + 1000;
    final score = myScore.clamp(0, 7);
    return 'DUEL-$codeSeed-$score';
  }

  /// Parses `DUEL-4829-6` into (seed, targetScore).
  static ({int seed, int targetScore})? parseDuelCode(String raw) {
    final match = RegExp(
      r'^DUEL-(\d{4})-(\d)$',
      caseSensitive: false,
    ).firstMatch(raw.trim());
    if (match == null) return null;
    final seed = int.tryParse(match.group(1) ?? '');
    final targetScore = int.tryParse(match.group(2) ?? '');
    if (seed == null || targetScore == null) return null;
    return (seed: seed, targetScore: targetScore.clamp(0, 7));
  }

  /// Feature 5: Records a completed 7-question seeded Friend Mini-Duel.
  void recordFriendDuelResult({
    required String opponentName,
    required int seed,
    required int myScore,
    required int friendScore,
    int totalQuestions = 7,
  }) {
    final rec = FriendDuelRecord(
      id: 'duel_${DateTime.now().millisecondsSinceEpoch}',
      opponentName: opponentName,
      seed: seed,
      myScore: myScore,
      friendScore: friendScore,
      totalQuestions: totalQuestions,
      createdIso: DateTime.now().toIso8601String(),
    );
    final updated = [rec, ...state.friendDuels];
    if (updated.length > 12) updated.removeLast();
    state = state.copyWith(friendDuels: updated);
    dispatchEngagementEvent(
      EngagementEvent(
        eventId: 'ev_duel_${seed}_${rec.id}',
        type: EngagementEventType.duelCompleted,
        value: 1,
        timestamp: DateTime.now(),
      ),
    );
    _persist();
  }

  Future<void> deleteAllLocalData() async {
    _mutatedBeforeHydrate = true;
    _dataEpoch++;
    await _persistChain;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    await prefs.remove('streak_days');
    await prefs.remove('done_today');
    await _notifyHomeWidgetPlatform();
    await _syncDailyReminderPlatform(const AppState());
    if (!ref.mounted) return;
    await ref
        .read(adGatewayProvider)
        .configureForAgeBand(AgeBand.unknown, isPremium: false);
    if (!ref.mounted) return;
    state = AppState(
      isHydrated: true,
      fieldEstimates: {
        for (final f in CognitiveField.values) f: IrtEstimate.initial,
      },
      fieldElos: {
        for (final f in CognitiveField.values) f: const FieldEloState(),
      },
      fieldTiers: {for (final f in CognitiveField.values) f: 2},
      trendHistory: const [],
    );
  }
}
