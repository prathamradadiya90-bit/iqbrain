# Google Play Console Step-by-Step Upload Guide — KnowIQ?

> **Pre-Upload Blocker Notice:** Do **not** upload a build signed with the local debug fallback key or shipping Google’s sample AdMob test IDs (`ca-app-pub-3940256099942544...`). Complete **Step 0** below on your secure release machine first, rebuild `app-release.aab`, and copy it into `PLAY_CONSOLE_RELEASE/01_ANDROID_BUNDLE/app-release.aab`.

---

## Step 0 — Complete Signing Keystore & Production AdMob Injection (Developer Machine)
1. **Create Upload Keystore (Only Once — Never Commit to Git):**
   ```powershell
   keytool -genkey -v -keystore C:\secure-keys\knowiq-upload.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias knowiq-upload
   ```
   Back up `knowiq-upload.jks` and passwords in a password manager. Never share or commit them.
2. **Create `d:\Downloads\IQ Brain\knowiq_app\android\key.properties` (Already Gitignored):**
   ```properties
   storePassword=<YOUR_STORE_PASSWORD>
   keyPassword=<YOUR_KEY_PASSWORD>
   keyAlias=knowiq-upload
   storeFile=C:/secure-keys/knowiq-upload.jks
   admobAppId=<YOUR_PRODUCTION_ADMOB_ANDROID_APP_ID>
   ```
3. **Rebuild the Production `.aab` with Production AdMob Unit IDs:**
   ```powershell
   cd "d:\Downloads\IQ Brain\knowiq_app"
   flutter build appbundle --release `
     --dart-define=ADMOB_ANDROID_BANNER=<YOUR_PROD_BANNER_UNIT_ID> `
     --dart-define=ADMOB_ANDROID_REWARDED=<YOUR_PROD_REWARDED_UNIT_ID>
   ```
   Copy `build\app\outputs\bundle\release\app-release.aab` into `PLAY_CONSOLE_RELEASE\01_ANDROID_BUNDLE\app-release.aab`.

---

## Steps 1–17 — Submitting KnowIQ? in Google Play Console
1. **Open Google Play Console:** Sign in at https://play.google.com/console.
2. **Create or Select Application:** Create **KnowIQ?** (Default language: `English (United States)`, App, Free). Confirm package identity `com.knowiq.knowiq_app` matches on upload.
3. **Play Console Dashboard Tasks:** Open **Dashboard** and work down **Set up your app**.
4. **App Access:** Declare **All functionality is available without special access** (note in reviewer instructions: "Tap any preset age on the Neutral Age Gate and Continue; guest experience requires no login").
5. **Ads Declaration:** Select **Yes, my app contains ads**.
6. **Content Rating (IARC):** Complete questionnaire as Educational / Brain Puzzle (zero violence, gambling, user chat, or medical claims).
7. **Target Audience & Content:** Choose **`13–15`, `16–17`, and `18 and over`** (or complete extra Families Policy steps and strip `AD_ID` if targeting `<13`).
8. **Data Safety & Advertising ID:** Use `04_PRIVACY/DATA_SAFETY_SUMMARY.md` to declare conditional AdMob `AD_ID`, Ad interactions, and SDK diagnostics with HTTPS encryption in transit; declare `AD_ID` usage for Advertising/Analytics/Fraud Prevention.
9. **Other Declarations:** Select **No** for News, COVID-19/Government, Financial features, and Medical/Health claims.
10. **Privacy Policy URL:** Host `04_PRIVACY/PRIVACY_POLICY.md` (with your publisher name & support email filled in) on HTTPS (e.g., `https://knowiq.app/privacy`) and paste the URL under **App content > Privacy policy**.
11. **Store Listing Copy:** Under **Grow > Store presence > Main store listing**, copy exact text from:
    - `02_STORE_LISTING/APP_NAME.txt` (`KnowIQ?: Cognitive Practice`)
    - `02_STORE_LISTING/SHORT_DESCRIPTION.txt`
    - `02_STORE_LISTING/FULL_DESCRIPTION.txt`
    - Category: **Education** (or **Puzzle**), plus your support email.
12. **Upload Store Graphics:** Under **Graphics**:
    - App icon: `03_GRAPHICS/app-icon-512.png`
    - Feature graphic: `03_GRAPHICS/feature-graphic-1024x500.png`
    - Phone screenshots: upload all 6 PNGs from `03_GRAPHICS/screenshots/`.
13. **Configure Play App Signing:** Under **Release > Setup > App signing**, opt into **Use Google-generated app signing key** (Google secures your distribution signing key while your local `.jks` serves as the upload key).
14. **Select Appropriate Testing / Release Track:**
    - **If personal developer account created on/after Nov 13, 2023:** Open **Testing > Closed testing**, upload your signed `.aab`, enroll **at least 12 opted-in testers continuously for 14 consecutive days**, then apply for Production access.
    - **If Organization / verified Production account:** Open **Production** (or **Internal / Open testing** first recommended to verify live UMP Consent & AdMob fill on real hardware).
15. **Create New Release & Upload AAB:** Click **Create new release**, upload `PLAY_CONSOLE_RELEASE/01_ANDROID_BUNDLE/app-release.aab`, confirm **targetSdkVersion = 36** and **versionCode = 2**, and paste `02_STORE_LISTING/RELEASE_NOTES.txt`.
16. **Inspect Pre-Launch & Validation Warnings:** Resolve any Play Console bundle or declaration warnings before clicking Next.
17. **Submit Changes for Review:** Go to **Publishing overview**, review every completed section, and submit for Google review.
