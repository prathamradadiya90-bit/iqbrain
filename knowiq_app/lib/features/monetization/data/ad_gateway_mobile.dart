import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../domain/ad_policy_guard.dart';
import 'ad_gateway.dart';

AdGateway createPlatformAdGateway() {
  if (Platform.isAndroid || Platform.isIOS) {
    return AdMobGateway();
  }
  return const SimulatedAdGateway();
}

/// Production Google Mobile Ads + UMP Consent implementation (Android / iOS).
class AdMobGateway implements AdGateway {
  RewardedAd? _cachedRewarded;
  BannerAd? _cachedBanner;
  bool _bannerLoaded = false;
  bool _sdkInitialized = false;
  bool _allowBanner = false;
  bool _allowRewarded = false;
  bool _contextualOnly = true;

  AdRequest get _adRequest => AdRequest(nonPersonalizedAds: _contextualOnly);

  static const String _prodAndroidRewarded =
      String.fromEnvironment('ADMOB_ANDROID_REWARDED');
  static const String _prodIosRewarded =
      String.fromEnvironment('ADMOB_IOS_REWARDED');
  static const String _prodAndroidBanner =
      String.fromEnvironment('ADMOB_ANDROID_BANNER');
  static const String _prodIosBanner =
      String.fromEnvironment('ADMOB_IOS_BANNER');

  static String get _rewardedUnitId {
    if (Platform.isIOS) {
      return _prodIosRewarded.isNotEmpty
          ? _prodIosRewarded
          : 'ca-app-pub-3940256099942544/1712485313';
    }
    return _prodAndroidRewarded.isNotEmpty
        ? _prodAndroidRewarded
        : 'ca-app-pub-3940256099942544/5224354917';
  }

  static String get _bannerUnitId {
    if (Platform.isIOS) {
      return _prodIosBanner.isNotEmpty
          ? _prodIosBanner
          : 'ca-app-pub-3940256099942544/2934735716';
    }
    return _prodAndroidBanner.isNotEmpty
        ? _prodAndroidBanner
        : 'ca-app-pub-3940256099942544/6300978111';
  }

  @override
  Future<void> configureForAgeBand(
    AgeBand band, {
    required bool isPremium,
  }) async {
    if (isPremium) {
      _allowBanner = false;
      _allowRewarded = false;
      _disposeBanner();
      _disposeRewarded();
      return;
    }

    // Section 15.2: Child-safe contextual ads for all non-Plus age groups.
    _allowBanner = true;
    _allowRewarded = true;
    _contextualOnly = true; // Contextual by default for all ages; strict for <18

    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        ageRestrictedTreatment: band.isChildOrUnknown
            ? AgeRestrictedTreatment.child
            : band.isMinor
                ? AgeRestrictedTreatment.teen
                : AgeRestrictedTreatment.unspecified,
        maxAdContentRating: MaxAdContentRating.g,
      ),
    );

    final completer = Completer<void>();
    final params = ConsentRequestParameters(
      tagForUnderAgeOfConsent: band.isMinor,
    );

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        try {
          if (!band.isChildOrUnknown &&
              await ConsentInformation.instance.isConsentFormAvailable()) {
            await _loadAndShowConsentFormIfRequired();
          }
          final allowed = band.isChildOrUnknown ||
              await ConsentInformation.instance.canRequestAds();
          if (allowed && !_sdkInitialized) {
            await MobileAds.instance.initialize();
            _sdkInitialized = true;
            _preloadRewarded();
          }
        } finally {
          if (!completer.isCompleted) completer.complete();
        }
      },
      (FormError error) {
        debugPrint('UMP consent info update failed: ${error.message}');
        if (!completer.isCompleted) completer.complete();
      },
    );

    await completer.future;
  }

  Future<void> _loadAndShowConsentFormIfRequired() {
    final completer = Completer<void>();
    ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
      if (error != null) {
        debugPrint('UMP form display error: ${error.message}');
      }
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  void _preloadRewarded() {
    if (!_sdkInitialized) return;
    RewardedAd.load(
      adUnitId: _rewardedUnitId,
      request: _adRequest,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _cachedRewarded = ad,
        onAdFailedToLoad: (_) => _cachedRewarded = null,
      ),
    );
  }

  @override
  Widget? buildBannerWidget({VoidCallback? onLoaded}) {
    if (!_sdkInitialized || !_allowBanner) return null;
    if (_cachedBanner == null) {
      final ad = BannerAd(
        adUnitId: _bannerUnitId,
        size: AdSize.banner,
        request: _adRequest,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            _bannerLoaded = true;
            onLoaded?.call();
          },
          onAdFailedToLoad: (failedAd, _) {
            failedAd.dispose();
            _cachedBanner = null;
            _bannerLoaded = false;
          },
        ),
      );
      _cachedBanner = ad;
      ad.load();
      return null;
    }
    if (!_bannerLoaded) return null;
    return SizedBox(
      width: _cachedBanner!.size.width.toDouble(),
      height: _cachedBanner!.size.height.toDouble(),
      child: AdWidget(ad: _cachedBanner!),
    );
  }

  @override
  Future<bool> showOptInRewardedAd() async {
    if (!_sdkInitialized || !_allowRewarded) return false;
    final ad = _cachedRewarded;
    if (ad == null) {
      _preloadRewarded();
      return false;
    }

    _cachedRewarded = null;
    final completer = Completer<bool>();
    var earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadRewarded();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _preloadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await ad.show(
      onUserEarnedReward: (_, _) {
        earned = true;
      },
    );

    return completer.future;
  }

  @override
  Future<bool> isPrivacyOptionsRequired() async {
    try {
      final status =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> openPrivacyOptions() async {
    final completer = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
  }

  void _disposeRewarded() {
    _cachedRewarded?.dispose();
    _cachedRewarded = null;
  }

  void _disposeBanner() {
    _cachedBanner?.dispose();
    _cachedBanner = null;
    _bannerLoaded = false;
  }

  @override
  void dispose() {
    _disposeRewarded();
    _disposeBanner();
  }
}
