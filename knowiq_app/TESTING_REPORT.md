# Testing & Quality Verification Report — KnowIQ? (`com.knowiq.knowiq_app`)

**Date:** 6 December 2026  
**Environment:** Windows x64, Flutter `3.47.5` (stable), Dart `3.13.4`, Android SDK `android-36`, Android NDK `28.2.13676358`

---

## 1. Automated Verification Results (Executed After Final Code Edits)

| Suite / Command | Scope | Result | Status |
|---|---|---|---|
| `flutter analyze --no-pub` | Full `lib/` + `test/` | `0` errors (`33` pre-existing info/warning lints; exit code `1` due to lint warnings) | **PASS (0 errors)** |
| `test/ad_policy_guard_test.dart` | Age bands (`unknown`, `<13`, `13-17`, `18+`, `50+`), rewarded caps, banner rules | `4 / 4 passed` | **PASS** |
| `test/bank_and_engine_stress_test.dart` | All `4,860` bank items (`2,700` static + `2,160` hybrid), `8,000` procedural seeds (`1,000` × 8 generators), IRT/Elo adaptive patterns, equivalent mistake review | `11 / 11 passed` | **PASS** |
| `test/cognitive_engine_test.dart` | Starter Check, Daily Puzzle, generators, IRT/Elo, persistence, quests/duels/frames | `13 / 13 passed` | **PASS** |
| `test/curriculum_and_localization_test.dart` | 195 countries, 17 languages, 10-chapter curriculum, avatar config, expeditions | `6 / 6 passed` | **PASS** |
| `test/interactive_practice_qa_test.dart` | `SessionShuffler` diversity + fallback, `reverseOrder` builder, `matchingPairs` 1-to-1 bijection, `numberSeries` typing + double-tap guard, `wordFluencyTyping` normalization, `320×640` `1.4x` text scale, tip persistence | `9 / 9 passed` | **PASS** |
| `test/portrait_story_test.dart` | Photo cartoon transform & share card widget | `2 / 2 passed` | **PASS** |
| `test/production_release_qa_test.dart` | Corrupt JSON & nulls, `recommendedField` empty tags, `deleteAllLocalData`, midnight/month/year/leap-year rollovers, claims & Free Plan honesty, `GrowthScreen` real metrics, `320×568`–`768×1024` at `2.0x` textScale, 60-step seeded Monkey test | `14 / 14 passed` | **PASS** |
| `test/v2_engagement_qa_test.dart` | Daily quests (`64`), `RewardEngine` anti-exploit, 6 tactile puzzle families (`180` seeds), collectibles, Day-1 adaptive curve, drawer & friends | `7 / 7 passed` | **PASS** |
| `test/widget_flow_test.dart` | `320×640`, `768×1024`, `1920×1080`, `<13` private mode, empty guard, reduced motion, Big Text, localization, mascot loader, tactile rotation | `10 / 10 passed` | **PASS** |
| **TOTAL (`flutter test --no-pub --concurrency=1`)** | **Full 9-file automated suite** | **`76 / 76 passed, 0 failed, 0 skipped`** | **PASS** |

---

## 2. Build & Binary Verification
- **`flutter build appbundle --release`:** Gradle `bundleRelease` built `build/app/outputs/bundle/release/app-release.aab` (`67,021,276` bytes / `63.9 MB`) with R8 minification, resource shrinking, and ` material-icons` tree-shaking (`98.5%` reduction).
- **Failure / Blocker:** Flutter CLI native symbol stripping failed (`Release app bundle failed to strip debug symbols from native libraries`) because `cmdline-tools` / Android licenses are missing in `flutter doctor`, and `android/key.properties` is absent (debug signing fallback).
- **16 KB Page Size Binary Check:** Verified all 64-bit `.so` files in `base/lib/arm64-v8a/` and `base/lib/x86_64/` (`libapp.so`, `libflutter.so`, `libdartjni.so`, `libdatastore_shared_counter.so`) have `PT_LOAD` alignment `>= 16384` (`16KB_OK=True`).

---

## 3. Unexecuted / External Verification
- Physical Android device / 16 KB emulator runtime install & TalkBack sweep: **Not executed** (no physical device or Android emulator attached in test environment).
- Live AdMob UMP consent form & real ad impression/reward callbacks: **Not executed** (`SimulatedAdGateway` used in headless tests; production AdMob IDs not yet configured).
