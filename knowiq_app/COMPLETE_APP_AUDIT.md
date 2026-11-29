# Complete Application Audit — KnowIQ? (`com.knowiq.knowiq_app`)

**Audit Date:** 29 November 2026  
**Project Root:** `d:\Downloads\IQ Brain\knowiq_app`  
**Framework & Runtime:** Flutter `3.47.5` (stable), Dart `3.13.4`, Riverpod (`flutter_riverpod: ^3.5.0`), `google_mobile_ads: ^9.2.0`, `shared_preferences: ^2.5.6`, Android Gradle (`compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`)

---

## 1. Architecture & Feature Inventory

| Module / File | Responsibility | Status |
|---|---|---|
| `lib/main.dart` | App entry (`KnowIQApp`), hydration loader (`_RootRouter`), responsive 4-tab shell (`NavigationBar` `<640px`, `NavigationRail` `640–1023px`, `_DesktopSidebar` `>=1024px`) | **PASS** |
| `lib/core/constants/brand_tokens.dart` | Layout breakpoints (`640px`, `1024px`, `1120px`), spacing scale, radii, touch targets (`48dp` / `60dp`), asset paths, policy-safe disclaimers | **PASS** |
| `lib/core/theme/app_theme.dart` | `KnowColors` `ThemeExtension` + typography across Light, Dark, and Comfort 50+ modes | **PASS** |
| `lib/core/widgets/know_components.dart` | `KnowLayout`, `KnowInteractiveSurface` (hover, focus, scale, ink layer), `KnowSurfaceCard`, `KnowPrimaryButton`, `KnowStreakPill`, `ParentalGateDialog`, `KnowAdSafeBox` | **PASS** |
| `lib/core/widgets/quo_companion.dart` | Finite-cycle vector mascot (`QuoMood`: `idle`, `curious`, `celebrate`, `encouraging`) | **PASS** |
| `lib/core/widgets/confetti_burst.dart` | Celebration particle overlay respecting reduced-motion preferences | **PASS** |
| `lib/core/utils/sound_fx_service.dart` / `sound_fx_web.dart` / `sound_fx_stub.dart` | Platform-conditional Web Audio synthesis (`AudioContext`) + safe non-web fallback | **PASS** |
| `lib/core/utils/seeded_rng.dart` | Deterministic Mulberry32 PRNG (`SeededRng`, `hashSeed`, `shuffled`) | **PASS** |
| `lib/features/cognitive_engine/domain/*` | 12-Field taxonomy, 2PL Bayesian EAP + Wilson calibration (`IrtEngine`), 6 procedural generators (Numerical, Matrix, Memory Span, Processing Speed, Spatial Rotation, Two-Phase Paired Recall), JSON-serializable `QuestionItem` | **FIXED** |
| `lib/features/cognitive_engine/data/item_repository.dart` | Unified repository servicing targeted practice (`getItemsForField`), daily workouts (`buildDailyWorkout` with Memory Anchor + Delayed Recall), baseline check (`buildBaselineCheck`), Daily Mystery (`buildDailyMystery`) | **FIXED** |
| `lib/features/app_state/app_controller.dart` | Central Riverpod state notifier, full local `SharedPreferences` JSON persistence, daily/weekly calendar resets, Mistakes Queue spaced repetition (`resolveMistakeItem`), `deleteAllLocalData()` | **FIXED** |
| `lib/features/onboarding/presentation/age_gate_screen.dart` | Neutral `--` Age Gate (`AgeBand`: `unknown`, `<13`, `13–17`, `18–49`, `50+`), Baseline Check intro & `StartingPointResultScreen` | **PASS** |
| `lib/features/home/presentation/home_screen.dart` | Responsive Bento dashboard, Daily Workout launcher, Daily Mystery Puzzle, 7-day habit tracker + custom Daily Goal bar, live async `_BannerAdHost`, Try Economy + Rewarded Try UI | **FIXED** |
| `lib/features/train/presentation/train_screen.dart` | Live search + domain filters + Gentle Pacing 25s switch (locked untimed for Comfort/Youth) + 12-field launcher + real Clipboard Seeded Friend Challenge (`13+`) | **FIXED** |
| `lib/features/growth/presentation/growth_screen.dart` | KPI tiles, 6-week CI trend chart, `Bars / 12-Skill Radar` toggle, Milestones, wired Mistakes Notebook review (`isMistakeReview: true`), Privacy-Safe Clipboard Share Card | **FIXED** |
| `lib/features/profile/presentation/profile_screen.dart` | Accessibility & Comfort toggles, Daily Session Goal (`1/2/3`), Widget preview + guide, honest `Plan & Try Economy`, UMP privacy check, in-app `Privacy Policy & Disclosures`, `Erase All Local Profile Data` | **FIXED** |
| `lib/features/session/presentation/question_canvas_screen.dart` & `widgets/shape_cell_canvas.dart` | Polymorphic quiz canvas across all 6 mechanics, desktop shortcuts (`1–4`, `Enter`), double-tap guard, empty-pool guard, optional non-shaming 25s pace bar, rotated visual spatial canvas | **FIXED** |
| `lib/features/monetization/*` | `AdPolicyGuard` + `AdMobGateway` (`DELAY_APP_MEASUREMENT_INIT = true`, UMP Consent -> `MobileAds.initialize()`, `AgeRestrictedTreatment`) + `SimulatedAdGateway` | **REVIEW REQUIRED** *(test IDs present until Play release)* |
| `android/app/*` | `build.gradle.kts` (`compileSdk = 36`, `targetSdk = 36`, R8 shrinking, conditional `key.properties`), `AndroidManifest.xml`, `KnowIQWidgetProvider.kt`, `proguard-rules.pro` | **FIXED** *(keystore `REVIEW REQUIRED`)* |

---

## 2. Backend & Database Audit Summary
- **Backend APIs:** **NOT APPLICABLE** — KnowIQ? v1.0.0 is an offline-first on-device architecture with zero custom backend servers, zero user login/passwords, and zero external REST API endpoints.
- **Database / Local Persistence:** Local storage uses `SharedPreferences` (`knowiq_profile_v1`, `streak_days`, `done_today`). Initial audit revealed partial persistence gaps (estimates, tiers, mistakes queue, tries, weekly ticks, sound, and calendar rollover resets were not serialized). Resolved via complete JSON serialization and day/week rollover handling (`BUG-01`).

---

## 3. Audit Status Overview
- **Issues Discovered:** `11` code/build/configuration issues + `5` external Play Console/keystore/asset prerequisites.
- **Issues Fixed & Verified in Codebase:** `11` (`0` critical functional runtime bugs remaining in Dart application logic).
- **External Blockers Remaining (`REVIEW REQUIRED`):** Production Android upload keystore (`android/key.properties`), Production AdMob App & Ad Unit IDs, External HTTPS Privacy Policy URL, Play Console declarations (Target Audience, Data Safety, Ads, `AD_ID`, IARC), and replacement of template Android launcher mipmaps with production icon assets.
