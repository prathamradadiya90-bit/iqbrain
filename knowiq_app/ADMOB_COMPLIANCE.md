# Google AdMob Compliance & Integration Status — KnowIQ?

**Updated:** 6 December 2026  
**Installed SDK:** `google_mobile_ads: ^9.2.0`  
**Android Package:** `com.knowiq.knowiq_app`

---

## 1. Current Implementation Audit
- **App ID Injection:** `android/app/src/main/AndroidManifest.xml` reads `${ADMOB_APP_ID}` from `android/app/build.gradle.kts` (`admobAppId` in `android/key.properties`), defaulting to Google's sample test App ID `ca-app-pub-3940256099942544~3347511713` when unset.
- **Measurement Delay:** `com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT = true` is set in `AndroidManifest.xml`.
- **Ad Unit IDs (`lib/features/monetization/data/ad_gateway_mobile.dart`):** Reads `--dart-define=ADMOB_ANDROID_BANNER=...` and `--dart-define=ADMOB_ANDROID_REWARDED=...`, falling back to Google's official test ad unit IDs during local/dev builds.
- **Placements:**
  - Zero ads inside `QuestionCanvasScreen`, onboarding, or active puzzles.
  - Non-game banner uses `KnowAdSafeBox` clearance outside active sessions.
  - Rewarded ads are strictly opt-in (`showOptInRewardedAd`) to refill `+1` heart (with Parent Gate & `2/day` cap for `<13`, `5/day` cap for `13+`).
  - Static fake `"SPONSORED"` wait card has been removed from `_SessionSummaryScreen`.
- **Consent & Age Safety:**
  - `AgeBand.unknown` suppresses ad requests (`_allowBanner = false; _allowRewarded = false`).
  - `AgeRestrictedTreatment.child` / `teen` + `MaxAdContentRating.g` applied before UMP consent.
  - `ConsentInformation.instance.canRequestAds()` is checked before `MobileAds.instance.initialize()`.

## 2. Outstanding Owner Actions (`app-ads.txt` & AdMob Console)
1. **Supply Production AdMob IDs** (do not ship sample `ca-app-pub-3940256099942544` IDs to Play Store):
   - Add `admobAppId=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY` to `android/key.properties`.
   - Build release with `--dart-define=ADMOB_ANDROID_BANNER=... --dart-define=ADMOB_ANDROID_REWARDED=...`.
2. **UMP Consent Messages:** Publish GDPR (EEA/UK/Switzerland) and US State privacy messages in the AdMob Privacy & Messaging tab.
3. **`app-ads.txt` Verification:** Host `google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0` at `https://<your-developer-website>/app-ads.txt`, list that exact domain in Play Console Store Settings, and link the Play Store app inside AdMob once published.
   - *(Status: Not verified — developer website and AdMob Publisher ID have not been supplied.)*
