# UI/UX & Design System Audit — KnowIQ? (`com.knowiq.knowiq_app`)

**Audit Date:** 29 November 2026  
**Design System:** Editorial-Cognitive Studio (`KnowColors` `ThemeExtension` in `lib/core/theme/app_theme.dart` + `KnowLayout` & `KnowComponents` in `lib/core/widgets/know_components.dart`)

---

## 1. Screen-by-Screen UI/UX Audit Matrix

| Screen / Component | Visual Hierarchy & Theme | Responsiveness (`320px–1920px`) | Accessibility & States | Audit Status |
|---|---|---|---|---|
| **Global Theme & Tokens** (`app_theme.dart`, `brand_tokens.dart`) | Light (`#F8F9FC`), Night Dark (`#0A0D18`), Comfort 50+ (`>=17.5sp` body, `1.5dp` borders). Zero excessive gradients. | `compact <640px`, `tablet 640–1023px`, `expanded >=1024px`, `maxDesktopContentWidth = 1120dp`. | `minTouchTarget = 48dp`, `comfortTouchTarget = 60dp`, contrast tokens verified. | **PASS** |
| **App Shell & Skeleton** (`lib/main.dart`) | Grounded bottom `NavigationBar` (`<640px`), `NavigationRail` (`640–1023px`), `_DesktopSidebar` (`>=1024px`). | Verified across `320×640`, `390×844`, `768×1024`, `1920×1080` with 0 overflows. | `KnowSkeletonBox` hydration loader; respects `MediaQuery.disableAnimations`. | **PASS** |
| **Neutral Age Gate & Baseline** (`age_gate_screen.dart`) | Clean `--` neutral load state, animated mode preview pill, 2-col desktop split / sticky mobile bottom CTA. | Tested cleanly at `320px`, `390px`, `768px`, `1920px`. | Explicit `Semantics(label: ...)` on age readout and tooltipped steppers. | **PASS** |
| **Home Bento Dashboard** (`home_screen.dart`) | Asymmetric `7:5` Bento on desktop/tablet; stacked cards on mobile; live Daily Goal bar + 7-day habit circles. | Verified zero overflow on `320×640` and `390×844`. | Dynamic `_BannerAdHost` renders only when live SDK ad loads (18+ free only). | **PASS** |
| **Train Field Library** (`train_screen.dart`) | Real-time search + wrapped category chips + Gentle Pacing 25s switch + 1/2/3-col grid of all 12 fields. | `Wrap` chips prevent horizontal clipping at `320px`; `1/2/3` responsive grid columns. | Clear search tooltip; Comfort 50+ / Youth lock explanation on pacing toggle. | **PASS** |
| **Question Canvas & Spatial Visuals** (`question_canvas_screen.dart`, `shape_cell_canvas.dart`) | Polymorphic template for 6 mechanics; rotated stimulus & 2×2 vector tiles for Spatial Rotation; animated audio equalizer bars; non-shaming optional 25s pace bar. | Responsive `1` or `2`-column option grid (`>=720px`); `SingleChildScrollView` prevents small-screen overflow. | Keyboard shortcuts (`1–4`, `Enter`); finite-cycle confetti & Quo animations; empty-list fallback card. | **PASS** |
| **Growth Analytics Studio** (`growth_screen.dart`) | 2×2 / 4-col KPI tiles, 6-week CI trend painter, `Bars / 12-Skill Radar` toggle, Milestones, Mistakes Notebook, Copyable Privacy-Safe Share Card. | Clean 2-col split `>=860px`; single column with `Wrap` chips below. | Non-clinical 95% uncertainty band disclaimer (`BrandTokens.clinicalDisclaimer`). | **PASS** |
| **Profile & Settings** (`profile_screen.dart`) | 2-col desktop layout, Comfort/Sound/Dark/Icon switches, `1 / 2 / 3` Daily Goal selector, Widget Preview + Guide, Privacy Disclosures, Local Data Erasure. | Verified cleanly at `320×640` and `390×844`. | Parental math gate protects age-band changes for teen/child profiles; destructive action confirmation modal. | **PASS** |

---

## 2. Visual Verification & Improvements Implemented
1. Executed full Playwright Chromium screenshot audit (`390×844` Mobile Light/Dark & `1440×900` Desktop Dark, `0` console errors/warnings).
2. Eliminated generic AI template patterns: replaced cool blurple + bouncing floating gradient orb (`QuoCompanion`) and fabricated `W1–W6` stats (`AppController`) with a **Warm Alabaster Paper (`#F7F5F0`) / Observatory Charcoal (`#0D0F14`) & Prussian Cobalt (`#1F3A8A`)** instrument system, hairline `KnowSectionHeader` groupings, and real-only session trajectory plotting (`Measured Index Trajectory` empty state until 2 real sessions exist).
3. Caught and fixed from live screenshots:
   - Missing Unicode arrow/glyph tofu boxes (`→`, `↔`, `✦`, `❖`, `┐`) in Web fonts -> replaced with clean typographic separators and multi-line pair alignment.
   - Invisible white selected `NavigationBar` icon on `#EAEEF9` indicator pill -> added explicit `NavigationBarThemeData` & `NavigationRailThemeData` icon themes.
   - Emerald `secondaryContainer` clashing with Sapphire `primary` on `SegmentedButton` (`Bars/Radar`, `1/2/3 / day`) and steppers -> harmonized `ColorScheme` & `SegmentedButtonThemeData` and unified `-5 / - / + / +5` controls.
   - Balanced mobile empty lower canvas on `AgeGateScreen` & `BaselineIntroAndResultScreen` with concise safeguard note & numbered `01 / 02 / 03` protocol list.

---

## 3. Remaining Visual / Design Assets Requiring External Action
- **`REVIEW REQUIRED` — Adaptive Launcher Icons (`android/app/src/main/res/mipmap-*/ic_launcher.png`):** Flutter's default template launcher icons (`~442–1443 bytes`) are still active on Android mipmaps even though `Neon IQ Brainbulb Logo.png` and `Glowing Brain IQ App Icon.png` are bundled in Flutter `assets/images/`. Replace Android launcher mipmaps using Android Studio Image Asset Studio before store release.
- **`REVIEW REQUIRED` — TalkBack / VoiceOver & 200% OS Font Scale Testing:** Requires physical Android/iOS accessibility verification.
