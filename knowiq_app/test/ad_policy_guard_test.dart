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
      // Premium users never see ads
      expect(
        AdPolicyGuard.canShowNonGameBanner(
          band: AgeBand.adult18Plus,
          isPremium: true,
          isInsideQuestionFlow: false,
        ),
        isFalse,
      );
    });
  });
}
