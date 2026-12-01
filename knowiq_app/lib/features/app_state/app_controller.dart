import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  const WeeklyPoint(this.label, this.index, this.margin);

  Map<String, dynamic> toJson() => {
        'label': label,
        'index': index,
        'margin': margin,
      };

  factory WeeklyPoint.fromJson(Map<String, dynamic> json) => WeeklyPoint(
        json['label'] as String? ?? 'S1',
        (json['index'] as num?)?.toInt() ?? 100,
        (json['margin'] as num?)?.toInt() ?? 12,
      );
}

class AchievementBadge {
  final String id;
  final String title;
  final String subtitle;
  final bool unlocked;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.unlocked,
  });
}

class AppState {
  final bool isHydrated;
  final int? userAge;
  final AgeBand ageBand;
  final bool hasCompletedBaseline;
  final bool comfortMode;
  final int portrait;
  final String photo;
  final String cartoonPhoto;
  final bool showPhoto;
  final bool darkMode;
  final bool soundEnabled;
  final bool useAlternateIcon;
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
  final bool timedChallengeEnabled;

  const AppState({
    this.isHydrated = false,
    this.userAge,
    this.ageBand = AgeBand.unknown,
    this.hasCompletedBaseline = false,
    this.comfortMode = false,
    this.portrait = 1,
    this.photo = '',
    this.cartoonPhoto = '',
    this.showPhoto = false,
    this.darkMode = false,
    this.soundEnabled = true,
    this.useAlternateIcon = false,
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
    this.timedChallengeEnabled = false,
  });

  bool get effectiveTimedMode =>
      timedChallengeEnabled && !comfortMode && !ageBand.isChildOrUnknown;

  int get goalProgressCount => sessionsCompletedToday.clamp(0, dailyGoal);

  List<AchievementBadge> get achievements {
    final exploredCount = fieldEstimates.values
        .where((e) => e.attemptCount > 0)
        .length;
    return [
      AchievementBadge(
        id: 'first_session',
        title: 'First Game',
        subtitle: 'Finish your first brain workout',
        unlocked: sessionsCompleted >= 1,
      ),
      AchievementBadge(
        id: 'mystery_solver',
        title: 'Mystery Solver',
        subtitle: 'Finish a Daily Mystery',
        unlocked: dailyMysteryCompleted,
      ),
      AchievementBadge(
        id: 'all_12',
        title: 'All 12 Skills',
        subtitle: 'Try all 12 skills ($exploredCount of 12)',
        unlocked: exploredCount >= 12,
      ),
      AchievementBadge(
        id: 'xp_100',
        title: '100 Points',
        subtitle: 'Earn 100 practice points',
        unlocked: totalXp >= 100,
      ),
    ];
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

  /// Rotates 2 cognitive fields per day across all 12 fields (6-day cycle).
  List<CognitiveField> todayFields(DateTime now) {
    final dayIdx = (now.difference(DateTime(2026, 1, 1)).inDays % 6).abs();
    final f1 = CognitiveField.values[dayIdx * 2];
    final f2 = CognitiveField.values[dayIdx * 2 + 1];
    return [f1, f2];
  }

  AppState copyWith({
    bool? isHydrated,
    int? userAge,
    bool clearAge = false,
    AgeBand? ageBand,
    bool? hasCompletedBaseline,
    bool? comfortMode,
    int? portrait,
    String? photo,
    String? cartoonPhoto,
    bool? showPhoto,
    bool? darkMode,
    bool? soundEnabled,
    bool? useAlternateIcon,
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
    bool? timedChallengeEnabled,
  }) {
    return AppState(
      isHydrated: isHydrated ?? this.isHydrated,
      userAge: clearAge ? null : (userAge ?? this.userAge),
      ageBand: ageBand ?? this.ageBand,
      hasCompletedBaseline: hasCompletedBaseline ?? this.hasCompletedBaseline,
      comfortMode: comfortMode ?? this.comfortMode,
      portrait: portrait ?? this.portrait,
      photo: photo ?? this.photo,
      cartoonPhoto: cartoonPhoto ?? this.cartoonPhoto,
      showPhoto: showPhoto ?? this.showPhoto,
      darkMode: darkMode ?? this.darkMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      useAlternateIcon: useAlternateIcon ?? this.useAlternateIcon,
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
      timedChallengeEnabled:
          timedChallengeEnabled ?? this.timedChallengeEnabled,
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

      state = state.copyWith(
        isHydrated: true,
        userAge: age,
        ageBand: band,
        hasCompletedBaseline: map['hasCompletedBaseline'] as bool? ?? false,
        comfortMode: map['comfortMode'] as bool? ?? (age != null && age >= 50),
        portrait: ((map['portrait'] as int?) ?? 1).clamp(0, 3),
        cartoonPhoto: map['cartoonPhoto'] as String? ?? '',
        photo: map['photo'] as String? ?? '',
        showPhoto: map['showPhoto'] as bool? ?? false,
        darkMode: map['darkMode'] as bool? ?? false,
        soundEnabled: map['soundEnabled'] as bool? ?? true,
        useAlternateIcon: map['useAlternateIcon'] as bool? ?? false,
        streakDays: map['streakDays'] as int? ?? 0,
        streakFreezes: map['streakFreezes'] as int? ?? 1,
        weekCompletion: parsedWeek,
        totalXp: map['totalXp'] as int? ?? 0,
        sessionsCompleted: map['sessionsCompleted'] as int? ?? 0,
        dailyGoal: savedGoal,
        sessionsCompletedToday: savedTodayCount,
        lastSessionDate: todayStamp,
        timedChallengeEnabled: map['timedChallengeEnabled'] as bool? ?? false,
        dailyMysteryCompleted:
            isSameDay ? (map['dailyMysteryCompleted'] as bool? ?? false) : false,
        mysteryOutcomes: savedMysteryOutcomes,
        tryEconomy: savedTryEconomy,
        fieldEstimates: savedEstimates,
        fieldTiers: savedTiers,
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
        'userAge': state.userAge,
        'hasCompletedBaseline': state.hasCompletedBaseline,
        'comfortMode': state.comfortMode,
        'photo': state.photo,
        'cartoonPhoto': state.cartoonPhoto,
        'portrait': state.portrait,
        'showPhoto': state.showPhoto,
        'darkMode': state.darkMode,
        'soundEnabled': state.soundEnabled,
        'useAlternateIcon': state.useAlternateIcon,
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
        'exposureHistory': {
          for (final entry in state.exposureHistory.entries)
            entry.key: entry.value.toIso8601String(),
        },
        'mistakesQueue': state.mistakesQueue.map((m) => m.toJson()).toList(),
        'trendHistory': state.trendHistory.map((p) => p.toJson()).toList(),
      }),
    );
  }

  Future<void> setAge(int age) async {
    final band = AgeBand.fromAge(age);
    state = state.copyWith(
      userAge: age,
      ageBand: band,
      comfortMode: age >= 50 ? true : state.comfortMode,
      timedChallengeEnabled:
          (age >= 50 || band.isChildOrUnknown) ? false : state.timedChallengeEnabled,
    );
    await _persist();
    await ref
        .read(adGatewayProvider)
        .configureForAgeBand(band, isPremium: state.tryEconomy.isPremium);
  }

  void toggleComfortMode(bool value) {
    state = state.copyWith(
      comfortMode: value,
      timedChallengeEnabled: value ? false : state.timedChallengeEnabled,
    );
    _persist();
  }

  void setDailyGoal(int goal) {
    state = state.copyWith(dailyGoal: goal.clamp(1, 3));
    _persist();
  }

  void toggleTimedChallenge(bool value) {
    if (state.comfortMode || state.ageBand.isChildOrUnknown) {
      state = state.copyWith(timedChallengeEnabled: false);
    } else {
      state = state.copyWith(timedChallengeEnabled: value);
    }
    _persist();
  }

  Future<void> setPortrait({int? cartoon, String? photo, String? cartoonPhoto, required bool showPhoto}) async {
    state = state.copyWith(portrait: cartoon ?? (photo == '' && state.portrait == 0 ? 1 : state.portrait), photo: photo, cartoonPhoto: photo == '' ? '' : cartoonPhoto, showPhoto: showPhoto);
    await _persist();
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
  }) {
    final now = DateTime.now();
    final nextEstimates = Map<CognitiveField, IrtEstimate>.from(
      state.fieldEstimates,
    );
    final nextTiers = Map<CognitiveField, int>.from(state.fieldTiers);
    final nextWindows = Map<CognitiveField, List<bool>>.from(
      state.recentWindows,
    );
    final nextExposures = Map<String, DateTime>.from(state.exposureHistory);

    var correctTotal = 0;
    var itemTotal = 0;

    for (final entry in resultsByField.entries) {
      final field = entry.key;
      final obs = entry.value;
      if (obs.isEmpty) continue;
      itemTotal += obs.length;
      correctTotal += obs.where((o) => o.isCorrect).length;

      final prevEst = nextEstimates[field] ?? IrtEstimate.initial;
      final updated = IrtEngine.estimateEap(obs);
      // Smoothly blend prior theta with new session evidence
      final weight = prevEst.attemptCount == 0 ? 1.0 : 0.45;
      final blendedTheta =
          (1.0 - weight) * prevEst.thetaHat + weight * updated.thetaHat;
      final newCount = prevEst.attemptCount + obs.length;
      final newSe =
          (prevEst.standardError * 0.85).clamp(0.20, 0.90);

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
        nextTiers[field] = IrtEngine.nextAdaptiveTier(
          currentTier: nextTiers[field] ?? 2,
          recentWindow: trimmed,
          consecutiveWrong: consWrong,
        );
      }
    }

    // Update mistakes notebook (+1 day initial interval)
    final updatedMistakes = List<MistakeRecord>.from(state.mistakesQueue);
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

    // Consume 1 try only for regular practice sessions (baseline/mystery/review are free)
    var economy = state.tryEconomy;
    if (!isBaseline && countsAsTry && !economy.isPremium && itemTotal > 0) {
      if (economy.freeRemaining > 0) {
        economy = TryEconomyState(
          freeTriesUsedToday: economy.freeTriesUsedToday + 1,
          rewardedTriesGrantedToday: economy.rewardedTriesGrantedToday,
          rewardedTriesUsedToday: economy.rewardedTriesUsedToday,
          isPremium: false,
        );
      } else if (economy.rewardedRemaining > 0) {
        economy = TryEconomyState(
          freeTriesUsedToday: economy.freeTriesUsedToday,
          rewardedTriesGrantedToday: economy.rewardedTriesGrantedToday,
          rewardedTriesUsedToday: economy.rewardedTriesUsedToday + 1,
          isPremium: false,
        );
      }
    }

    final weekdayIdx = (now.weekday - 1).clamp(0, 6);
    final nextWeek = List<bool>.from(state.weekCompletion);
    final earnedPractice = itemTotal > 0;
    final earnedToday = earnedPractice && !nextWeek[weekdayIdx];
    if (earnedPractice) {
      nextWeek[weekdayIdx] = true;
    }

    final newStreak = earnedToday ? state.streakDays + 1 : state.streakDays;
    final earnedFreeze =
        earnedToday && newStreak > 0 && newStreak % 7 == 0 && state.streakFreezes < 2;

    final earnedXp = earnedPractice ? (25 + correctTotal * 5 + 10) : 0;
    final todayStamp = _dateStamp(now);
    final prevTodayCount =
        state.lastSessionDate == todayStamp ? state.sessionsCompletedToday : 0;
    final didCountToday = !isBaseline && itemTotal > 0;
    final nextTodayCount = didCountToday ? prevTodayCount + 1 : prevTodayCount;

    final nextTrends = List<WeeklyPoint>.from(state.trendHistory);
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
          'S${state.sessionsCompleted + 1}',
          nextEst.practiceIndex,
          nextEst.margin95,
        ),
      );
      if (nextTrends.length > 12) {
        nextTrends.removeAt(0);
      }
    }

    state = state.copyWith(
      hasCompletedBaseline: state.hasCompletedBaseline || isBaseline,
      streakDays: newStreak,
      streakFreezes: earnedFreeze ? state.streakFreezes + 1 : state.streakFreezes,
      weekCompletion: nextWeek,
      dailyMysteryCompleted: state.dailyMysteryCompleted || isDailyMystery,
      mysteryOutcomes: isDailyMystery && mysteryOutcomes != null
          ? mysteryOutcomes
          : state.mysteryOutcomes,
      tryEconomy: economy,
      fieldEstimates: nextEstimates,
      fieldTiers: nextTiers,
      recentWindows: nextWindows,
      exposureHistory: nextExposures,
      mistakesQueue: updatedMistakes,
      trendHistory: nextTrends,
      totalXp: state.totalXp + earnedXp,
      sessionsCompleted:
          earnedPractice ? state.sessionsCompleted + 1 : state.sessionsCompleted,
      sessionsCompletedToday: nextTodayCount,
      lastSessionDate: todayStamp,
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
        final nextStage = (m.stage + 1).clamp(1, 3);
        final days = nextStage == 2 ? 3 : 7;
        updated.add(MistakeRecord(
          item: m.item,
          nextDue: now.add(Duration(days: days)),
          stage: nextStage,
        ));
      }
    }
    state = state.copyWith(
      mistakesQueue: updated,
      totalXp: state.totalXp + (mastered ? 15 : 5),
    );
    _persist();
  }

  /// One-tap Local Data Erasure (Google Play User Data / COPPA / DPDP compliant).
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
