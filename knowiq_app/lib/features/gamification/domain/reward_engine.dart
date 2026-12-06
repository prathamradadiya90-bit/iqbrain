import '../../cognitive_engine/domain/cognitive_field.dart';

/// Centralized internal events driving quest progress, mastery tracking,
/// and idempotent reward distribution.
enum EngagementEventType {
  taskCompleted,
  questionAnswered,
  puzzleCompleted,
  accuracyTargetReached,
  bonusTaskCompleted,
  revisionCompleted,
  soundChallengeCompleted,
  duelCompleted,
  xpEarned,
}

class EngagementEvent {
  final String eventId;
  final EngagementEventType type;
  final int value;
  final CognitiveField? field;
  final String? puzzleFamily;
  final int? chapterIndex;
  final DateTime timestamp;

  const EngagementEvent({
    required this.eventId,
    required this.type,
    this.value = 1,
    this.field,
    this.puzzleFamily,
    this.chapterIndex,
    required this.timestamp,
  });
}

/// Authoritative reward transaction entry emitted by the single RewardEngine.
class RewardTransaction {
  final String txId;
  final String source;
  final int xp;
  final int hearts;
  final int freezes;
  final int hintTokens;
  final String? cosmeticId;
  final DateTime timestamp;

  const RewardTransaction({
    required this.txId,
    required this.source,
    this.xp = 0,
    this.hearts = 0,
    this.freezes = 0,
    this.hintTokens = 0,
    this.cosmeticId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'txId': txId,
        'source': source,
        'xp': xp,
        'hearts': hearts,
        'freezes': freezes,
        'hintTokens': hintTokens,
        if (cosmeticId != null) 'cosmeticId': cosmeticId,
        'timestamp': timestamp.toIso8601String(),
      };

  factory RewardTransaction.fromJson(Map<String, dynamic> json) =>
      RewardTransaction(
        txId: json['txId'] as String? ?? 'tx',
        source: json['source'] as String? ?? 'system',
        xp: (json['xp'] as num?)?.toInt() ?? 0,
        hearts: (json['hearts'] as num?)?.toInt() ?? 0,
        freezes: (json['freezes'] as num?)?.toInt() ?? 0,
        hintTokens: (json['hintTokens'] as num?)?.toInt() ?? 0,
        cosmeticId: json['cosmeticId'] as String?,
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime(2026, 12, 5),
      );
}

/// Configurable reward balancing values & anti-exploit thresholds.
abstract final class RewardConfig {
  static const int chestBonusXp = 50;
  static const int chestHintTokens = 2;
  static const int maxHearts = 5;
  static const int maxStreakFreezes = 2;
  static const int maxHintTokens = 25;
  static const int maxLedgerEntries = 50;
  static const int maxProcessedEvents = 120;
}

/// Single authoritative reward & anti-clock-rollback calculator.
abstract final class RewardEngine {
  /// Clamps device time against the highest observed timestamp so rolling
  /// the OS clock backwards cannot re-trigger daily resets or double-claim chests.
  static DateTime authoritativeNow({
    required DateTime deviceNow,
    String? highestSeenIso,
  }) {
    if (highestSeenIso == null || highestSeenIso.isEmpty) return deviceNow;
    final high = DateTime.tryParse(highestSeenIso);
    if (high == null) return deviceNow;
    return deviceNow.isBefore(high) ? high : deviceNow;
  }

  /// Idempotent event check: returns true only if [eventId] was not already processed.
  static bool isNewEvent(String eventId, List<String> processedIds) {
    if (eventId.trim().isEmpty) return false;
    return !processedIds.contains(eventId);
  }

  static List<String> recordEventId(
    String eventId,
    List<String> processedIds,
  ) {
    final next = List<String>.from(processedIds)..add(eventId);
    if (next.length > RewardConfig.maxProcessedEvents) {
      return next.sublist(next.length - RewardConfig.maxProcessedEvents);
    }
    return next;
  }

  static List<RewardTransaction> appendLedger(
    RewardTransaction tx,
    List<RewardTransaction> current,
  ) {
    if (current.any((t) => t.txId == tx.txId)) return current;
    final next = [tx, ...current];
    if (next.length > RewardConfig.maxLedgerEntries) {
      return next.sublist(0, RewardConfig.maxLedgerEntries);
    }
    return next;
  }
}
