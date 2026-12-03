import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/features/monetization/domain/ad_policy_guard.dart';

void main() {
  group('AdPolicyGuard & Age Band Compliance', () {
    test('Under-13 and unknown ages NEVER initialize ad SDK or see ads', () {
      for (final band in [AgeBand.unknown, AgeBand.childUnder13]) {
        expect(AdPolicyGuard.canInitializeAdSdk(band, isPremium: false), isFalse);
        expect(
          AdPolicyGuard.canOfferRewardedAd(
            band: band,
            economy: const TryEconomyState(freeTriesUsedToday: 3),
          ),
          isFalse,
        );
        expect(
          AdPolicyGuard.canShowNonGameBanner(
            band: band,
            isPremium: false,
            isInsideQuestionFlow: false,
          ),
          isFalse,
        );
        expect(AdPolicyGuard.canAccessSocialFeatures(band), isFalse);
      }
    });

    test('Teen 13-17 blocks rewarded ads and requires parental gate', () {
      expect(
        AdPolicyGuard.canOfferRewardedAd(
          band: AgeBand.teen13To17,
          economy: const TryEconomyState(freeTriesUsedToday: 3),
        ),
        isFalse,
      );
      expect(AdPolicyGuard.requiresParentalGate(AgeBand.teen13To17), isTrue);
      expect(AdPolicyGuard.canAccessSocialFeatures(AgeBand.teen13To17), isTrue);
    });

    test('Adult 18+ permits rewarded ads up to 5/day cap and never inside questions', () {
      expect(
        AdPolicyGuard.canInitializeAdSdk(AgeBand.adult18Plus, isPremium: false),
        isTrue,
      );
      expect(
        AdPolicyGuard.canOfferRewardedAd(
          band: AgeBand.adult18Plus,
          economy: const TryEconomyState(
            freeTriesUsedToday: 3,
            rewardedTriesGrantedToday: 4,
          ),
        ),
        isTrue,
      );
      // Hard daily cap at 5 rewarded ads
      expect(
        AdPolicyGuard.canOfferRewardedAd(
          band: AgeBand.adult18Plus,
          economy: const TryEconomyState(
            freeTriesUsedToday: 3,
            rewardedTriesGrantedToday: 5,
          ),
        ),
        isFalse,
      );
      // Never show banners inside active question flow
      expect(
        AdPolicyGuard.canShowNonGameBanner(
          band: AgeBand.adult18Plus,
          isPremium: false,
          isInsideQuestionFlow: true,
        ),
        isFalse,
      );
      // Premium users never see ads and get 3 free tries + 5-heart daily wallet
      expect(
        AdPolicyGuard.canShowNonGameBanner(
          band: AgeBand.adult18Plus,
          isPremium: true,
          isInsideQuestionFlow: false,
        ),
        isFalse,
      );
      const premEconomy = TryEconomyState(
        freeTriesUsedToday: 3,
        heartsUsedToday: 2,
        isPremium: true,
      );
      expect(premEconomy.freeRemaining, 0);
      expect(premEconomy.heartsRemaining, 3);
      expect(premEconomy.totalRemaining, 3);
      expect(premEconomy.canStartSession, isTrue);
    });

    test('7-tier AgeTier mapping sets age-appropriate safety defaults', () {
      expect(AgeTier.fromAge(4), AgeTier.preschool);
      expect(AgeTier.fromAge(7), AgeTier.earlyLearner);
      expect(AgeTier.fromAge(10), AgeTier.child);
      expect(AgeTier.fromAge(15), AgeTier.teen);
      expect(AgeTier.fromAge(21), AgeTier.youngAdult);
      expect(AgeTier.fromAge(40), AgeTier.adult);
      expect(AgeTier.fromAge(68), AgeTier.olderAdult);

      expect(AgeTier.preschool.untimedDefault, isTrue);
      expect(AgeTier.olderAdult.untimedDefault, isTrue);
      expect(AgeTier.youngAdult.untimedDefault, isFalse);
      expect(AgeTier.child.parentAssisted, isTrue);
      expect(AgeTier.teen.parentAssisted, isFalse);
    });
  });
}
