# Privacy Policy Draft — KnowIQ?

**Effective Date:** `[DEVELOPER INPUT REQUIRED: Launch Date]`  
**Application Name:** KnowIQ? (`com.knowiq.knowiq_app`)  
**Developer / Contact:** `[DEVELOPER INPUT REQUIRED: Legal Name / Entity & Support Email]`  
**Public Hosting URL:** `[DEVELOPER INPUT REQUIRED: https://yourdomain.com/privacy-policy]`

> **Notice:** This is a local draft aligned with the actual app code. Host this document at a public HTTPS URL (without login) before submitting to Google Play.

---

## 1. Overview & Local-First Storage
KnowIQ? is a local-first cognitive practice application. Your profile nickname, age band, exercise history, skill practice metrics, streaks, mistakes queue, and accessibility preferences are stored **locally on your device** using on-device storage. KnowIQ? does not require account registration and does not operate a remote user database.

## 2. Information We Do Not Collect
KnowIQ? does not request device permissions for camera, microphone, contacts, precise location, or broad external storage. If you optionally pick a local image for your in-app avatar, it is processed and stored solely on your device.

## 3. Advertising & Consent (`Google Mobile Ads` / `UMP`)
KnowIQ? integrates the Google Mobile Ads SDK (`google_mobile_ads`) and Google User Messaging Platform (UMP) to display contextual advertisements:
- **Unknown Age:** Ad requests remain paused until an age preference is selected.
- **Under 13:** Ad requests are configured for child-directed contextual treatment (`MaxAdContentRating.g`, non-personalized) and opt-in rewarded heart refills require passing an in-app Parent Gate (maximum 2 per day). Social sharing features are disabled.
- **Ages 13–17:** Strictly non-personalized contextual ads (`tagForUnderAgeOfConsent`).
- **Ages 18+:** Non-personalized/contextual by default, with UMP consent choices available anytime under **Me → Ad Preferences** where required by regional law (e.g., EEA/UK/Switzerland/US states).

When the Google Mobile Ads SDK is initialized, Google may transmit device identifiers (such as the Android Advertising ID where permitted), coarse IP-derived region, diagnostics, and ad interaction events as described in Google's Privacy Policy.

## 4. Data Retention & Deletion
All practice data remains on your device until you uninstall the app or select **Me → Reset All Data**, which permanently erases your local profile, scores, streaks, mistakes queue, and preferences from the device.

## 5. Practice Framing Disclaimer
KnowIQ? provides cognitive practice activities for learning and entertainment. Results represent performance within the application and are not a clinical assessment, standardized IQ measurement, medical diagnosis, or guarantee of improved intelligence.

## 6. Contact & Policy Updates
For privacy questions or requests, contact `[DEVELOPER INPUT REQUIRED: Support Email]`. Material updates to this policy will be posted at `[DEVELOPER INPUT REQUIRED: Public Privacy Policy URL]`.
