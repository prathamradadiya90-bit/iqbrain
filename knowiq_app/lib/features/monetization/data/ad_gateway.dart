import 'package:flutter/widgets.dart';
import '../domain/ad_policy_guard.dart';

/// Platform-agnostic interface for AdMob + UMP Consent.
abstract class AdGateway {
  Future<void> configureForAgeBand(AgeBand band, {required bool isPremium});
  Future<bool> showOptInRewardedAd();
  Widget? buildBannerWidget({VoidCallback? onLoaded});
  Future<void> openPrivacyOptions();
  Future<bool> isPrivacyOptionsRequired();
  void dispose();
}

/// Safe fallback adapter for Web, Desktop, and automated tests.
class SimulatedAdGateway implements AdGateway {
  final bool grantReward;
  const SimulatedAdGateway({this.grantReward = true});

  @override
  Future<void> configureForAgeBand(AgeBand band,
      {required bool isPremium}) async {}

  @override
  Future<bool> showOptInRewardedAd() async => grantReward;

  @override
  Widget? buildBannerWidget({VoidCallback? onLoaded}) => null;

  @override
  Future<bool> isPrivacyOptionsRequired() async => true;

  @override
  Future<void> openPrivacyOptions() async {}

  @override
  void dispose() {}
}
