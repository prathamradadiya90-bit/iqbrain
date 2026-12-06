# Application Security & Privacy Audit — KnowIQ? (`com.knowiq.knowiq_app`)

**Audit Date:** 6 December 2026  
**Scope:** Local persistence, Android manifest & exported components, secrets, permissions, dependencies, AdMob/UMP lifecycle, R8 shrinking, and release signing.

---

| ID | Severity | Finding | Current Mitigation / Status | Status |
|---|---|---|---|---|
| **SEC-01** | **CRITICAL** *(Blocker)* | `android/key.properties` is absent; `build.gradle.kts` falls back to `debug` signing for local `bundleRelease` builds. | Configure private upload `.jks` + `android/key.properties` (excluded from Git) and Play App Signing before Play Console upload. | **BLOCKED (Owner Action)** |
| **SEC-02** | **HIGH** *(Blocker)* | Release manifest and `ad_gateway_mobile.dart` fall back to Google sample AdMob test App ID and Unit IDs. | Prevents accidental invalid ad traffic; inject production IDs via `admobAppId` (`key.properties`) & `--dart-define` before launch. | **REVIEW REQUIRED** |
| **SEC-03** | **MEDIUM** | `google_mobile_ads: ^9.2.0` merges `AD_ID` and `ACCESS_ADSERVICES_*` into `AndroidManifest.xml`. | `DELAY_APP_MEASUREMENT_INIT = true`, `AgeBand.unknown` suppresses ads, and `canRequestAds()` is checked before SDK initialization. Verify Target Audience (`13+` vs Families `<13`). | **REVIEW REQUIRED** |
| **SEC-04** | **LOW** | `android:allowBackup="false"` and R8 (`isMinifyEnabled = true`, `isShrinkResources = true`) verified in `android/app/build.gradle.kts`. | Verified active in `bundleRelease`. | **PASS** |
| **SEC-05** | **LOW** | Exported components in merged release `AndroidManifest.xml`. | Only `MainActivity` is `exported="true"` (`MAIN`/`LAUNCHER`); `KnowIQWidgetProvider` is `exported="false"`. | **PASS** |
| **SEC-06** | **LOW** | Hardcoded secrets, network endpoints, and PII logging. | Zero backend secrets, zero auth tokens, zero custom HTTP endpoints; local-only `SharedPreferences` storage; corrupt JSON fails safely without clearing data unexpectedly. | **PASS** |
| **SEC-07** | **LOW** | Unbacked subscription bypass (`ctrl.setPremium(true)` demo button) & fake `"SPONSORED"` card. | Removed fake `$4.16/mo` demo unlock button and static `"SPONSORED"` card. | **FIXED** |
