/// Strict deterministic policy guard preventing Google Play Families,
/// Apple 1.3/5.1.4, COPPA 2026, DPDP 2025, and AdMob policy violations.
enum AgeBand {
  unknown(label: 'Not set', isMinor: true, isChildOrUnknown: true),
  childUnder13(label: 'Under 13', isMinor: true, isChildOrUnknown: true),
  teen13To17(label: '13 – 17', isMinor: true, isChildOrUnknown: false),
  adult18Plus(label: '18 – 49', isMinor: false, isChildOrUnknown: false),
  adult50Plus(label: '50+ Comfort', isMinor: false, isChildOrUnknown: false);

  final String label;
  final bool isMinor;
  final bool isChildOrUnknown;

  const AgeBand({
    required this.label,
    required this.isMinor,
    required this.isChildOrUnknown,
  });

  static AgeBand fromAge(int? age) {
    if (age == null || age <= 0) return AgeBand.unknown;
    if (age < 13) return AgeBand.childUnder13;
    if (age < 18) return AgeBand.teen13To17;
    if (age >= 50) return AgeBand.adult50Plus;
    return AgeBand.adult18Plus;
  }
}

class TryEconomyState {
  static const int freeTriesPerDay = 3;
  static const int maxRewardedExtraPerDay = 5;

  final int freeTriesUsedToday;
  final int rewardedTriesGrantedToday;
  final int rewardedTriesUsedToday;
  final bool isPremium;

  const TryEconomyState({
    this.freeTriesUsedToday = 0,
    this.rewardedTriesGrantedToday = 0,
    this.rewardedTriesUsedToday = 0,
    this.isPremium = false,
  });

  int get freeRemaining =>
      (freeTriesPerDay - freeTriesUsedToday).clamp(0, freeTriesPerDay);

  int get rewardedRemaining =>
      (rewardedTriesGrantedToday - rewardedTriesUsedToday).clamp(0, 10);

  int get totalRemaining =>
      isPremium ? 999 : freeRemaining + rewardedRemaining;

  bool get canStartSession => isPremium || totalRemaining > 0;

  bool get canEarnAnotherRewardedTry =>
      !isPremium && rewardedTriesGrantedToday < maxRewardedExtraPerDay;
}

abstract final class AdPolicyGuard {
  /// Child or unknown-age users NEVER initialize ad tracking or see ads.
  static bool canInitializeAdSdk(AgeBand band, {required bool isPremium}) =>
      !isPremium && !band.isChildOrUnknown;

  /// Only non-premium 18+ adults see opt-in Rewarded Ads.
  static bool canOfferRewardedAd({
    required AgeBand band,
    required TryEconomyState economy,
  }) =>
      !economy.isPremium &&
      !band.isMinor &&
      economy.canEarnAnotherRewardedTry;

  /// Only non-premium 18+ adults may see safe-spaced Adaptive Banners on non-game tabs.
  static bool canShowNonGameBanner({
    required AgeBand band,
    required bool isPremium,
    required bool isInsideQuestionFlow,
  }) =>
      !isInsideQuestionFlow && !isPremium && !band.isMinor;

  static bool canAccessSocialFeatures(AgeBand band) => !band.isChildOrUnknown;

  static bool requiresParentalGate(AgeBand band) => band.isMinor;
}
