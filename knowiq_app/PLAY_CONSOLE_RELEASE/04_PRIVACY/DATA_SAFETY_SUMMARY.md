# Data Safety Summary & Play Console Form Guide — KnowIQ?

**Important Honesty Rule:** Even though KnowIQ? has no developer backend server, `google_mobile_ads: ^9.2.0` is compiled into the Android package (`com.google.android.gms.permission.AD_ID`, `ACCESS_ADSERVICES_*`). Google Play Console evaluates the merged SDK footprint—never falsely answer **"No, we don't collect or share data"** while `google_mobile_ads` is included unless all ad SDK code is removed.

---

## 1. Play Console Data Safety Overview Answers
- **Does your app collect or share any of the required user data types?**  
  - Answer: **Yes** *(due to integrated Google Mobile Ads / UMP SDK when initialized for confirmed eligible users after Neutral Age Gate & UMP `canRequestAds()`; verify exact Families/AD_ID setup if targeting `<13` alongside `13+`)*.
- **Is all of the user data collected by your app encrypted in transit?**  
  - Answer: **Yes** (Google Mobile Ads & UMP communicate over HTTPS/TLS).
- **Do you provide a way for users to request that their data is deleted?**  
  - Answer: **No account creation supported** (app stores zero remote developer account records; local storage is cleared via **Me → Reset All Data**).

---

## 2. Data Types Potentially Collected by Google Mobile Ads SDK (13+ / 18+ Consented Sessions)
| Category | Data Type | Collected | Shared | Purpose | Ephemeral / Optional | Evidence |
|---|---|---|---|---|---|---|
| **Device or other IDs** | Android Advertising ID (`AD_ID`) / AdServices ID | Conditional (when AdMob SDK active) | Yes (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Suppressed for `AgeBand.unknown`; child/teen restricted contextual config for `<18`. **If targeting `<13` in Play Console, follow Families `AD_ID` rules.** | `lib/features/monetization/data/ad_gateway_mobile.dart` |
| **App activity** | App interactions (ad views, taps, rewarded ad completions) | Conditional (when AdMob SDK active) | Yes (Google AdMob) | Advertising measurement & Fraud prevention | Optional rewarded opt-in (`2/day` Parent-Gated `<13`, `5/day` `13+`); never shown during active questions | `ad_gateway_mobile.dart` + `question_canvas_screen.dart` |
| **App info and performance** | Diagnostics & SDK initialization telemetry | Conditional (when AdMob initialized) | Yes (Google AdMob) | Analytics, App functionality | `DELAY_APP_MEASUREMENT_INIT = true` blocks pre-age-gate launch init | `AndroidManifest.xml:13` |
| **Approximate location** | Coarse IP-derived country/region (by AdMob / UMP) | Conditional (when UMP/AdMob connects) | Yes (Google AdMob) | Regional consent jurisdiction (`UMP`) & Advertising | No OS `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` permission requested | Merged `AndroidManifest.xml` |

---

## 3. Local-Only Data (Never Transmitted Off Device)
- User age selection, practice estimates, session outcomes, streak count, daily goals, and Mistakes Notebook items remain in `SharedPreferences` (`knowiq_profile_v2`, `streak_days`, `done_today`). Zero developer backend transmits these fields off device.
