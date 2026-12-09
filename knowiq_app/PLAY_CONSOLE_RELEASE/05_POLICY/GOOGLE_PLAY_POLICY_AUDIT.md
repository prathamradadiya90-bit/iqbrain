# Google Play Policy Compliance Audit — KnowIQ? (`com.knowiq.knowiq_app`)

**Audit Date:** 9 December 2026  
**Target API Compliance Basis:** Android 16 (API level `36` mandatory for new apps & updates since August 31, 2026)  
**Verified Release Manifest:** `build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml` (`minSdkVersion="24"`, `targetSdkVersion="36"`, `versionCode="2"`, `versionName="1.0.0"`)

| Policy Area | Status | Evidence & Remaining Action |
|---|---|---|
| Developer Program Policies | **PASS** *(code verified)* | Honest cognitive practice descriptions (`BrandTokens.clinicalDisclaimer`), zero fake paywalls/ad placeholders/analytics, real working features across all tabs. |
| Target API Level (`36`) | **PASS** | `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24` verified in Gradle & merged release manifest. |
| Permissions Minimization | **PASS** | Zero dangerous permissions requested (`CAMERA`, `MICROPHONE`, `LOCATION`, `CONTACTS`, `STORAGE`, `NOTIFICATIONS` all absent). |
| Privacy Policy | **MANUAL ACTION REQUIRED** *(in-app **PASS**)* | In-app `Privacy Policy & Data Disclosures` live in `ProfileScreen`; external HTTPS Privacy Policy URL (`04_PRIVACY/PRIVACY_POLICY.md`) must be hosted and linked in Play Console. |
| Data Safety & `AD_ID` | **MANUAL ACTION REQUIRED** | Accurate Data Safety guide prepared in `04_PRIVACY/DATA_SAFETY_SUMMARY.md` reflecting `google_mobile_ads` (`AD_ID` + AdServices). Must be entered manually in Play Console. |
| AdMob Consent & Age Routing | **MANUAL ACTION REQUIRED** *(code **PASS**)* | `DELAY_APP_MEASUREMENT_INIT = true`, Neutral Age Gate (`AgeBand.unknown` suppresses all ads), UMP `canRequestAds()` before `MobileAds.instance.initialize()`, `AgeRestrictedTreatment.child/teen`, `MaxAdContentRating.g`, zero ads in active puzzles. Production AdMob App & unit IDs must replace test IDs at final release build. |
| Target Audience (`<13` vs `13+`) | **MANUAL ACTION REQUIRED** | App supports ages `3–99` (`AgeTier.little`..`comfort50Plus`) with `<13` child-safe contextual ad config + Parent Gate. Either lock Play Console Target Audience to `13+` (if not targeting children, note age `3–12` tiers in Age Gate may trigger mixed-audience review) OR enroll in Families Program with Families Self-Certified Ad SDK settings and Families-compliant `AD_ID` handling. |
| Account Deletion | **NOT APPLICABLE** | Offline-first guest app with zero remote accounts; local storage wipe verified via **Me → Reset All Data**. |
| Google Play Billing | **NOT APPLICABLE** | Zero in-app purchases or subscriptions in current release (`v1.0.0+2`). |
| Release Signing & Listing | **MANUAL ACTION REQUIRED** | Upload keystore (`android/key.properties`) + Play App Signing + Play Console listing & closed testing (if personal account) must be completed by publisher. |
