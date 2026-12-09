# Privacy Policy (Draft) — KnowIQ? (`com.knowiq.knowiq_app`)

**Effective Date:** `[DEVELOPER INPUT REQUIRED: Launch Date]`  
**Developer / Publisher:** `[INSERT LEGAL ENTITY OR DEVELOPER NAME BEFORE PUBLISHING]`  
**Contact Email:** `[INSERT PUBLIC SUPPORT EMAIL BEFORE PUBLISHING]`  
**Public Hosting Requirement:** Publish this document verbatim (with the bracketed contact details filled in) at a publicly accessible **HTTPS URL** (without login) and paste that URL into Google Play Console (`App content > Privacy policy`).

---

## 1. Overview
KnowIQ? is an offline-first daily cognitive practice application. Your core training sessions, scores, streak progress, mistakes queue, and display preferences are processed and stored locally on your device. We do **not** require account creation, usernames, email addresses, passwords, or cloud sign-in.

## 2. Information Stored Locally on Your Device
KnowIQ? stores the following app preferences locally via OS storage (`SharedPreferences` / Android `FlutterSharedPreferences`):
- Selected age or age band (`Under 13`, `13–17`, `18–49`, `50+`) configured at the Neutral Age Gate
- Practice index estimates, difficulty tiers, completion dates, streak counter, daily session goal, and Mistakes Notebook items
- UI preferences (Comfort Mode, Dark Theme, sound chimes toggle, optional pacing timer preference, and daily allowance counters)
- Optional local avatar image (if you pick a photo from your device, it stays locally on your device)
- **Local Erasure:** You can permanently delete all locally stored KnowIQ? profile data inside **Me → Reset All Data** or by uninstalling the app. Android OS cloud backup is disabled (`android:allowBackup="false"`).

## 3. Android Permissions
KnowIQ? does **not** request access to location, camera, microphone, contacts, call logs, health sensors, or push notifications. Network permissions (`INTERNET`, `ACCESS_NETWORK_STATE`) are used solely to serve Google Mobile Ads (`google_mobile_ads`) and User Messaging Platform (`UMP`) consent dialogs when eligible.

## 4. Age-Based Routing, Children’s Privacy & Third-Party Advertising SDKs
KnowIQ? integrates **Google Mobile Ads SDK (`com.google.android.gms.ads`)** and **Google UMP Consent SDK**, with automatic measurement delayed at launch (`DELAY_APP_MEASUREMENT_INIT = true`) until the Neutral Age Gate runs:
- **Unknown Age:** Ad requests remain paused (`AdMobGateway` suppresses banners and rewarded ads) until an age preference is confirmed.
- **Under 13:** Ad requests are configured strictly for child-directed non-personalized contextual treatment (`AgeRestrictedTreatment.child`, `MaxAdContentRating.g`, `tagForUnderAgeOfConsent = true`), opt-in rewarded heart refills sit behind an in-app Parent Gate (maximum 2 per day), and social sharing / invite codes are disabled.
- **Ages 13–17:** Treated as teens under strictly non-personalized contextual restrictions (`AgeRestrictedTreatment.teen`, `MaxAdContentRating.g`, `tagForUnderAgeOfConsent = true`); UMP consent runs before SDK initialization.
- **Ages 18+:** Non-personalized/contextual by default, with UMP consent choices available anytime under **Me → Ad Preferences** where required by regional law (e.g., EEA/UK/Switzerland/US states).

When the Google Mobile Ads SDK is initialized for eligible confirmed profiles, Google may collect device or other identifiers (such as the Android Advertising ID where permitted by age/consent configuration), coarse IP-derived region, app activity, and ad performance/diagnostics encrypted in transit. Refer to Google’s Privacy Policy (https://policies.google.com/privacy) for details on Google Mobile Ads data handling.

## 5. Practice Framing Disclaimer
KnowIQ? provides cognitive practice activities for learning and entertainment. Results represent performance within the application and are not a clinical assessment, standardized IQ measurement, medical diagnosis, or guarantee of improved intelligence.

## 6. Account Creation & Account Deletion
KnowIQ? does not offer account registration or remote server accounts. All app data resides on your device and can be cleared immediately via **Me → Reset All Data**.

## 7. Contact & Policy Updates
For privacy questions or support inquiries, contact: **[INSERT PUBLIC SUPPORT EMAIL]**. Changes to this policy will be posted at this URL with an updated effective date.
