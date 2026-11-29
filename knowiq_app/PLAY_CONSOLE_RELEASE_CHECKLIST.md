# Play Console Release Checklist — KnowIQ? (`com.knowiq.knowiq_app`)

**Current Readiness Assessment:** **NOT YET READY FOR PRODUCTION UPLOAD** — All application logic bugs are fixed (`20/20` automated tests pass, `flutter analyze` = 0 issues), but **5 mandatory external release actions** remain (`REVIEW REQUIRED`).

---

## A. Code & Build Readiness (Verified)
- [x] **PASS** — `compileSdk = 36`, `targetSdk = 36` (Android 16), `minSdk = 24` verified in `android/app/build.gradle.kts` & merged release manifest.
- [x] **PASS** — R8 minification, resource shrinking (`proguard-rules.pro`), and `android:allowBackup="false"` verified cleanly in release APK (`55.8MB`).
- [x] **PASS** — Neutral `--` Age Gate (`age_gate_screen.dart`), `DELAY_APP_MEASUREMENT_INIT = true`, UMP Consent before `MobileAds.initialize()`, and `AgeRestrictedTreatment` routing verified in code and tests.
- [x] **PASS** — Zero dangerous permissions (`CAMERA`, `RECORD_AUDIO`, `LOCATION`, `CONTACTS`, `STORAGE`, `NOTIFICATIONS` absent).
- [x] **PASS** — Zero placeholder paywalls, fake restore buttons, static fake ad banners, or active-puzzle ads.
- [x] **PASS** — Complete local state persistence, calendar resets, Mistakes Notebook resolution, in-app `Privacy Policy & Data Disclosures`, and one-tap `Erase All Local Profile Data` verified in tests (`20/20 passed`).

---

## B. Mandatory External Prerequisites (`REVIEW REQUIRED` Before Play Upload)
- [ ] **CRITICAL — Production Upload Keystore:** Create private upload `.jks` + `android/key.properties` (never commit keys to Git), enroll in **Google Play App Signing**, and rebuild signed `flutter build appbundle --release`.
- [ ] **CRITICAL — Production AdMob IDs:** Replace Google Test App ID (`ca-app-pub-3940256099942544~3347511713` in `android/app/src/main/AndroidManifest.xml`) and Test Banner/Rewarded unit IDs (`lib/features/monetization/data/ad_gateway_mobile.dart`) with production AdMob IDs; configure GDPR & US State messages in AdMob.
- [ ] **HIGH — External HTTPS Privacy Policy URL:** Publish a public HTTPS Privacy Policy page matching `_showPrivacyPolicy()` in `profile_screen.dart` and configure it in Play Console `App content > Privacy policy`.
- [ ] **HIGH — Native Symbol Stripping Check:** Align installed Android NDK with `flutter.ndkVersion` (`flutter doctor -v`) so `flutter build appbundle --release` completes native debug symbol stripping cleanly for Play Console crash symbolication.
- [ ] **MEDIUM — Android Adaptive Launcher Mipmaps & Screenshots:** Replace default template `ic_launcher.png` mipmaps with icons generated from `Neon IQ Brainbulb Logo.png`, and capture real `390px` phone & `768px` tablet screenshots plus feature graphic.

---

## C. Play Console Console Forms (`REVIEW REQUIRED`)
- [ ] **Target Audience & Content:** Lock Target Audience (`13+` recommended for MVP alongside UMP + AdMob `AD_ID`, OR complete Families Policy compliance + Families Self-Certified Ad SDK declaration + `AD_ID` suppression if `<13` is targeted) and finish IARC Content Rating.
- [ ] **Ads & `AD_ID` Declarations:** Select **Yes, my app contains ads** and declare `AD_ID` usage (`Advertising or marketing` / `Analytics`) if `13+`/`18+` ads remain active.
- [ ] **Data Safety Form:** Accurately declare third-party SDK telemetry from `google_mobile_ads` (`Advertising ID`, diagnostics, ad interaction events) and encryption in transit.
- [ ] **Closed Testing (New Personal Accounts):** Complete >= 12 opted-in testers continuously for 14 consecutive days before applying for Production access (if applicable to account type).
