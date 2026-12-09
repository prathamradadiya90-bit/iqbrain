import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/features/monetization/domain/ad_policy_guard.dart';

void main() {
  group('KnowIQ? v3.0 AdPolicyGuard & Age Band Compliance', () {
    test('Child-safe contextual ads work for all non-Plus ages with Parent Gate for under-13',
        () {
      for (final band in [AgeBand.unknown, AgeBand.childUnder13]) {
        expect(AdPolicyGuard.canInitializeAdSdk(band, isPremium: false), isTrue);
        expect(AdPolicyGuard.requiresParentGateForAd(band), isTrue);
        expect(AdPolicyGuard.canAccessSocialFeatures(band), isFalse);

        // Under-13 capped at 2 extra heart-refill ads/day when hearts < 5
        expect(
          AdPolicyGuard.canOfferRewardedAd(
            band: band,
            economy: const TryEconomyState(
              heartsRemaining: 3,
              rewardedTriesGrantedToday: 1,
            ),
          ),
          isTrue,
        );
        expect(
          AdPolicyGuard.canOfferRewardedAd(
            band: band,
            economy: const TryEconomyState(
              heartsRemaining: 3,
              rewardedTriesGrantedToday: 2,
            ),
          ),
          isFalse,
        );
      }
    });

    test('Teen 13-17 allows contextual heart-refill ads (5/day cap), no personalised ads, and parental gate',
        () {
      expect(
        AdPolicyGuard.canOfferRewardedAd(
          band: AgeBand.teen13To17,
          economy: const TryEconomyState(
            heartsRemaining: 2,
            rewardedTriesGrantedToday: 4,
          ),
        ),
        isTrue,
      );
      expect(
        AdPolicyGuard.canUsePersonalisedAds(
          AgeBand.teen13To17,
          hasConsent: true,
        ),
        isFalse,
      );
      expect(AdPolicyGuard.requiresParentalGate(AgeBand.teen13To17), isTrue);
      expect(AdPolicyGuard.canAccessSocialFeatures(AgeBand.teen13To17), isTrue);
    });

    test('Ad break frequency capped at 1 every 2 sessions, max 3/day, never on first session or Plus',
        () {
      expect(
        AdPolicyGuard.canShowAdBreakAfterSession(
          band: AgeBand.adult18Plus,
          economy: const TryEconomyState(sessionsToday: 1),
          isFirstSessionEver: true,
        ),
        isFalse,
      );
      expect(
        AdPolicyGuard.canShowAdBreakAfterSession(
          band: AgeBand.adult18Plus,
          economy: const TryEconomyState(sessionsToday: 2, adBreaksShownToday: 0),
          isFirstSessionEver: false,
        ),
        isTrue,
      );
      expect(
        AdPolicyGuard.canShowAdBreakAfterSession(
          band: AgeBand.adult18Plus,
          economy: const TryEconomyState(sessionsToday: 6, adBreaksShownToday: 3),
          isFirstSessionEver: false,
        ),
        isFalse,
      );
      expect(
        AdPolicyGuard.canShowNonGameBanner(
          band: AgeBand.adult18Plus,
          isPremium: false,
          isInsideQuestionFlow: true,
        ),
        isFalse,
      );
      expect(
        AdPolicyGuard.canShowNonGameBanner(
          band: AgeBand.adult18Plus,
          isPremium: true,
          isInsideQuestionFlow: false,
        ),
        isFalse,
      );

      // Strict max 3 tests / 24h cycle even with hearts remaining; hearts regen every 5h
      const cappedEconomy = TryEconomyState(
        freeTriesUsedToday: 3,
        heartsRemaining: 3,
        isPremium: true,
      );
      expect(cappedEconomy.freeRemaining, 0);
      expect(cappedEconomy.heartsRemaining, 3);
      expect(cappedEconomy.totalRemaining, 0);
      expect(cappedEconomy.canStartSession, isFalse);

      final anchor = DateTime(2026, 12, 3, 10, 0);
      final lowHearts = TryEconomyState(
        heartsRemaining: 2,
        lastHeartRegenAtIso: anchor.toIso8601String(),
      );
      expect(
        lowHearts.withRegeneratedHearts(anchor.add(const Duration(hours: 10))).heartsRemaining,
        4,
      );
    });

    test('6-tier AgeTier mapping treats unknown age as child and sets safe defaults', () {
      expect(AgeTier.fromAge(null), AgeTier.explorer);
      expect(AgeTier.fromAge(5), AgeTier.little);
      expect(AgeTier.fromAge(8), AgeTier.junior);
      expect(AgeTier.fromAge(11), AgeTier.explorer);
      expect(AgeTier.fromAge(15), AgeTier.teen);
      expect(AgeTier.fromAge(28), AgeTier.adult);
      expect(AgeTier.fromAge(58), AgeTier.comfort50Plus);

      expect(AgeTier.little.untimedDefault, isTrue);
      expect(AgeTier.comfort50Plus.untimedDefault, isTrue);
      expect(AgeTier.adult.untimedDefault, isFalse);
      expect(AgeTier.explorer.parentAssisted, isTrue);
      expect(AgeTier.teen.parentAssisted, isFalse);
      expect(AgeTier.little.showIqEstimate, isFalse);
    });

    test('timeUntilNextHeart never wraps past 5h interval before regen', () {
      final anchor = DateTime(2026, 12, 3, 10, 0);
      final lowHearts = TryEconomyState(
        heartsRemaining: 2,
        lastHeartRegenAtIso: anchor.toIso8601String(),
      );
      expect(
        lowHearts.timeUntilNextHeart(anchor.add(const Duration(hours: 2))),
        const Duration(hours: 3),
      );
      expect(
        lowHearts.timeUntilNextHeart(anchor.add(const Duration(hours: 5, minutes: 30))),
        Duration.zero,
      );
      expect(
        lowHearts.timeUntilNextHeart(anchor.add(const Duration(hours: 12))),
        Duration.zero,
      );
    });
  });
}
