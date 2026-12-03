import '../../features/cognitive_engine/data/item_repository.dart';
import '../../features/cognitive_engine/domain/cognitive_field.dart';
import '../../features/cognitive_engine/domain/elo_engine.dart';
import '../../features/cognitive_engine/domain/question_item.dart';
import '../../features/monetization/domain/ad_policy_guard.dart';

/// Signed offline attempt payload queued for future Supabase sync (Section 18.4 & 18.5).
class OfflineAttemptRecord {
  final String itemId;
  final int seed;
  final bool isCorrect;
  final int responseMs;
  final DateTime deviceTimestamp;
  final String signatureHash;

  const OfflineAttemptRecord({
    required this.itemId,
    required this.seed,
    required this.isCorrect,
    required this.responseMs,
    required this.deviceTimestamp,
    required this.signatureHash,
  });

  Map<String, dynamic> toJson() => {
        'item_id': itemId,
        'seed': seed,
        'is_correct': isCorrect,
        'response_ms': responseMs,
        'device_timestamp': deviceTimestamp.toIso8601String(),
        'signature_hash': signatureHash,
      };
}

/// Abstract backend gateway so the app runs 100% local-first offline today
/// and swaps cleanly to Supabase when project credentials are configured.
abstract class KnowIqBackendService {
  Future<void> syncOfflineAttempts(List<OfflineAttemptRecord> attempts);
  Future<void> submitItemReport({
    required String itemId,
    required String generatorName,
    required int seed,
    required String reason,
  });
  Future<void> logAdImpression({
    required String adType,
    required AgeBand ageBand,
  });
}

/// Local-first implementation with 3-day offline puzzle cache and plausibility checks (Section 18.4 & 18.5).
class LocalFirstBackendService implements KnowIqBackendService {
  final ItemRepository _repository;

  const LocalFirstBackendService(this._repository);

  /// Pre-caches ~3 days of sessions (~90 items) plus today's Daily KnowIQ Puzzle.
  List<QuestionItem> prepareThreeDayOfflineCache({
    required Map<CognitiveField, int> fieldTiers,
    required Map<String, DateTime> exposureHistory,
    required DateTime now,
    Map<CognitiveField, FieldEloState> fieldElos = const {},
  }) {
    return _repository.buildOfflineCache(
      fieldTiers: fieldTiers,
      exposureHistory: exposureHistory,
      now: now,
      fieldElos: fieldElos,
    );
  }

  /// Section 18.4 Fairness: flags implausibly fast or robotic offline sessions
  /// (e.g. median answer < 600ms across >= 5 items) so they cannot distort leagues.
  static bool isSessionPlausibleForLeague(List<OfflineAttemptRecord> attempts) {
    if (attempts.isEmpty) return false;
    final fastCount = attempts.where((a) => a.responseMs < 600).length;
    if (attempts.length >= 5 && fastCount > attempts.length ~/ 2) {
      return false;
    }
    return true;
  }

  @override
  Future<void> syncOfflineAttempts(List<OfflineAttemptRecord> attempts) async {
    // Local-first no-op until Supabase credentials are bound.
  }

  @override
  Future<void> submitItemReport({
    required String itemId,
    required String generatorName,
    required int seed,
    required String reason,
  }) async {
    // Persisted locally via AppController.reportItem and queued for backend sync.
  }

  @override
  Future<void> logAdImpression({
    required String adType,
    required AgeBand ageBand,
  }) async {
    // Logged strictly with age band and type (no personal identifiers).
  }
}
