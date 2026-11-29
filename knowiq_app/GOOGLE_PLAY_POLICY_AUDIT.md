# Google Play Console Policy Compliance Audit — KnowIQ? (`com.knowiq.knowiq_app`)

**Audit Date:** 29 November 2026  
**Target API Verified Against:** Google Play Target API Level Requirements (Android 16 / API level `36` mandatory for new apps & updates since August 31, 2026)  
**Verified Release Build Artifacts:** `build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml` (`minSdkVersion="24"`, `targetSdkVersion="36"`)

> **Mandatory Reporting Notice:** Static analysis, unit/widget tests, and local release builds verify code behavior only and do **not** guarantee Google Play approval. Legal, Play Console console-form, and external hosting requirements are labeled **REVIEW REQUIRED**.

---

| Policy Area | Status | Evidence & Verification | Required Action |
|---|---|---|---|
| **Developer Program Policies (Functionality & Honesty)** | **PASS** *(code verified)* | Zero fake paywalls, zero placeholder ad boxes, real Clipboard share/challenge flows, working Mistakes resolution, honest non-clinical `BrandTokens.clinicalDisclaimer`. | Maintain accurate Play Store metadata with zero medical/IQ-guarantee claims. |
| **Target API Level** | **PASS** | `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24` verified in `android/app/build.gradle.kts` and merged Release manifest. | Complete. |
| **Android Permissions** | **PASS** | Inspected merged Release manifest (`processReleaseManifest/AndroidManifest.xml`): zero dangerous permissions (`CAMERA`, `RECORD_AUDIO`, `ACCESS_*_LOCATION`, `READ_CONTACTS`, `READ_MEDIA_*`, `POST_NOTIFICATIONS` all absent). Only normal network/AdServices/WorkManager permissions present. | Declare `AD_ID` usage accurately if `13+`/`18+` ads remain active. |
| **Data Safety Form** | **REVIEW REQUIRED** | App stores scores/age/habits locally via `SharedPreferences`; `google_mobile_ads: ^9.2.0` merges AdServices/`AD_ID` SDK telemetry when initialized for eligible 13+/18+ profiles. | Accurately disclose AdMob SDK device IDs & ad interaction data (transit encryption, optional ads for 18+); never declare "No data collected". |
| **Privacy Policy** | **REVIEW REQUIRED** *(In-app PASS)* | In-app `Privacy Policy & Data Disclosures` accessible in `ProfileScreen` detailing local storage, zero dangerous permissions, age routing, and data erasure. | Publish identical public Privacy Policy on an HTTPS URL and enter in Play Console. |
| **Account Deletion** | **NOT APPLICABLE** | App has no account creation, login, or server profiles. Local wipe is clearly labeled `"Erase All Local Profile Data"` (`deleteAllLocalData()`). | If cloud accounts are added in future versions, implement both in-app and web deletion. |
| **AdMob, UMP Consent & Age Routing** | **REVIEW REQUIRED** *(Logic PASS)* | `DELAY_APP_MEASUREMENT_INIT = true`, Neutral `--` Age Gate before UMP Consent / `MobileAds.initialize()`, `AgeRestrictedTreatment.child/teen`, zero ads in active puzzles, zero App Open ads, 18+ rewarded try cap (`max 5/day`). Currently ships test IDs. | Replace sample AdMob App ID (`AndroidManifest.xml`) and unit IDs (`ad_gateway_mobile.dart`) with production IDs; publish GDPR & US State messages in AdMob. |
| **Target Audience & Families Policy (`<13` vs `13+`)** | **REVIEW REQUIRED** | App suppresses SDK initialization and ads completely for Under-13 and Unknown ages (`AdPolicyGuard`, `ad_policy_guard_test.dart`). However, merged manifest still declares `com.google.android.gms.permission.AD_ID` via `play-services-ads`. | Lock MVP Target Audience to `13+` in Play Console, OR if `<13` is selected, follow Families Policy + Families Self-Certified Ad SDK rules and strip `AD_ID`. |
| **Google Play Billing** | **NOT APPLICABLE** | Zero IAP / unbacked unlock UI present in build; free try economy + opt-in 18+ rewarded tries only. | Integrate `in_app_purchase` / Play Billing before offering any paid tier. |
| **Release Signing & Store Listing** | **REVIEW REQUIRED** | Release R8 build succeeds (`app-release.apk` / `app-release.aab`), currently using debug fallback signing until `android/key.properties` is provided; default mipmap icons remain on Android. | Configure private upload keystore + Play App Signing, replace mipmap icons, complete IARC rating & 12-tester 14-day closed test (if personal account). |
