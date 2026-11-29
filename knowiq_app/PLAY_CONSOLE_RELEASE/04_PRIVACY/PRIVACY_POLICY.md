# Privacy Policy (Draft) — KnowIQ? (`com.knowiq.knowiq_app`)

**Effective Date:** 29 November 2026  
**Developer / Publisher:** [INSERT LEGAL ENTITY OR DEVELOPER NAME BEFORE PUBLISHING]  
**Contact Email:** [INSERT PUBLIC SUPPORT EMAIL BEFORE PUBLISHING]  
**Public Hosting Requirement:** Publish this document verbatim (with the bracketed contact details filled in) at a publicly accessible **HTTPS URL** and paste that URL into Google Play Console (`App content > Privacy policy`).

---

## 1. Overview
KnowIQ? is an offline-first daily cognitive practice application. Your core training sessions, scores, streak progress, mistakes queue, and display preferences are processed and stored locally on your device. We do **not** require account creation, usernames, email addresses, passwords, or cloud sign-in.

## 2. Information Stored Locally on Your Device
KnowIQ? stores the following app preferences locally via OS storage (`SharedPreferences` / Android `FlutterSharedPreferences`):
- Selected age or age band (`Under 13`, `13–17`, `18–49`, `50+`) configured at the Neutral Age Gate
- Practice index estimates, difficulty tiers, completion dates, streak counter, daily session goal, and Mistakes Notebook items
- UI preferences (Comfort Mode, Dark Theme, sound chimes toggle, optional pacing timer preference, and daily allowance counters)
- **Local Erasure:** You can permanently delete all locally stored KnowIQ? profile data inside **Profile & Settings → Erase All Local Profile Data** or by uninstalling the app. Android OS cloud backup is disabled (`android:allowBackup="false"`).

## 3. Android Permissions
KnowIQ? does **not** request access to location, camera, microphone, contacts, photos/media, calendar, health sensors, or push notifications. Network permissions (`INTERNET`, `ACCESS_NETWORK_STATE`) are used solely to serve Google Mobile Ads (`google_mobile_ads`) and User Messaging Platform (`UMP`) consent dialogs when eligible.

## 4. Age-Based Routing, Children’s Privacy & Third-Party Advertising SDKs
KnowIQ? integrates **Google Mobile Ads SDK (`com.google.android.gms.ads`)** and **Google UMP Consent SDK**, with automatic measurement delayed at launch (`DELAY_APP_MEASUREMENT_INIT = true`) until the Neutral Age Gate runs:
- **Under 13 or Unknown Age:** The Google Mobile Ads SDK is **never initialized**, zero banner or rewarded ads are shown, and child-directed restrictions (`AgeRestrictedTreatment.child`, `MaxAdContentRating.g`) apply.
- **Ages 13–17:** Treated as teens under non-targeted restrictions (`AgeRestrictedTreatment.teen`, `MaxAdContentRating.pg`); UMP consent runs with under-age-of-consent tagging and zero rewarded ads.
- **Ages 18+:** Optional UMP consent runs where required (such as EEA/UK GDPR and applicable US states) prior to SDK initialization for optional rewarded ads and non-workout banners.

When eligible (ages 13+ / 18+ after consent), the Google Mobile Ads SDK may automatically collect device or other identifiers (such as Android Advertising ID / AdServices signals), coarse IP-based region, app activity, and ad performance/diagnostics encrypted in transit. Refer to Google’s Privacy Policy (https://policies.google.com/privacy) for details on Google Mobile Ads data handling.

## 5. Account Creation & Account Deletion
KnowIQ? does not offer account registration or remote server accounts. All app data resides on your device and can be cleared immediately via **Profile & Settings → Erase All Local Profile Data**.

## 6. Contact & Policy Updates
For privacy questions or support inquiries, contact: **[INSERT PUBLIC SUPPORT EMAIL]**. Changes to this policy will be posted at this URL with an updated effective date.
