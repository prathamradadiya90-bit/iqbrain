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
  bool _loadingRewarded = false;
  AgeBand? _lastBand;
  bool _lastIsPremium = false;
  Future<void>? _configuring;
  int _configEpoch = 0;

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
    _lastBand = band;
    _lastIsPremium = isPremium;
    final epoch = ++_configEpoch;
    while (_configuring != null) {
      await _configuring;
    }
    if (epoch != _configEpoch) return;
    final task = _doConfigureForAgeBand(band, isPremium: isPremium, epoch: epoch);
    _configuring = task;
    try {
      await task;
    } finally {
      if (identical(_configuring, task)) {
        _configuring = null;
      }
    }
  }

  Future<void> _doConfigureForAgeBand(
    AgeBand band, {
    required bool isPremium,
    required int epoch,
  }) async {
    if (isPremium || band == AgeBand.unknown) {
      _allowBanner = false;
      _allowRewarded = false;
      _disposeBanner();
      _disposeRewarded();
      return;
    }

    // Child-safe contextual ads only when age band is confirmed and non-Plus.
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
          if (epoch != _configEpoch) return;
          if (!band.isChildOrUnknown &&
              await ConsentInformation.instance.isConsentFormAvailable()) {
            await _loadAndShowConsentFormIfRequired();
          }
          if (epoch != _configEpoch) return;
          final allowed = await ConsentInformation.instance.canRequestAds();
          if (epoch == _configEpoch && allowed && !_sdkInitialized) {
            await MobileAds.instance.initialize();
            _sdkInitialized = true;
            _preloadRewarded();
          }
        } catch (e) {
          debugPrint('AdMob init/consent error: $e');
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
    if (!_sdkInitialized || !_allowRewarded || _loadingRewarded || _cachedRewarded != null) {
      return;
    }
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: _rewardedUnitId,
      request: _adRequest,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _cachedRewarded = ad;
        },
        onAdFailedToLoad: (_) {
          _loadingRewarded = false;
          _cachedRewarded = null;
        },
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
          onAdLoaded: (loadedAd) {
            if (!identical(loadedAd, _cachedBanner)) {
              loadedAd.dispose();
              return;
            }
            _bannerLoaded = true;
            onLoaded?.call();
          },
          onAdFailedToLoad: (failedAd, _) {
            failedAd.dispose();
            if (identical(failedAd, _cachedBanner)) {
              _cachedBanner = null;
              _bannerLoaded = false;
            }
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
    if (!_sdkInitialized) {
      await _retryInitIfNeeded();
    }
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

    try {
      await ad.show(
        onUserEarnedReward: (_, _) {
          earned = true;
        },
      );
    } catch (e) {
      debugPrint('Rewarded ad show error: $e');
      ad.dispose();
      _preloadRewarded();
      if (!completer.isCompleted) completer.complete(false);
    }

    return completer.future;
  }

  Future<void> _retryInitIfNeeded() async {
    final band = _lastBand;
    if (!_sdkInitialized &&
        band != null &&
        band != AgeBand.unknown &&
        !_lastIsPremium) {
      await configureForAgeBand(band, isPremium: _lastIsPremium);
    }
  }

  @override
  Future<bool> isPrivacyOptionsRequired() async {
    await _retryInitIfNeeded();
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
    await _retryInitIfNeeded();
    final completer = Completer<void>();
    try {
      ConsentForm.showPrivacyOptionsForm((_) {
        if (!completer.isCompleted) completer.complete();
      });
    } catch (e) {
      debugPrint('Privacy options error: $e');
      if (!completer.isCompleted) completer.complete();
    }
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
