# Android Permissions Audit — KnowIQ? (`com.knowiq.knowiq_app`)

**Source Audited:** `build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml` & `android/app/src/main/AndroidManifest.xml`  
**Target SDK:** `36` (Android 16) • **Min SDK:** `24` (Android 7.0)

---

## 1. Dangerous / Runtime Permissions Status
| Permission Category | Requested? | Status |
|---|---|---|
| Camera / Microphone / Audio Recording | **No** | **PASS** |
| Foreground / Background Location | **No** | **PASS** |
| Contacts / Call Log / SMS | **No** | **PASS** |
| External Storage / Photos / Videos (`READ_MEDIA_*`) | **No** | **PASS** |
| Notifications (`POST_NOTIFICATIONS`) | **No** | **PASS** |
| Health Connect / Body Sensors | **No** | **PASS** |
| App-Defined Foreground Service Types | **No** | **PASS** |

---

## 2. Normal & SDK-Merged Permissions Present in Release Binary
| Permission | Source | Runtime Purpose & Compliance Impact | Status |
|---|---|---|---|
| `android.permission.INTERNET` | Flutter / `google_mobile_ads` | Required for UMP Consent forms and eligible 18+/13+ ad requests. App puzzles work 100% offline. | **PASS** |
| `android.permission.ACCESS_NETWORK_STATE` | `google_mobile_ads` | Ad SDK connectivity check before ad fetch. | **PASS** |
| `com.google.android.gms.permission.AD_ID` | `play-services-ads` | Used by AdMob on eligible sessions after Neutral Age Gate + UMP `canRequestAds()`; suppressed for `AgeBand.unknown` via `DELAY_APP_MEASUREMENT_INIT = true` and `AdMobGateway`. Requires Play Console `AD_ID` declaration (or Families-compliant removal if targeting `<13` only). | **MANUAL ACTION REQUIRED** |
| `android.permission.ACCESS_ADSERVICES_AD_ID` / `_ATTRIBUTION` / `_TOPICS` | Android Privacy Sandbox (`play-services-ads`) | Automatically merged by GMA SDK `9.2.0` (`android.ext.adservices`, `required="false"`). | **PASS** |
| `android.permission.WAKE_LOCK` / `FOREGROUND_SERVICE` | `androidx.work` (transitive from GMA SDK) | Merged WorkManager library declarations; app code schedules zero background foreground services (`enable_system_foreground_service_default`). | **PASS** |
| `com.knowiq.knowiq_app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX Core | Standard signature-protected internal component isolation. | **PASS** |
