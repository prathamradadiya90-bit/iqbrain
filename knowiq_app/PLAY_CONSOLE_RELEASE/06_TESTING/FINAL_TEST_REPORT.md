# Final Test Report — KnowIQ? (`v1.0.0+2`)

**Date:** 29 November 2026  
**Environment:** Windows x64, Flutter `3.47.5`, Dart `3.13.4`, Android SDK `android-36`, Android NDK `28.2.13676358`, Chromium via Playwright

| Check / Suite | Scope | Executed? | Result | Status |
|---|---|---|---|---|
| `flutter analyze` | All Dart source & test files (`lib/`, `test/`) | Yes | `No issues found!` (`0` errors, `0` warnings) | **PASS** |
| `test/ad_policy_guard_test.dart` (3 tests) | Age-band ad routing (`<13`/`unknown` block, `13–17` teen rules, `18+` cap & quiz isolation) | Yes | `3 / 3 passed` | **PASS** |
| `test/cognitive_engine_test.dart` (11 tests) | 12-field baseline (`24` items), Daily Mystery determinism, Tiers 1–5 procedural generators + Spatial Rotation, Two-phase Memory Anchor + Delayed Recall (`10` items), 2PL IRT monotonicity & SE convergence, Wilson band, Mulberry32 + 30-day exclusion, JSON visual roundtrip, full `AppController` restart persistence, skipped-baseline zero-XP fix, Daily Mystery zero-try fix, Mistake queue resolution & local wipe | Yes | `11 / 11 passed` | **PASS** |
| `test/widget_flow_test.dart` (6 tests) | `320×640` Compact Mobile E2E, `768×1024` Tablet `NavigationRail`, `1920×1080` Desktop Sidebar + Search + Dark Mode, `390×844` Under-13 safety + untimed lock, `390×844` Daily Goal (`2/day`) + 25s Pacing Spatial Rotation session + timer disposal, `QuestionCanvasScreen` empty-items guard | Yes | `6 / 6 passed` | **PASS** |
| Playwright Headless Visual Audit | `390×844`, `540×960` (`9:16`), and `1440×900` Light/Dark rendered screenshots (`0` console errors/warnings) | Yes | Inspected & fixed glyph/nav/color bugs | **PASS** |
| Live Physical Android Hardware Checks | Live AdMob UMP dialog + live AdMob fill, Android 8.0+ widget pin, TalkBack, `200%` OS font scale | **No** *(no physical Play-certified device/prod AdMob IDs on host)* | Deferred to publisher device | **MANUAL ACTION REQUIRED** |
