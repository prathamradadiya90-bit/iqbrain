import 'dart:math' as math;
import 'question_item.dart';

/// Per-field hidden Elo rating state (Section 6.4).
/// Never shown directly to the user; drives adaptive difficulty selection (~80% target).
class FieldEloState {
  final double rating;
  final int answerCount;
  final int consecutiveWrong;
  final List<bool> recent20;

  const FieldEloState({
    this.rating = 1150.0,
    this.answerCount = 0,
    this.consecutiveWrong = 0,
    this.recent20 = const [],
  });

  double get rollingAccuracy {
    if (recent20.isEmpty) return 0.8;
    final hits = recent20.where((e) => e).length;
    return hits / recent20.length;
  }

  /// Maps hidden Elo rating to the 3 primary tiers (1=Easy, 2=Medium, 3=Hard).
  int get recommendedTier {
    if (rating < 1030) return 1;
    if (rating < 1320) return 2;
    return 3;
  }

  /// Maps hidden Elo rating within a tier to sub-bands 1..3 (33-34 items each).
  int get recommendedSubBand {
    final t = recommendedTier;
    if (t == 1) {
      if (rating < 880) return 1;
      if (rating < 960) return 2;
      return 3;
    } else if (t == 2) {
      if (rating < 1120) return 1;
      if (rating < 1220) return 2;
      return 3;
    } else {
      if (rating < 1410) return 1;
      if (rating < 1520) return 2;
      return 3;
    }
  }

  FieldEloState copyWith({
    double? rating,
    int? answerCount,
    int? consecutiveWrong,
    List<bool>? recent20,
  }) =>
      FieldEloState(
        rating: rating ?? this.rating,
        answerCount: answerCount ?? this.answerCount,
        consecutiveWrong: consecutiveWrong ?? this.consecutiveWrong,
        recent20: recent20 ?? this.recent20,
      );

  Map<String, dynamic> toJson() => {
        'rating': rating,
        'answerCount': answerCount,
        'consecutiveWrong': consecutiveWrong,
        'recent20': recent20,
      };

  factory FieldEloState.fromJson(Map<String, dynamic> json) => FieldEloState(
        rating: (json['rating'] as num?)?.toDouble() ?? 1150.0,
        answerCount: (json['answerCount'] as num?)?.toInt() ?? 0,
        consecutiveWrong: (json['consecutiveWrong'] as num?)?.toInt() ?? 0,
        recent20: (json['recent20'] as List<dynamic>? ?? const [])
            .map((e) => e == true)
            .toList(),
      );
}

/// Analytics record for detecting confusing or miscalibrated items (Section 6.5).
class ItemHealthStats {
  final int attempts;
  final int correctCount;
  final double expectedSum;
  final int reportCount;

  const ItemHealthStats({
    this.attempts = 0,
    this.correctCount = 0,
    this.expectedSum = 0.0,
    this.reportCount = 0,
  });

  double get observedRate => attempts == 0 ? 0.0 : correctCount / attempts;
  double get expectedRate => attempts == 0 ? 0.8 : expectedSum / attempts;

  /// Flag after >= 200 attempts if actual success is > 15 percentage points below expected,
  /// or if user report rate is elevated.
  bool get needsReview =>
      (attempts >= 200 && (expectedRate - observedRate) > 0.15) ||
      reportCount >= 3;

  ItemHealthStats record({
    required bool isCorrect,
    required double expectedP,
  }) =>
      ItemHealthStats(
        attempts: attempts + 1,
        correctCount: correctCount + (isCorrect ? 1 : 0),
        expectedSum: expectedSum + expectedP,
        reportCount: reportCount,
      );

  ItemHealthStats markReported() => ItemHealthStats(
        attempts: attempts,
        correctCount: correctCount,
        expectedSum: expectedSum,
        reportCount: reportCount + 1,
      );

  Map<String, dynamic> toJson() => {
        'attempts': attempts,
        'correctCount': correctCount,
        'expectedSum': expectedSum,
        'reportCount': reportCount,
      };

  factory ItemHealthStats.fromJson(Map<String, dynamic> json) => ItemHealthStats(
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
        correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
        expectedSum: (json['expectedSum'] as num?)?.toDouble() ?? 0.0,
        reportCount: (json['reportCount'] as num?)?.toInt() ?? 0,
      );
}

/// KnowIQ? v3.0 Adaptive Elo Engine (Section 6.4 & 6.6).
abstract final class EloEngine {
  /// Base logistic curve: P = 1 / (1 + 10^((itemRating - userRating) / 400)).
  static double rawProbability({
    required double userRating,
    required double itemRating,
  }) {
    final exp = ((itemRating - userRating) / 400.0).clamp(-10.0, 10.0);
    return 1.0 / (1.0 + math.pow(10.0, exp));
  }

  /// Guess-corrected expected success probability:
  /// For 4-option items: P_shown = 0.25 + 0.75 * P.
  /// For open-answer items: P_shown = P.
  static double expectedSuccess({
    required double userRating,
    required double itemRating,
    bool isFourOption = true,
  }) {
    final p = rawProbability(userRating: userRating, itemRating: itemRating);
    if (!isFourOption) return p;
    return 0.25 + 0.75 * p;
  }

  /// Ideal item Elo targeting ~80% success (~176 below for 4-option, ~241 below for open-answer).
  static double targetItemRating({
    required double userRating,
    bool isFourOption = true,
    int consecutiveWrong = 0,
    double? rollingAccuracy,
    int recentCount = 0,
  }) {
    var offset = isFourOption ? -176.0 : -241.0;
    if (consecutiveWrong >= 2) {
      offset -= 90.0; // Safety net: drop difficulty immediately
    } else if (recentCount >= 8 && (rollingAccuracy ?? 0.8) < 0.70) {
      offset -= 70.0; // Below 70% guard
    } else if (recentCount >= 8 && (rollingAccuracy ?? 0.8) > 0.85) {
      offset += 65.0; // Above 85% raise one step
    }
    return (userRating + offset).clamp(750.0, 1700.0);
  }

  /// Updates user Elo rating after an observed answer.
  /// Uses larger K=40 for the first 30 answers (fast calibration) and K=20 afterwards.
  static FieldEloState updateAfterAnswer({
    required FieldEloState current,
    required double itemRating,
    required bool isCorrect,
    bool isFourOption = true,
    int? responseMs,
    bool isSpeedField = false,
  }) {
    final expected = expectedSuccess(
      userRating: current.rating,
      itemRating: itemRating,
      isFourOption: isFourOption,
    );
    var actual = isCorrect ? 1.0 : 0.0;

    // Processing speed factors response-time bands alongside correctness (Section 6.4).
    if (isSpeedField && isCorrect && responseMs != null) {
      if (responseMs <= 5000) {
        actual = 1.0;
      } else if (responseMs <= 12000) {
        actual = 0.88;
      } else {
        actual = 0.72;
      }
    }

    final k = current.answerCount < 30 ? 40.0 : 20.0;
    final nextRating =
        (current.rating + k * (actual - expected)).clamp(700.0, 1800.0);
    final nextWindow = [...current.recent20, isCorrect];
    final trimmed = nextWindow.length > 20
        ? nextWindow.sublist(nextWindow.length - 20)
        : nextWindow;

    return FieldEloState(
      rating: nextRating,
      answerCount: current.answerCount + 1,
      consecutiveWrong: isCorrect ? 0 : current.consecutiveWrong + 1,
      recent20: trimmed,
    );
  }

  /// Whether the user should be shown a gentle worked example before continuing (Section 6.6).
  static bool shouldShowWorkedExample(FieldEloState state) =>
      state.recent20.length >= 10 && state.rollingAccuracy < 0.70;

  /// Picks the item from [candidates] closest to the target Elo for ~80% success.
  static QuestionItem pickBestMatch({
    required List<QuestionItem> candidates,
    required FieldEloState userState,
  }) {
    final target = targetItemRating(
      userRating: userState.rating,
      consecutiveWrong: userState.consecutiveWrong,
      rollingAccuracy: userState.rollingAccuracy,
      recentCount: userState.recent20.length,
    );
    var best = candidates.first;
    var bestDiff = (best.eloRating - target).abs();
    for (final q in candidates.skip(1)) {
      final qTarget = targetItemRating(
        userRating: userState.rating,
        isFourOption: !q.isOpenAnswer,
        consecutiveWrong: userState.consecutiveWrong,
        rollingAccuracy: userState.rollingAccuracy,
        recentCount: userState.recent20.length,
      );
      final diff = (q.eloRating - qTarget).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = q;
      }
    }
    return best;
  }
}
