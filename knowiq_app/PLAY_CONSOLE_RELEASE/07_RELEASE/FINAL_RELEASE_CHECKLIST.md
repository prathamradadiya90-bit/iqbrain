# Final Release Readiness Checklist — KnowIQ? (`com.knowiq.knowiq_app`)

## Status Legend
`PASS` • `FIXED` • `FAIL` • `MANUAL ACTION REQUIRED` • `NOT APPLICABLE`

| Check Item | Status | Notes |
|---|---|---|
| Codebase static analysis (`flutter analyze`) | **PASS** | `0` errors, `0` warnings, `0` lints |
| Automated unit, IRT, policy & responsive widget tests | **PASS** | `20/20` tests passed across `320px–1920px` |
| Playwright live UI visual screenshot audit | **PASS** | Inspected Age Gate, Baseline, Home, Train, Spatial Canvas, Growth, Profile across Light/Dark & Desktop (`0` console errors) |
| Target SDK (`36` / Android 16), Compile SDK (`36`), Min SDK (`24`) | **PASS** | Verified in Gradle & merged release manifest |
| Adaptive launcher mipmaps (`mdpi`..`xxxhdpi`) & Store Icon (`512×512`) | **FIXED** | Replaced template Flutter icons with `neon_brainbulb_logo.png` assets |
| Feature Graphic (`1024×500` 24-bit RGB, no alpha) | **FIXED** | `PLAY_CONSOLE_RELEASE/03_GRAPHICS/feature-graphic-1024x500.png` |
| Phone Screenshots (`6` genuine 9:16 PNGs) | **FIXED** | `PLAY_CONSOLE_RELEASE/03_GRAPHICS/screenshots/` |
| Policy copy & Neutral Age Gate audit (EN/HI claims, no age-bypass account button, non-clinical disclaimers) | **FIXED** *(Dec 9)* | Removed Hindi IQ-rise claims, removed fake `"I ALREADY HAVE AN ACCOUNT"` adult-age bypass, added disclaimer to `StartingPointResultScreen`, fixed `HelpDeskScreen` local-save copy |
| Release build compilation (`bundleRelease` / `assembleRelease` R8) | **READY VIA CI / LOCAL SDK** | `android/key.properties.example` & `.github/workflows/build-play-aab.yml` added; local host lacks `flutter`/Java/`key.properties` |
| Private Release Keystore (`android/key.properties`) & Play App Signing | **MANUAL ACTION REQUIRED** | Local host has no private upload `.jks`; create `android/key.properties` from `android/key.properties.example` or use GitHub Secrets with `build-play-aab.yml` |
| Production AdMob App ID & Ad Unit IDs | **MANUAL ACTION REQUIRED** | Google Test IDs active cleanly as fallback until `--dart-define` / `admobAppId` provided |
| External HTTPS Privacy Policy URL + Contact Email | **MANUAL ACTION REQUIRED** | Draft ready in `04_PRIVACY/PRIVACY_POLICY.md`; host externally on HTTPS |
| Play Console Forms (Ads, Data Safety, `AD_ID`, Target Audience, IARC) | **MANUAL ACTION REQUIRED** | Full answer guide provided in `05_POLICY/APP_CONTENT_DECLARATIONS.md` |
| Closed Testing (12 testers × 14 days for post-Nov 2023 personal accounts) | **MANUAL ACTION REQUIRED** | Verify account requirement in Play Console |
| Physical Android Device Verification (live UMP/ads, widget pin, TalkBack) | **MANUAL ACTION REQUIRED** | Simulated gateway used in automated suite |
