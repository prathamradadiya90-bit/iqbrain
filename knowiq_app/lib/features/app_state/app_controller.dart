import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/widgets/know_brand_widgets.dart';
import '../cognitive_engine/domain/cognitive_field.dart';
import '../cognitive_engine/domain/irt_engine.dart';
import '../cognitive_engine/domain/question_item.dart';
import '../cognitive_engine/data/item_repository.dart';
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

  const PausedWorkoutSnapshot({
    required this.title,
    required this.questionIndex,
    required this.items,
    this.outcomes = const [],
    this.missedItems = const [],
    this.countsAsTry = true,
    this.untimed = true,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'questionIndex': questionIndex,
        'items': items.map((q) => q.toJson()).toList(),
        'outcomes': outcomes,
        'missedItems': missedItems.map((q) => q.toJson()).toList(),
        'countsAsTry': countsAsTry,
        'untimed': untimed,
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
  final bool comfortMode;
  final bool highContrast;
  final bool reducedMotion;
  final bool audioGuidance;
  final bool simplifiedInterface;
  final bool darkMode;
  final bool soundEnabled;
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
    this.comfortMode = false,
    this.highContrast = false,
    this.reducedMotion = false,
    this.audioGuidance = false,
    this.simplifiedInterface = false,
    this.darkMode = false,
    this.soundEnabled = true,
    this.useAlternateIcon = false,
    this.avatarConfig = const KnowAvatarConfig(),
    this.photoBase64 = '',
    this.cartoonPhotoBase64 = '',
    this.preferCartoonPhoto = true,
    this.streakPausedUntilIso,
    this.recentTierUps = const [],
    this.interests = const ['Logic & Puzzles', 'Pattern Recognition', 'Memory Boost'],
    this.learningPreference = 'Mixed Challenges',
    this.remindersEnabled = true,
    this.reminderHour = 20,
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
    this.lastWeekStamp = '',
    this.timedChallengeEnabled = false,
    this.pausedQuestionIndex,
    this.pausedSessionTitle,
    this.pausedWorkout,
    this.notifications = const [
      AppNotificationItem(
        id: 'n1',
        title: 'Daily Practice Ready',
        body: 'Your next 2-minute challenge is ready whenever you are.',
        timeLabel: 'Today',
      ),
      AppNotificationItem(
        id: 'n2',
        title: 'Honest Progress Tracking',
        body: 'Accuracy trends update after every finished workout.',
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

  List<AchievementBadge> get achievements {
    final explored = exploredSkillCount;
    final totalFields = CognitiveField.values.length;
    return [
      AchievementBadge(
        id: 'first_session',
        title: 'First Game',
        subtitle: 'Finish your first brain workout',
        unlocked: sessionsCompleted >= 1,
        category: 'Starter',
        progress: sessionsCompleted >= 1 ? 1.0 : 0.0,
        progressLabel: '${sessionsCompleted.clamp(0, 1)} / 1',
      ),
      AchievementBadge(
        id: 'mystery_solver',
        title: 'Mystery Solver',
        subtitle: 'Finish a Daily Mystery',
        unlocked: dailyMysteryCompleted,
        category: 'Curiosity',
        progress: dailyMysteryCompleted ? 1.0 : 0.0,
        progressLabel: dailyMysteryCompleted ? '1 / 1' : '0 / 1',
      ),
      AchievementBadge(
        id: 'streak_7',
        title: '7-Day Habit',
        subtitle: 'Practice 7 days in a row',
        unlocked: streakDays >= 7,
        category: 'Consistency',
        progress: (streakDays / 7).clamp(0.0, 1.0),
        progressLabel: '${streakDays.clamp(0, 7)} / 7 days',
      ),
      AchievementBadge(
        id: 'all_12',
        title: 'All Skills Explorer',
        subtitle: 'Try all cognitive skills ($explored of $totalFields)',
        unlocked: explored >= totalFields,
        category: 'Mastery',
        progress: (explored / totalFields).clamp(0.0, 1.0),
        progressLabel: '$explored / $totalFields',
      ),
      AchievementBadge(
        id: 'xp_100',
        title: '100 XP Milestone',
        subtitle: 'Earn 100 practice points',
        unlocked: totalXp >= 100,
        category: 'Growth',
        progress: (totalXp / 100).clamp(0.0, 1.0),
        progressLabel: '${totalXp.clamp(0, 100)} / 100 XP',
      ),
      AchievementBadge(
        id: 'xp_500',
        title: 'Level 3 Thinker',
        subtitle: 'Reach 400+ XP with steady practice',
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
    final pool = matching.isNotEmpty ? matching : CognitiveField.values;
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

  /// Rotates 2 cognitive fields per day across all fields (6-day cycle).
  List<CognitiveField> todayFields(DateTime now) {
    final dayIdx = (now.difference(DateTime(2026, 1, 1)).inDays % 6).abs();
    final f1 = CognitiveField.values[dayIdx * 2];
    final f2 = CognitiveField.values[dayIdx * 2 + 1];
    return [f1, f2];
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
    bool? comfortMode,
    bool? highContrast,
    bool? reducedMotion,
    bool? audioGuidance,
    bool? simplifiedInterface,
    bool? darkMode,
    bool? soundEnabled,
    bool? useAlternateIcon,
    KnowAvatarConfig? avatarConfig,
    String? photoBase64,
    String? cartoonPhotoBase64,
    bool? preferCartoonPhoto,
    String? streakPausedUntilIso,
    bool clearStreakPause = false,
    List<String>? recentTierUps,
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
      comfortMode: comfortMode ?? this.comfortMode,
      highContrast: highContrast ?? this.highContrast,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      audioGuidance: audioGuidance ?? this.audioGuidance,
      simplifiedInterface: simplifiedInterface ?? this.simplifiedInterface,
      darkMode: darkMode ?? this.darkMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      useAlternateIcon: useAlternateIcon ?? this.useAlternateIcon,
      avatarConfig: avatarConfig ?? this.avatarConfig,
      photoBase64: photoBase64 ?? this.photoBase64,
      cartoonPhotoBase64: cartoonPhotoBase64 ?? this.cartoonPhotoBase64,
      preferCartoonPhoto: preferCartoonPhoto ?? this.preferCartoonPhoto,
      streakPausedUntilIso: clearStreakPause
          ? null
          : (streakPausedUntilIso ?? this.streakPausedUntilIso),
      recentTierUps: recentTierUps ?? this.recentTierUps,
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

  @override
  AppState build() {
    Future.microtask(_hydrate);
    return AppState(
      fieldEstimates: {
        for (final f in CognitiveField.values) f: IrtEstimate.initial,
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
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) {
      state = state.copyWith(isHydrated: true);
      return;
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final now = DateTime.now();
      final age = map['userAge'] as int?;
      final band = AgeBand.fromAge(age);
      final isPrem = map['isPremium'] as bool? ?? false;
      final todayStamp = _dateStamp(now);
      final currentWeek = _weekStamp(now);
      final savedDate = map['lastSessionDate'] as String? ?? '';
      final savedWeek = map['lastWeekStamp'] as String? ?? '';
      final isSameDay = savedDate == todayStamp;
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

      final savedTryEconomy = TryEconomyState(
        freeTriesUsedToday:
            isSameDay ? (map['freeTriesUsedToday'] as int? ?? 0) : 0,
        rewardedTriesGrantedToday:
            isSameDay ? (map['rewardedTriesGrantedToday'] as int? ?? 0) : 0,
        rewardedTriesUsedToday:
            isSameDay ? (map['rewardedTriesUsedToday'] as int? ?? 0) : 0,
        heartsUsedToday:
            isSameDay ? (map['heartsUsedToday'] as int? ?? 0) : 0,
        isPremium: isPrem,
      );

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
        comfortMode: map['comfortMode'] as bool? ?? (age != null && age >= 50),
        highContrast: map['highContrast'] as bool? ?? false,
        reducedMotion: map['reducedMotion'] as bool? ?? false,
        audioGuidance: map['audioGuidance'] as bool? ?? false,
        simplifiedInterface: map['simplifiedInterface'] as bool? ?? false,
        darkMode: map['darkMode'] as bool? ?? false,
        soundEnabled: map['soundEnabled'] as bool? ?? true,
        useAlternateIcon: map['useAlternateIcon'] as bool? ?? false,
        avatarConfig: savedAvatar,
        photoBase64: map['photoBase64'] as String? ?? '',
        cartoonPhotoBase64: map['cartoonPhotoBase64'] as String? ?? '',
        preferCartoonPhoto: map['preferCartoonPhoto'] as bool? ?? true,
        streakPausedUntilIso: map['streakPausedUntilIso'] as String?,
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
        streakDays: map['streakDays'] as int? ?? 0,
        streakFreezes: map['streakFreezes'] as int? ?? 1,
        weekCompletion: parsedWeek,
        totalXp: map['totalXp'] as int? ?? 0,
        sessionsCompleted: map['sessionsCompleted'] as int? ?? 0,
        dailyGoal: savedGoal,
        sessionsCompletedToday: savedTodayCount,
        lastSessionDate: todayStamp,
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
      await ref
          .read(adGatewayProvider)
          .configureForAgeBand(band, isPremium: isPrem);
    } catch (_) {
      state = state.copyWith(isHydrated: true);
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final weekdayIdx = (now.weekday - 1).clamp(0, 6);
    await prefs.setInt('streak_days', state.streakDays);
    await prefs.setBool('done_today', state.weekCompletion[weekdayIdx]);
    await prefs.setString(
      _prefsKey,
      jsonEncode({
        'userName': state.userName,
        'userGender': state.userGender,
        'userDob': state.userDob,
        'userCountry': state.userCountry,
        'userLanguage': state.userLanguage,
        'isGoogleAuth': state.isGoogleAuth,
        'userEmail': state.userEmail,
        'userAge': state.userAge,
        'hasCompletedBaseline': state.hasCompletedBaseline,
        'comfortMode': state.comfortMode,
        'highContrast': state.highContrast,
        'reducedMotion': state.reducedMotion,
        'audioGuidance': state.audioGuidance,
        'simplifiedInterface': state.simplifiedInterface,
        'darkMode': state.darkMode,
        'soundEnabled': state.soundEnabled,
        'useAlternateIcon': state.useAlternateIcon,
        'avatarConfig': state.avatarConfig.toJson(),
        'photoBase64': state.photoBase64,
        'cartoonPhotoBase64': state.cartoonPhotoBase64,
        'preferCartoonPhoto': state.preferCartoonPhoto,
        if (state.streakPausedUntilIso != null)
          'streakPausedUntilIso': state.streakPausedUntilIso,
        'pausedQuestionIndex': state.pausedQuestionIndex,
        'pausedSessionTitle': state.pausedSessionTitle,
        if (state.pausedWorkout != null)
          'pausedWorkout': state.pausedWorkout!.toJson(),
        'readNotificationIds': [
          for (final n in state.notifications)
            if (!n.unread) n.id,
        ],
        'interests': state.interests,
        'learningPreference': state.learningPreference,
        'remindersEnabled': state.remindersEnabled,
        'reminderHour': state.reminderHour,
        'quietHoursEnabled': state.quietHoursEnabled,
        'parentConsentGranted': state.parentConsentGranted,
        'childName': state.childName,
        'childAge': state.childAge,
        'childDailyCapMinutes': state.childDailyCapMinutes,
        'streakDays': state.streakDays,
        'streakFreezes': state.streakFreezes,
        'weekCompletion': state.weekCompletion,
        'lastWeekStamp': _weekStamp(now),
        'totalXp': state.totalXp,
        'sessionsCompleted': state.sessionsCompleted,
        'dailyGoal': state.dailyGoal,
        'sessionsCompletedToday': state.sessionsCompletedToday,
        'lastSessionDate': _dateStamp(now),
        'timedChallengeEnabled': state.timedChallengeEnabled,
        'dailyMysteryCompleted': state.dailyMysteryCompleted,
        'mysteryOutcomes': state.mysteryOutcomes,
        'freeTriesUsedToday': state.tryEconomy.freeTriesUsedToday,
        'rewardedTriesGrantedToday':
            state.tryEconomy.rewardedTriesGrantedToday,
        'rewardedTriesUsedToday': state.tryEconomy.rewardedTriesUsedToday,
        'heartsUsedToday': state.tryEconomy.heartsUsedToday,
        'isPremium': state.tryEconomy.isPremium,
        'fieldEstimates': {
          for (final entry in state.fieldEstimates.entries)
            '${entry.key.id}': {
              'theta': entry.value.thetaHat,
              'se': entry.value.standardError,
              'count': entry.value.attemptCount,
            },
        },
        'fieldTiers': {
          for (final entry in state.fieldTiers.entries)
            '${entry.key.id}': entry.value,
        },
        'recentWindows': {
          for (final entry in state.recentWindows.entries)
            '${entry.key.id}': entry.value,
        },
        'exposureHistory': {
          for (final entry in state.exposureHistory.entries)
            entry.key: entry.value.toIso8601String(),
        },
        'mistakesQueue': state.mistakesQueue.map((m) => m.toJson()).toList(),
        'trendHistory': state.trendHistory.map((p) => p.toJson()).toList(),
      }),
    );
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
    await ref
        .read(adGatewayProvider)
        .configureForAgeBand(band, isPremium: state.tryEconomy.isPremium);
  }

  Future<void> setAge(int age) async {
    final band = AgeBand.fromAge(age);
    state = state.copyWith(
      userAge: age,
      ageBand: band,
      comfortMode: age >= 50 ? true : state.comfortMode,
      audioGuidance: (age <= 7 || age >= 60) ? true : state.audioGuidance,
      timedChallengeEnabled:
          (age >= 50 || band.isChildOrUnknown) ? false : state.timedChallengeEnabled,
    );
    await _persist();
    await ref
        .read(adGatewayProvider)
        .configureForAgeBand(band, isPremium: state.tryEconomy.isPremium);
  }

  void updateBasicProfile({
    String? name,
    String? country,
    String? language,
    String? email,
  }) {
    state = state.copyWith(
      userName: name?.trim().isNotEmpty == true ? name!.trim() : state.userName,
      userCountry: country ?? state.userCountry,
      userLanguage: language ?? state.userLanguage,
      userEmail: email ?? state.userEmail,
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
  }) {
    state = state.copyWith(
      highContrast: highContrast ?? state.highContrast,
      reducedMotion: reducedMotion ?? state.reducedMotion,
      audioGuidance: audioGuidance ?? state.audioGuidance,
      simplifiedInterface: simplifiedInterface ?? state.simplifiedInterface,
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

  AppState _rolledState(DateTime now) {
    final todayStamp = _dateStamp(now);
    final currentWeek = _weekStamp(now);
    final dayChanged =
        state.lastSessionDate.isNotEmpty && state.lastSessionDate != todayStamp;
    final weekChanged =
        state.lastWeekStamp.isNotEmpty && state.lastWeekStamp != currentWeek;
    if (!dayChanged && !weekChanged) return state;
    return state.copyWith(
      weekCompletion: weekChanged
          ? const [false, false, false, false, false, false, false]
          : state.weekCompletion,
      lastWeekStamp: currentWeek,
      sessionsCompletedToday: dayChanged ? 0 : state.sessionsCompletedToday,
      dailyMysteryCompleted: dayChanged ? false : state.dailyMysteryCompleted,
      mysteryOutcomes: dayChanged ? const [] : state.mysteryOutcomes,
      tryEconomy: dayChanged
          ? TryEconomyState(isPremium: state.tryEconomy.isPremium)
          : state.tryEconomy,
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

  void setPremium(bool isPremium) {
    state = state.copyWith(
      tryEconomy: TryEconomyState(
        freeTriesUsedToday: state.tryEconomy.freeTriesUsedToday,
        rewardedTriesGrantedToday: state.tryEconomy.rewardedTriesGrantedToday,
        rewardedTriesUsedToday: state.tryEconomy.rewardedTriesUsedToday,
        heartsUsedToday: state.tryEconomy.heartsUsedToday,
        isPremium: isPremium,
      ),
    );
    _persist();
    unawaited(
      ref
          .read(adGatewayProvider)
          .configureForAgeBand(state.ageBand, isPremium: isPremium),
    );
  }

  Future<bool> claimRewardedExtraTry() async {
    refreshCalendarState();
    if (!AdPolicyGuard.canOfferRewardedAd(
      band: state.ageBand,
      economy: state.tryEconomy,
    )) {
      return false;
    }
    final earned = await ref.read(adGatewayProvider).showOptInRewardedAd();
    if (!earned) return false;
    state = state.copyWith(
      tryEconomy: TryEconomyState(
        freeTriesUsedToday: state.tryEconomy.freeTriesUsedToday,
        rewardedTriesGrantedToday:
            state.tryEconomy.rewardedTriesGrantedToday + 1,
        rewardedTriesUsedToday: state.tryEconomy.rewardedTriesUsedToday,
        isPremium: state.tryEconomy.isPremium,
      ),
    );
    await _persist();
    return true;
  }

  void recordSessionCompletion({
    required bool isBaseline,
    bool countsAsTry = true,
    bool isDailyMystery = false,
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

    for (final item in completedItems) {
      nextExposures[item.parentBaseId] = now;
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

    var economy = rolled.tryEconomy;
    if (!isBaseline && countsAsTry && !isMysteryReplay && itemTotal > 0) {
      if (economy.freeRemaining > 0) {
        economy = TryEconomyState(
          freeTriesUsedToday: economy.freeTriesUsedToday + 1,
          rewardedTriesGrantedToday: economy.rewardedTriesGrantedToday,
          rewardedTriesUsedToday: economy.rewardedTriesUsedToday,
          heartsUsedToday: economy.heartsUsedToday,
          isPremium: economy.isPremium,
        );
      } else if (economy.isPremium && economy.heartsRemaining > 0) {
        economy = TryEconomyState(
          freeTriesUsedToday: economy.freeTriesUsedToday,
          rewardedTriesGrantedToday: economy.rewardedTriesGrantedToday,
          rewardedTriesUsedToday: economy.rewardedTriesUsedToday,
          heartsUsedToday: economy.heartsUsedToday + 1,
          isPremium: true,
        );
      } else if (!economy.isPremium && economy.rewardedRemaining > 0) {
        economy = TryEconomyState(
          freeTriesUsedToday: economy.freeTriesUsedToday,
          rewardedTriesGrantedToday: economy.rewardedTriesGrantedToday,
          rewardedTriesUsedToday: economy.rewardedTriesUsedToday + 1,
          heartsUsedToday: economy.heartsUsedToday,
          isPremium: false,
        );
      }
    }

    final weekdayIdx = (now.weekday - 1).clamp(0, 6);
    final nextWeek = List<bool>.from(rolled.weekCompletion);
    final earnedPractice = itemTotal > 0 && !isMysteryReplay;
    final earnedToday = earnedPractice && !nextWeek[weekdayIdx];
    if (earnedPractice) {
      nextWeek[weekdayIdx] = true;
    }

    final newStreak = earnedToday ? rolled.streakDays + 1 : rolled.streakDays;
    final earnedFreeze = earnedToday &&
        newStreak > 0 &&
        (newStreak % 3 == 0 || newStreak % 7 == 0) &&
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
          'S${rolled.sessionsCompleted + 1}',
          nextEst.practiceIndex,
          nextEst.margin95,
          now,
        ),
      );
      if (nextTrends.length > 40) {
        nextTrends.removeAt(0);
      }
    }

    state = rolled.copyWith(
      hasCompletedBaseline: rolled.hasCompletedBaseline || isBaseline,
      streakDays: newStreak,
      streakFreezes:
          earnedFreeze ? rolled.streakFreezes + 1 : rolled.streakFreezes,
      weekCompletion: nextWeek,
      lastWeekStamp: currentWeek,
      dailyMysteryCompleted: rolled.dailyMysteryCompleted || isDailyMystery,
      mysteryOutcomes: isDailyMystery && mysteryOutcomes != null && !isMysteryReplay
          ? mysteryOutcomes
          : rolled.mysteryOutcomes,
      tryEconomy: economy,
      fieldEstimates: nextEstimates,
      fieldTiers: nextTiers,
      recentTierUps: tierUps,
      recentWindows: nextWindows,
      exposureHistory: nextExposures,
      mistakesQueue: updatedMistakes,
      trendHistory: nextTrends,
      totalXp: rolled.totalXp + earnedXp,
      sessionsCompleted:
          earnedPractice ? rolled.sessionsCompleted + 1 : rolled.sessionsCompleted,
      sessionsCompletedToday: nextTodayCount,
      lastSessionDate: todayStamp,
      clearPausedSession: true,
    );
    _persist();
  }

  void resolveMistakeItem(String parentBaseId, {required bool mastered}) {
    final now = DateTime.now();
    final updated = <MistakeRecord>[];
    for (final m in state.mistakesQueue) {
      if (m.item.parentBaseId != parentBaseId) {
        updated.add(m);
      } else if (!mastered) {
        // Missed again: keep at stage 1 (+1d) rather than advancing retention spacing.
        updated.add(MistakeRecord(
          item: m.item,
          nextDue: now.add(const Duration(days: 1)),
          stage: 1,
        ));
      }
    }
    state = state.copyWith(
      mistakesQueue: updated,
      totalXp: state.totalXp + (mastered ? 15 : 5),
    );
    _persist();
  }

  Future<void> deleteAllLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    await prefs.remove('streak_days');
    await prefs.remove('done_today');
    await ref
        .read(adGatewayProvider)
        .configureForAgeBand(AgeBand.unknown, isPremium: false);
    state = AppState(
      isHydrated: true,
      fieldEstimates: {
        for (final f in CognitiveField.values) f: IrtEstimate.initial,
      },
      fieldTiers: {for (final f in CognitiveField.values) f: 2},
      trendHistory: const [],
    );
  }
}
