# Application Security & Privacy Engineering Audit — KnowIQ?

**Audit Date:** 29 November 2026  
**Package:** `com.knowiq.knowiq_app`  
**Audit Scope:** Local storage security, Android manifest & exported components, secrets/API keys, dependency & SDK footprint, input validation, R8 obfuscation, and release signing.

---

## 1. Security Findings Summary

| ID | Severity | Finding | Current Mitigation / Status | Audit Status |
|---|---|---|---|---|
| **SEC-01** | **CRITICAL** *(External Keystore Required)* | Release APK/AAB falls back to `debug` signing key when `android/key.properties` is absent on the build host. | Added structured `key.properties` release signing support in `android/app/build.gradle.kts`, keeping the debug fallback isolated for local compilation verification only. Supply private upload `.jks` + `key.properties` before Play upload. | **REVIEW REQUIRED** |
| **SEC-02** | **HIGH** *(External Test IDs Present)* | `AndroidManifest.xml` (`ca-app-pub-3940256099942544~3347511713`) and `ad_gateway_mobile.dart` use Google's sample AdMob test App/Ad Unit IDs. | Prevents accidental invalid ad traffic during development; must be swapped cleanly for production IDs prior to release. Zero backend secrets, API tokens, or OAuth keys exist in source code. | **REVIEW REQUIRED** |
| **SEC-03** | **MEDIUM** | OS cloud backup (`android:allowBackup`) previously defaulted to `true`, risking unwanted cloud sync of age-gate / preference state. | Explicitly set `android:allowBackup="false"` in `android/app/src/main/AndroidManifest.xml` and added signature/permission review across merged release manifest. | **FIXED** |
| **SEC-04** | **MEDIUM** | `buildTypes.release` lacked R8 bytecode minification & resource shrinking. | Enabled `isMinifyEnabled = true`, `isShrinkResources = true`, and added `android/app/proguard-rules.pro`; verified R8 release compilation cleanly (`assembleRelease` / `bundleRelease`). | **FIXED** |
| **SEC-05** | **MEDIUM** *(Child / Families Caveat)* | `google_mobile_ads: ^9.2.0` merges `com.google.android.gms.permission.AD_ID` and `ACCESS_ADSERVICES_*` into `AndroidManifest.xml`. | Code prevents `MobileAds.initialize()` for Under-13 / unknown ages and enforces `DELAY_APP_MEASUREMENT_INIT = true`. If Play Console targets `<13` children in Target Audience, explicitly strip `AD_ID` or lock MVP to `13+`. | **REVIEW REQUIRED** |
| **SEC-06** | **LOW** | Exported components audit in merged release `AndroidManifest.xml`. | Verified `KnowIQWidgetProvider` (`android:exported="false"`), `AdActivity`/`AdService`/`MobileAdsInitProvider` (`android:exported="false"`), only launcher `MainActivity` (`exported="true"`), and Play WorkManager/ProfileInstaller receivers guarded by OS `BIND_JOB_SERVICE` / `DUMP` signature/system permissions. | **PASS** |
| **SEC-07** | **LOW** | Input validation, race conditions, and debug logging containing PII. | Zero PII collected or logged (`debugPrint` logs only UMP consent error strings). Added `_isSubmitting` guard on quiz answers, empty-item guard, and defensive `try/catch` + type-safe JSON hydration. | **PASS** |

---

## 2. Backend, Authentication & Cryptography Assessment
- **Authentication / Session Management / SQL/NoSQL Injection:** **NOT APPLICABLE** — KnowIQ? is strictly offline-first with zero user accounts, zero SQL databases, and zero backend HTTP endpoints. Local seed codes (`KNQ-...`) are hashed deterministically via FNV-1a (`SeededRng.hashSeed`) and validated locally with zero external network transmission.
