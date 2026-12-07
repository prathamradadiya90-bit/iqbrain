/// Deterministic age-band and ad-policy guard implementing KnowIQ? v3.0
/// (Sections 4, 15.1, 15.2, 17):
/// - Unknown age is treated as a child.
/// - Child-safe contextual ads for all age groups (when non-Plus), with
///   Parent Gate & 2/day extra-try cap for under-13, and 5/day for 13+.
/// - Post-session ad break capped at 1 every 2 sessions and 3 per day.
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

/// Six v3.0 age-adaptive UX modes (Section 4).
enum AgeTier {
  little(
    range: '3–6',
    title: 'Little (3–6)',
    titleHi: 'नन्हे (3–6)',
    guidance: 'Parent setup · Voice & pictures · 4–6 questions · Stars only',
    defaultAge: 5,
    sessionLength: 5,
    fontScale: 1.18,
    minTouch: 64.0,
    untimedDefault: true,
    parentAssisted: true,
    showIqEstimate: false,
  ),
  junior(
    range: '7–9',
    title: 'Junior (7–9)',
    titleHi: 'जूनियर (7–9)',
    guidance: 'Short words · Voice help · 6–8 questions · Parent controls',
    defaultAge: 8,
    sessionLength: 7,
    fontScale: 1.12,
    minTouch: 58.0,
    untimedDefault: true,
    parentAssisted: true,
    showIqEstimate: false,
  ),
  explorer(
    range: '10–12',
    title: 'Explorer (10–12)',
    titleHi: 'एक्सप्लोरर (10–12)',
    guidance: '10 questions · Gentle pace · Parent controls · No public rank',
    defaultAge: 11,
    sessionLength: 10,
    fontScale: 1.05,
    minTouch: 52.0,
    untimedDefault: true,
    parentAssisted: true,
    showIqEstimate: false,
  ),
  teen(
    range: '13–17',
    title: 'Teen (13–17)',
    titleHi: 'किशोर (13–17)',
    guidance: 'Full tasks · Invite-only friends · Contextual ads only',
    defaultAge: 15,
    sessionLength: 10,
    fontScale: 1.0,
    minTouch: 48.0,
    untimedDefault: false,
    parentAssisted: false,
    showIqEstimate: false,
  ),
  adult(
    range: '18–49',
    title: 'Adult (18–49)',
    titleHi: 'वयस्क (18–49)',
    guidance: 'Full app · Optional leagues · Share cards · Contextual ads',
    defaultAge: 28,
    sessionLength: 10,
    fontScale: 1.0,
    minTouch: 48.0,
    untimedDefault: false,
    parentAssisted: false,
    showIqEstimate: true,
  ),
  comfort50Plus(
    range: '50+',
    title: '50+ Comfort',
    titleHi: '50+ आरामदायक',
    guidance: 'Larger text · Calmer motion · Extra time · Clear contrast',
    defaultAge: 58,
    sessionLength: 10,
    fontScale: 1.18,
    minTouch: 60.0,
    untimedDefault: true,
    parentAssisted: false,
    showIqEstimate: true,
  );

  final String range;
  final String title;
  final String titleHi;
  final String guidance;
  final int defaultAge;
  final int sessionLength;
  final double fontScale;
  final double minTouch;
  final bool untimedDefault;
  final bool parentAssisted;
  final bool showIqEstimate;

  const AgeTier({
    required this.range,
    required this.title,
    required this.titleHi,
    required this.guidance,
    required this.defaultAge,
    required this.sessionLength,
    required this.fontScale,
    required this.minTouch,
    required this.untimedDefault,
    required this.parentAssisted,
    required this.showIqEstimate,
  });

  String localizedTitle(String lang) => lang == 'hi' ? titleHi : title;

  String localizedPreview(String lang) => lang == 'hi'
      ? '${localizedTitle(lang)} ($range): $sessionLength प्रश्न प्रति सत्र'
      : '${localizedTitle(lang)} ($range): $guidance';

  /// Unknown age is strictly treated as a child (Explorer under-13) per Section 4.
  static AgeTier fromAge(int? age) {
    if (age == null || age <= 0) return AgeTier.explorer;
    if (age <= 6) return AgeTier.little;
    if (age <= 9) return AgeTier.junior;
    if (age <= 12) return AgeTier.explorer;
    if (age <= 17) return AgeTier.teen;
    if (age <= 49) return AgeTier.adult;
    return AgeTier.comfort50Plus;
  }
}

class TryEconomyState {
  static const int maxHearts = 5;
  static const int heartRegenHours = 5;
  static const int completionsPerBonusHeart = 5;
  static const int maxTestsPer24Hours = 3;

  // Legacy aliases retained so existing UI/tests continue to compile smoothly.
  static const int freeTriesPerDay = maxTestsPer24Hours;
  static const int maxRewardedExtra13Plus = 5;
  static const int maxRewardedExtraUnder13 = 2;
  static const int maxAdBreaksPerDay = 3;
  static const int premiumHeartsPerDay = maxHearts;

  final int freeTriesUsedToday;
  final int rewardedTriesGrantedToday;
  final int rewardedTriesUsedToday;
  final int heartsUsedToday;
  final int sessionsToday;
  final int adBreaksShownToday;
  final bool isPremium;

  /// Current active heart balance (starts at 5, -1 per mistake, +1 every 5h & +1 per 5 tasks).
  final int? _heartsRemaining;
  final String? lastHeartRegenAtIso;

  /// Rolling 24-hour test completion timestamps enforcing strict max 3 tests / 24h.
  final List<String> testTimestampsIso;

  const TryEconomyState({
    this.freeTriesUsedToday = 0,
    this.rewardedTriesGrantedToday = 0,
    this.rewardedTriesUsedToday = 0,
    this.heartsUsedToday = 0,
    this.sessionsToday = 0,
    this.adBreaksShownToday = 0,
    this.isPremium = false,
    int? heartsRemaining,
    this.lastHeartRegenAtIso,
    this.testTimestampsIso = const [],
  }) : _heartsRemaining = heartsRemaining;

  int get heartsRemaining =>
      (_heartsRemaining ?? (maxHearts - heartsUsedToday)).clamp(0, maxHearts);

  int testsUsedIn24Hours([DateTime? nowOverride]) {
    if (testTimestampsIso.isEmpty) {
      return freeTriesUsedToday.clamp(0, maxTestsPer24Hours);
    }
    final now = nowOverride ?? DateTime.now();
    var count = 0;
    for (final raw in testTimestampsIso) {
      final dt = DateTime.tryParse(raw);
      if (dt != null && now.difference(dt).inSeconds < 24 * 3600) {
        count++;
      }
    }
    return count;
  }

  int testsRemainingIn24Hours([DateTime? nowOverride]) =>
      (maxTestsPer24Hours - testsUsedIn24Hours(nowOverride))
          .clamp(0, maxTestsPer24Hours);

  int get freeRemaining => testsRemainingIn24Hours();

  int get rewardedRemaining =>
      (rewardedTriesGrantedToday - rewardedTriesUsedToday).clamp(0, 10);

  int get totalRemaining => testsRemainingIn24Hours();

  bool get canStartSession =>
      testsRemainingIn24Hours() > 0 && heartsRemaining > 0;

  Duration? timeUntilNextHeart([DateTime? nowOverride]) {
    if (heartsRemaining >= maxHearts) return null;
    final now = nowOverride ?? DateTime.now();
    final anchor = lastHeartRegenAtIso == null
        ? now
        : (DateTime.tryParse(lastHeartRegenAtIso!) ?? now);
    final elapsed = now.difference(anchor);
    const interval = Duration(hours: heartRegenHours);
    final rem = interval - Duration(seconds: elapsed.inSeconds % interval.inSeconds);
    return rem.isNegative ? interval : rem;
  }

  Duration? timeUntilNextTestSlot([DateTime? nowOverride]) {
    if (testsRemainingIn24Hours(nowOverride) > 0) return null;
    final now = nowOverride ?? DateTime.now();
    DateTime? oldestValid;
    for (final raw in testTimestampsIso) {
      final dt = DateTime.tryParse(raw);
      if (dt != null && now.difference(dt).inSeconds < 24 * 3600) {
        if (oldestValid == null || dt.isBefore(oldestValid)) {
          oldestValid = dt;
        }
      }
    }
    if (oldestValid == null) return const Duration(hours: 24);
    final unlockAt = oldestValid.add(const Duration(hours: 24));
    final diff = unlockAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  TryEconomyState withRegeneratedHearts(DateTime now) {
    if (heartsRemaining >= maxHearts) {
      return TryEconomyState(
        freeTriesUsedToday: testsUsedIn24Hours(now),
        rewardedTriesGrantedToday: rewardedTriesGrantedToday,
        rewardedTriesUsedToday: rewardedTriesUsedToday,
        heartsUsedToday: 0,
        sessionsToday: sessionsToday,
        adBreaksShownToday: adBreaksShownToday,
        isPremium: isPremium,
        heartsRemaining: maxHearts,
        lastHeartRegenAtIso: null,
        testTimestampsIso: _prunedTimestamps(now),
      );
    }
    if (lastHeartRegenAtIso == null) return this;
    final anchor = DateTime.tryParse(lastHeartRegenAtIso!);
    if (anchor == null) return this;
    final hoursElapsed = now.difference(anchor).inHours;
    final gained = hoursElapsed ~/ heartRegenHours;
    if (gained <= 0) return this;
    final nextHearts = (heartsRemaining + gained).clamp(0, maxHearts);
    final nextAnchor = nextHearts >= maxHearts
        ? null
        : anchor
            .add(Duration(hours: gained * heartRegenHours))
            .toIso8601String();
    return TryEconomyState(
      freeTriesUsedToday: testsUsedIn24Hours(now),
      rewardedTriesGrantedToday: rewardedTriesGrantedToday,
      rewardedTriesUsedToday: rewardedTriesUsedToday,
      heartsUsedToday: maxHearts - nextHearts,
      sessionsToday: sessionsToday,
      adBreaksShownToday: adBreaksShownToday,
      isPremium: isPremium,
      heartsRemaining: nextHearts,
      lastHeartRegenAtIso: nextAnchor,
      testTimestampsIso: _prunedTimestamps(now),
    );
  }

  List<String> _prunedTimestamps(DateTime now) {
    final out = <String>[];
    for (final raw in testTimestampsIso) {
      final dt = DateTime.tryParse(raw);
      if (dt != null && now.difference(dt).inSeconds < 24 * 3600) {
        out.add(raw);
      }
    }
    return out;
  }

  TryEconomyState copyWith({
    int? freeTriesUsedToday,
    int? rewardedTriesGrantedToday,
    int? rewardedTriesUsedToday,
    int? heartsUsedToday,
    int? sessionsToday,
    int? adBreaksShownToday,
    bool? isPremium,
    int? heartsRemaining,
    String? lastHeartRegenAtIso,
    bool clearHeartAnchor = false,
    List<String>? testTimestampsIso,
  }) {
    final nextHearts = (heartsRemaining ?? this.heartsRemaining).clamp(0, maxHearts);
    return TryEconomyState(
      freeTriesUsedToday: freeTriesUsedToday ?? this.freeTriesUsedToday,
      rewardedTriesGrantedToday:
          rewardedTriesGrantedToday ?? this.rewardedTriesGrantedToday,
      rewardedTriesUsedToday:
          rewardedTriesUsedToday ?? this.rewardedTriesUsedToday,
      heartsUsedToday: heartsUsedToday ?? (maxHearts - nextHearts),
      sessionsToday: sessionsToday ?? this.sessionsToday,
      adBreaksShownToday: adBreaksShownToday ?? this.adBreaksShownToday,
      isPremium: isPremium ?? this.isPremium,
      heartsRemaining: nextHearts,
      lastHeartRegenAtIso:
          clearHeartAnchor ? null : (lastHeartRegenAtIso ?? this.lastHeartRegenAtIso),
      testTimestampsIso: testTimestampsIso ?? this.testTimestampsIso,
    );
  }

  int maxExtraTriesFor(AgeBand band) => band.isChildOrUnknown
      ? maxRewardedExtraUnder13
      : maxRewardedExtra13Plus;

  /// Rewarded ads refill hearts (+1 heart) without bypassing the strict 3-test/24h limit.
  bool canEarnAnotherRewardedTry([AgeBand band = AgeBand.adult18Plus]) =>
      !isPremium &&
      heartsRemaining < maxHearts &&
      rewardedTriesGrantedToday < maxExtraTriesFor(band);
}

abstract final class AdPolicyGuard {
  /// Section 15.2: Child-safe contextual ads are supported for all non-Plus ages.
  static bool canInitializeAdSdk(AgeBand band, {required bool isPremium}) =>
      !isPremium;

  /// Every non-Plus age group may opt into rewarded extra tries within age caps
  /// (2/day behind Parent Gate for under-13/unknown; 5/day for 13+).
  static bool canOfferRewardedAd({
    required AgeBand band,
    required TryEconomyState economy,
  }) =>
      !economy.isPremium && economy.canEarnAnotherRewardedTry(band);

  /// Under-13 and unknown ages require passing the Parent Gate before any ad link
  /// or rewarded extra-try ad (Section 15.2).
  static bool requiresParentGateForAd(AgeBand band) => band.isChildOrUnknown;

  /// Ad break strictly after session summary (never during questions or before first result),
  /// capped at 1 every 2 sessions and max 3 per day (Section 15.2).
  static bool canShowAdBreakAfterSession({
    required AgeBand band,
    required TryEconomyState economy,
    required bool isFirstSessionEver,
  }) {
    if (economy.isPremium || isFirstSessionEver) return false;
    if (economy.adBreaksShownToday >= TryEconomyState.maxAdBreaksPerDay) {
      return false;
    }
    if (economy.sessionsToday <= 0) return false;
    return economy.sessionsToday % 2 == 0;
  }

  /// Non-game banner only outside active question flow and never for Plus.
  static bool canShowNonGameBanner({
    required AgeBand band,
    required bool isPremium,
    required bool isInsideQuestionFlow,
  }) =>
      !isInsideQuestionFlow && !isPremium;

  /// Only 18+ with explicit consent can opt into personalised ads; under-18 strictly contextual.
  static bool canUsePersonalisedAds(AgeBand band, {required bool hasConsent}) =>
      !band.isMinor && !band.isChildOrUnknown && hasConsent;

  /// Social sharing & friend streaks blocked for under-13 and unknown ages (Section 4 & 12.3).
  static bool canAccessSocialFeatures(AgeBand band) => !band.isChildOrUnknown;

  /// Minors require parental gate/consent for account, purchases, and child ad links.
  static bool requiresParentalGate(AgeBand band) => band.isMinor;
}
