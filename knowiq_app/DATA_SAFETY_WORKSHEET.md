# Google Play Data Safety Worksheet — KnowIQ? (`com.knowiq.knowiq_app`)

**Prepared:** 6 December 2026  
**Architecture:** Local-first (`SharedPreferences` on-device storage only for app data) + `google_mobile_ads: ^9.2.0` (Android AdMob + UMP SDK).

> **Important:** Google Play defines "collected" as data transmitted *off the user's device* (including by third-party SDKs). Because `google_mobile_ads` transmits device identifiers and ad interaction data when initialized, **do NOT declare "No data collected"** unless `google_mobile_ads` is removed.

| Data Type | Stored Locally Only? | Transmitted Off-Device (SDK)? | Shared? | Purpose | Required / Optional | Evidence / Notes |
|---|---|---|---|---|---|---|
| **Profile & Practice Progress** (nickname, age band, scores, streaks, mistakes, settings) | **Yes** (`SharedPreferences` key `knowiq_profile_v2`) | **No** (never leaves device) | **No** | App functionality | Optional / Local | No user accounts or backend servers exist (`AppController`). User can erase anytime via **Reset All Data**. |
| **Device or Other IDs (`AD_ID` / App Set ID)** | Managed by SDK | **Yes** *(when AdMob SDK initializes for confirmed eligible ages)* | **Yes** *(Google Mobile Ads)* | Advertising | Optional (consent / age-gated) | Merged by `google_mobile_ads: ^9.2.0`; suppressed for `AgeBand.unknown` and non-personalized/contextual for `<18`. **Developer must confirm exact SDK behavior in AdMob console.** |
| **App Interactions & Ad Diagnostics** | Managed by SDK | **Yes** *(when AdMob SDK active)* | **Yes** *(Google Mobile Ads)* | Advertising, Fraud Prevention, Analytics | Optional | Encrypted in transit by Google Mobile Ads SDK. |
| **Location, Contacts, Photos, Audio, Financial** | **No** (Photo avatar stays local base64 in `SharedPreferences` if selected) | **No** | **No** | — | — | Zero dangerous permissions in merged release manifest. |

## Security Practices (Play Console Questions)
- **Is all user data collected by your app encrypted in transit?** Yes (Google Mobile Ads / UMP traffic uses HTTPS/TLS; app has no custom HTTP backend).
- **Do you provide a way for users to request that their data is deleted?** Core app data is local-only (no accounts); users can erase all local data anytime in **Me → Reset All Data**.
