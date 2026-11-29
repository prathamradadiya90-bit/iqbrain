# Testing & Quality Verification Report — KnowIQ? (`com.knowiq.knowiq_app`)

**Date:** 29 November 2026  
**Environment:** Windows x64, Flutter `3.47.5` (stable), Dart `3.13.4`, Android SDK `android-36`, Android NDK `28.2.13676358`

---

## 1. Automated Static Analysis & Regression Tests (Executed & Verified)

| Suite / Tool | Scope Covered | Result | Status |
|---|---|---|---|
| `flutter analyze` | Full Dart codebase (`lib/` + `test/`) | `No issues found!` (`0` errors, `0` warnings, `0` lints) | **PASS** |
| `test/ad_policy_guard_test.dart` (3 tests) | `<13` & `unknown` ad SDK suppression, `13–17` parental gate & rewarded block, `18+` cap (`5/day`) & active-puzzle ad block | `3/3 passed` | **PASS** |
| `test/cognitive_engine_test.dart` (11 tests) | 12-field baseline (`24` items), Daily Mystery determinism, Tiers 1–5 procedural generators (incl. Spatial Rotation), Paired Memory Anchor + Delayed Recall (`10` items), 2PL IRT monotonicity & SE convergence, Wilson tier band, Mulberry32 shuffle + 30-day exclusion, `QuestionItem` JSON visual roundtrip, full `AppController` restart persistence + skipped-baseline zero-XP fix + Daily Mystery zero-try fix + Mistake resolution + local wipe | `11/11 passed` | **PASS** |
| `test/widget_flow_test.dart` (6 tests) | `320×640` Compact Mobile (`--` Age Gate, skip, `NavigationBar`, Growth/Radar/Milestones, Train filters, Privacy disclosures, Data Erasure, Question Canvas `1/10`), `768×1024` Tablet (`NavigationRail`), `1920×1080` Desktop (`_DesktopSidebar`, Dark mode, Search), `390×844` Under-13 Youth protection (zero ads, hidden 13+ social, locked untimed pacing), `390×844` Adult Daily Goal customization (`2 / day`) + 25s Gentle Pacing Spatial Rotation session + timer disposal, `QuestionCanvasScreen` empty-items guard | `6/6 passed` | **PASS** |
| **TOTAL AUTOMATED TESTS** | **`flutter test`** | **`20 / 20 passed, 0 failed, 0 skipped`** | **PASS** |

---

## 2. Build Verification Results (Executed & Verified)

| Build Target | Command | Output Artifact & Result | Status |
|---|---|---|---|
| **Android Release APK (R8)** | `flutter build apk --release` | `√ Built build\app\outputs\flutter-apk\app-release.apk` (`58,555,203` bytes / `55.8MB` in `22.9s`); merged manifest `minSdk=24`, `targetSdk=36` verified. Signed with debug fallback pending `android/key.properties`. | **PASS** *(keystore `REVIEW REQUIRED`)* |
| **Android Release App Bundle** | `flutter build appbundle --release` | Built `build\app\outputs\bundle\release\app-release.aab` (`59,235,672` bytes); Flutter CLI printed symbol-stripping warning (`Release app bundle failed to strip debug symbols from native libraries`) due to local NDK alignment; debug fallback signing active without `android/key.properties`. | **REVIEW REQUIRED** *(symbol strip + keystore)* |
| **Web Production Bundle** | `flutter build web` | `√ Built build\web` (Wasm dry-run succeeded, `110.7s`); actively served locally at `http://localhost:8765`. | **PASS** |

---

## 3. Manual / Device Scenarios Requiring Physical Hardware Before Store Launch
- Live AdMob UMP Consent dialog (`EEA` & `US State`) + real `BannerAd` & `RewardedAd` playback on physical Android/iOS devices (`SimulatedAdGateway` used in headless tests): **REVIEW REQUIRED**.
- Android 8.0+ Home-Screen Widget pinning & tap behavior (`KnowIQWidgetProvider.kt`) on physical hardware: **REVIEW REQUIRED**.
- TalkBack / VoiceOver screen-reader navigation & `200%` OS system font scale audit: **REVIEW REQUIRED**.
- Headless browser visual & responsive screenshot audit executed via **Playwright** (`http://127.0.0.1:8765`) at Mobile (`390×844` Light & Dark) and Desktop (`1440×900` Dark): **PASS** (`0` console errors, `0` warnings). Verified Neutral Age Gate, Baseline Snapshot, Home Bento, Session Question Canvas, Growth Trajectory empty state, Profile Settings, and NavigationBar active icon contrast after post-audit fixes.
- Remaining physical-device manual checks before Play Console upload (**REVIEW REQUIRED**): Live AdMob UMP consent + SDK ads, Android 8.0+ home-screen widget pin (`KnowIQWidgetProvider`), TalkBack/VoiceOver screen-reader sweep, and `200%` OS system font scale.
