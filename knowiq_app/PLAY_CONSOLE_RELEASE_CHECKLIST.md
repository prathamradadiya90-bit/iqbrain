# Play Console Release Checklist — KnowIQ? (`com.knowiq.knowiq_app`)

**Updated:** 9 December 2026  
**Release Decision:** **CODE & DOCS POLICY-HARDENED — EXTERNAL SIGNING / ADMOB / CONSOLE ITEMS REMAIN** *(Codebase & Play Console docs aligned; private upload keystore, production AdMob IDs, hosted HTTPS privacy policy, and Play Console declarations must be supplied by publisher).*

---

## A. Code & Build Verification (Complete)
- [x] `compileSdk = 36`, `targetSdk = 36` (Android 16), `minSdk = 24`.
- [x] R8 shrinking, `android:allowBackup="false"`, zero dangerous permissions in merged release manifest.
- [x] 64-bit `.so` ELF `PT_LOAD` 16 KB alignment verified across `arm64-v8a` & `x86_64` in `app-release.aab`.
- [x] Misleading IQ-rise copy (English & Hindi), fake `"I ALREADY HAVE AN ACCOUNT"` adult-age bypass, `"CALCULATED IQ NUMBER"` label, fake `$4.16/mo` demo unlock, static `"SPONSORED"` overlay, `"Ad or Subscription Help"`, `"Ticket Sent"` local-save mismatch, and fabricated `% gain` metrics removed.
- [x] `BrandTokens.clinicalDisclaimer` shown on `BaselineIntroAndResultScreen`, `StartingPointResultScreen`, `GrowthScreen`, `HelpDeskScreen`, and `ProfileScreen` Privacy Policy.
- [x] Release signing workflow ready: `android/key.properties.example` + `.github/workflows/build-play-aab.yml`.
- [ ] Re-run `flutter analyze` and `flutter test` on CI or a machine with Flutter SDK after final edits.

## B. Mandatory Release Blockers (`REVIEW REQUIRED`)
- [ ] **P0 — Upload Keystore & Signing:** Create private `.jks` + `android/key.properties` (never commit), enable Play App Signing, and rebuild signed AAB.
- [ ] **P0 — Android `cmdline-tools` & Symbol Stripping:** Install Android SDK `cmdline-tools` & accept licenses (`flutter doctor --android-licenses`) so `flutter build appbundle --release` strips native debug symbols cleanly (exit code `0`).
- [ ] **P0 — Production AdMob Configuration:** Replace sample test App ID (`AndroidManifest.xml` / `admobAppId`) and unit IDs (`--dart-define=ADMOB_ANDROID_BANNER=...`, `ADMOB_ANDROID_REWARDED=...`), configure GDPR/US State messages in AdMob, and publish `app-ads.txt`.
- [ ] **P0 — Public HTTPS Privacy Policy URL:** Host `PRIVACY_POLICY_DRAFT.md` (with real developer identity & support email) on a public HTTPS URL without login.
- [ ] **P1 — Play Console Declarations:** Complete **Health Apps** (*mental acuity / non-medical*), **Data Safety** (`DATA_SAFETY_WORKSHEET.md`), **Ads** (`Yes`), **`AD_ID`** declaration, **Target Audience** (`13+` or Families `<13` with `AD_ID` handling), **IARC Content Rating**, and **App Access** (all features accessible without login).
- [ ] **P1 — Store Listing & Assets:** Upload real device screenshots, feature graphic, and verified launcher icons (`PLAY_STORE_LISTING.md`), and run 12-tester / 14-day closed testing if using a new personal developer account (`CLOSED_TESTING_GUIDE.md`).
