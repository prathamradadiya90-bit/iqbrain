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

/// Seven granular age-adaptive UX profiles preserving one cohesive KnowIQ? brand.
enum AgeTier {
  preschool(
    range: '3–4',
    title: 'Preschool',
    guidance: 'Parent-assisted · Audio-first · Extra-large targets',
    defaultAge: 4,
    fontScale: 1.18,
    minTouch: 64.0,
    untimedDefault: true,
    parentAssisted: true,
  ),
  earlyLearner(
    range: '5–7',
    title: 'Early Learners',
    guidance: 'Simple reading · Large buttons · Gentle pace',
    defaultAge: 6,
    fontScale: 1.12,
    minTouch: 58.0,
    untimedDefault: true,
    parentAssisted: true,
  ),
  child(
    range: '8–12',
    title: 'Children',
    guidance: 'Parent-managed · Private by default · No ads',
    defaultAge: 10,
    fontScale: 1.05,
    minTouch: 52.0,
    untimedDefault: true,
    parentAssisted: true,
  ),
  teen(
    range: '13–17',
    title: 'Teenagers',
    guidance: 'Modern pace · Personal milestones · Safeguarded sharing',
    defaultAge: 15,
    fontScale: 1.0,
    minTouch: 48.0,
    untimedDefault: false,
    parentAssisted: false,
  ),
  youngAdult(
    range: '18–35',
    title: 'Young Adults',
    guidance: 'Full skill analytics · Optional challenge timer',
    defaultAge: 25,
    fontScale: 1.0,
    minTouch: 48.0,
    untimedDefault: false,
    parentAssisted: false,
  ),
  adult(
    range: '36–60',
    title: 'Adults',
    guidance: 'Detailed insights · Personal goals · Flexible pacing',
    defaultAge: 42,
    fontScale: 1.03,
    minTouch: 50.0,
    untimedDefault: false,
    parentAssisted: false,
  ),
  olderAdult(
    range: '60+',
    title: 'Older Adults',
    guidance: 'Larger text · High clarity · Comfortable untimed pace',
    defaultAge: 65,
    fontScale: 1.18,
    minTouch: 60.0,
    untimedDefault: true,
    parentAssisted: false,
  );

  final String range;
  final String title;
  final String guidance;
  final int defaultAge;
  final double fontScale;
  final double minTouch;
  final bool untimedDefault;
  final bool parentAssisted;

  const AgeTier({
    required this.range,
    required this.title,
    required this.guidance,
    required this.defaultAge,
    required this.fontScale,
    required this.minTouch,
    required this.untimedDefault,
    required this.parentAssisted,
  });

  static AgeTier fromAge(int? age) {
    if (age == null || age <= 0) return AgeTier.youngAdult;
    if (age <= 4) return AgeTier.preschool;
    if (age <= 7) return AgeTier.earlyLearner;
    if (age <= 12) return AgeTier.child;
    if (age <= 17) return AgeTier.teen;
    if (age <= 35) return AgeTier.youngAdult;
    if (age <= 60) return AgeTier.adult;
    return AgeTier.olderAdult;
  }
}

class TryEconomyState {
  static const int freeTriesPerDay = 3;
  static const int maxRewardedExtraPerDay = 5;
  static const int premiumHeartsPerDay = 5;

  final int freeTriesUsedToday;
  final int rewardedTriesGrantedToday;
  final int rewardedTriesUsedToday;
  final int heartsUsedToday;
  final bool isPremium;

  const TryEconomyState({
    this.freeTriesUsedToday = 0,
    this.rewardedTriesGrantedToday = 0,
    this.rewardedTriesUsedToday = 0,
    this.heartsUsedToday = 0,
    this.isPremium = false,
  });

  int get freeRemaining =>
      (freeTriesPerDay - freeTriesUsedToday).clamp(0, freeTriesPerDay);

  int get rewardedRemaining =>
      (rewardedTriesGrantedToday - rewardedTriesUsedToday).clamp(0, 10);

  int get heartsRemaining => isPremium
      ? (premiumHeartsPerDay - heartsUsedToday).clamp(0, premiumHeartsPerDay)
      : 0;

  int get totalRemaining =>
      freeRemaining + (isPremium ? heartsRemaining : rewardedRemaining);

  bool get canStartSession => totalRemaining > 0;

  bool get canEarnAnotherRewardedTry =>
      !isPremium && rewardedTriesGrantedToday < maxRewardedExtraPerDay;
}

abstract final class AdPolicyGuard {
  /// Under-13 and unknown age NEVER initialize ad SDKs.
  static bool canInitializeAdSdk(AgeBand band, {required bool isPremium}) =>
      !isPremium && !band.isChildOrUnknown;

  /// Rewarded ads restricted strictly to 18+ non-premium users within daily cap.
  static bool canOfferRewardedAd({
    required AgeBand band,
    required TryEconomyState economy,
  }) =>
      !band.isMinor &&
      !band.isChildOrUnknown &&
      !economy.isPremium &&
      economy.canEarnAnotherRewardedTry;

  /// Adaptive banners only outside active question flow and never for U13/unknown/premium.
  static bool canShowNonGameBanner({
    required AgeBand band,
    required bool isPremium,
    required bool isInsideQuestionFlow,
  }) =>
      !isInsideQuestionFlow && !isPremium && !band.isChildOrUnknown;

  /// Social sharing blocked for under-13 and unknown ages; parent-managed/safeguarded otherwise.
  static bool canAccessSocialFeatures(AgeBand band) =>
      !band.isChildOrUnknown;

  /// Minors require parental consent/gate for account, purchases, and social changes.
  static bool requiresParentalGate(AgeBand band) => band.isMinor;
}
