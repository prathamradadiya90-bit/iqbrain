import 'dart:math' as math;

/// Pure-Dart 2-Parameter Logistic (2PL) Item Response Theory engine
/// with Bayesian EAP estimation and Wilson (2019) 63–90% (85% peak) calibration.
class IrtEstimate {
  final double thetaHat;
  final double standardError;
  final int attemptCount;

  const IrtEstimate({
    required this.thetaHat,
    required this.standardError,
    required this.attemptCount,
  });

  static const IrtEstimate initial = IrtEstimate(
    thetaHat: 0.0,
    standardError: 0.85,
    attemptCount: 0,
  );

  /// Calibrated Practice Index on mean 100, SD 15 scale (clamped 55..145).
  int get practiceIndex => (100 + 15 * thetaHat).round().clamp(55, 145);

  /// 95% confidence interval half-width in practice index points.
  int get margin95 => (1.96 * 15 * standardError).round().clamp(4, 24);

  int get rangeLow => (practiceIndex - margin95).clamp(55, 145);
  int get rangeHigh => (practiceIndex + margin95).clamp(55, 145);

  /// Normalizes theta in [-2.5, +2.5] to [0.0, 1.0] for mastery bars.
  double get normalizedProgress => ((thetaHat + 2.5) / 5.0).clamp(0.08, 1.0);

  /// Honest non-clinical launch label (Section 6.2 & 8): never an uncalibrated IQ number.
  String get betaStageLabel {
    if (attemptCount == 0) return 'Ready to check';
    if (thetaHat >= 0.9) return 'Strong start';
    if (thetaHat >= 0.1) return 'Steady momentum';
    if (thetaHat >= -0.6) return 'Building base';
    return 'Room to grow';
  }
}

class ObservedResponse {
  final double irtA;
  final double irtB;
  final bool isCorrect;

  const ObservedResponse({
    required this.irtA,
    required this.irtB,
    required this.isCorrect,
  });
}

abstract final class IrtEngine {
  static const int _gridPoints = 61; // -3.0 .. +3.0 step 0.1
  static const double _thetaMin = -3.0;
  static const double _step = 0.1;

  /// 2PL probability P(correct | theta, a, b).
  static double probability2PL({
    required double theta,
    required double a,
    required double b,
  }) {
    final exponent = (-a * (theta - b)).clamp(-30.0, 30.0);
    return 1.0 / (1.0 + math.exp(exponent));
  }

  /// Bayesian Expected A Posteriori (EAP) estimate over discrete normal prior N(0, 1).
  static IrtEstimate estimateEap(List<ObservedResponse> responses) {
    if (responses.isEmpty) return IrtEstimate.initial;

    final logWeights = List<double>.filled(_gridPoints, 0.0);
    var maxLog = double.negativeInfinity;

    for (var k = 0; k < _gridPoints; k++) {
      final theta = _thetaMin + k * _step;
      // Standard normal log-prior
      var logP = -0.5 * theta * theta;
      for (final r in responses) {
        final p = probability2PL(theta: theta, a: r.irtA, b: r.irtB)
            .clamp(1e-6, 1.0 - 1e-6);
        logP += r.isCorrect ? math.log(p) : math.log(1.0 - p);
      }
      logWeights[k] = logP;
      if (logP > maxLog) maxLog = logP;
    }

    var sumW = 0.0;
    final weights = List<double>.filled(_gridPoints, 0.0);
    for (var k = 0; k < _gridPoints; k++) {
      final w = math.exp(logWeights[k] - maxLog);
      weights[k] = w;
      sumW += w;
    }

    var mean = 0.0;
    for (var k = 0; k < _gridPoints; k++) {
      final theta = _thetaMin + k * _step;
      mean += theta * (weights[k] / sumW);
    }

    var variance = 0.0;
    for (var k = 0; k < _gridPoints; k++) {
      final theta = _thetaMin + k * _step;
      final diff = theta - mean;
      variance += diff * diff * (weights[k] / sumW);
    }

    return IrtEstimate(
      thetaHat: mean.clamp(-2.8, 2.8),
      standardError: math.sqrt(variance).clamp(0.18, 1.0),
      attemptCount: responses.length,
    );
  }

  /// Wilson et al. (2019) ~85% sweet spot adaptive target inside 63–90% band.
  /// Computes next desired difficulty tier (1=Easy, 2=Medium, 3=Hard) from rolling accuracy.
  static int nextAdaptiveTier({
    required int currentTier,
    required List<bool> recentWindow,
    required int consecutiveWrong,
  }) {
    var tier = currentTier.clamp(1, 3);
    if (consecutiveWrong >= 2) {
      return (tier - 1).clamp(1, 3);
    }
    if (recentWindow.length < 4) return tier;

    final accuracy =
        recentWindow.where((ok) => ok).length / recentWindow.length;
    if (accuracy > 0.85) {
      return (tier + 1).clamp(1, 3);
    }
    if (accuracy < 0.70) {
      return (tier - 1).clamp(1, 3);
    }
    return tier;
  }
}
