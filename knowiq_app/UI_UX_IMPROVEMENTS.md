# UI/UX Redesign & Design System Improvements — KnowIQ?

## 1. Visual & Design System Architecture
- **Editorial-Cognitive Studio Palette (`KnowColors` ThemeExtension in `lib/core/theme/app_theme.dart`)**:
  - Replaced hardcoded light-only hexes and generic purple gradients with semantic tokens (`canvas`, `surface`, `surfaceSubtle`, `border`, `borderStrong`, `textPrimary`, `textSecondary`, `primary`, `primarySoft`, `emerald`, `emeraldSoft`, `amber`, `amberSoft`, `danger`, `dangerSoft`, `heroBackground`, `heroForeground`, `shadow`).
  - Supports **Light Mode** (`#F8F9FC` canvas, `#3B46F1` cobalt primary), **Night Dark Mode** (`#0A0D18` canvas, `#6B77FF` primary), and **Comfort Mode (50+)** (17.5sp+ body text, 1.5dp high-contrast borders, 60dp+ touch targets, untimed default).
- **Refined Geometry & Typography**:
  - Clean `10–18dp` corner radii (`BrandTokens`), `1px` architectural borders, diffused ambient shadows, and tabular numeric readability on timers/scores.

## 2. Reusable Interactive Components (`lib/core/widgets/`)
- **`KnowInteractiveSurface` (`know_components.dart`)**: Unified mouse hover highlight, keyboard `FocusNode` 2px focus ring, `SystemMouseCursors.click`, `0.985` tactile press micro-scale, `Material` ink layer (eliminating `DecoratedBox` splash warnings on `ListTile`), and `Tooltip` support.
- **`KnowSurfaceCard` & `KnowPrimaryButton`**: Consistent spacing, loading spinners, disabled opacity states, and zero duplicated card/button styling.
- **`KnowSkeletonBox`**: Lightweight hydration loading skeleton in `_RootRouter` (`lib/main.dart`).
- **`showKnowDialog`**: Smooth 190ms fade + subtle scale modal transition honoring `MediaQuery.disableAnimations`.
- **`QuoCompanion` (`quo_companion.dart`) & `ConfettiBurst` (`confetti_burst.dart`)**: Theme-aware custom vector mascot with battery-friendly finite pulse cycles and Reduce Motion compliance.

## 3. Screen-by-Screen Redesign & Responsive Layouts (`320px` → `1920px+`)
- **Responsive Navigation Shell (`lib/main.dart`)**:
  - `<640px` (Compact Mobile `320px–430px`): Grounded bottom `NavigationBar`.
  - `640px–1023px` (Tablet): Left `NavigationRail`.
  - `>=1024px` (Laptop/Desktop `1280px–1920px+`): Persistent `248px` `_DesktopSidebar` with brand icon, age-band indicator, streak/XP summary, and Dark/Light quick toggle.
- **Neutral Age Gate & Baseline (`age_gate_screen.dart`)**:
  - Split 2-column hero layout on `>=860px`; pinned bottom `Continue` CTA on `320px` compact mobile; `-5 / -1 / +1 / +5` steppers + preset chips + live animated mode preview pill; free `StartingPointResultScreen` with 95% CI range.
- **Home Bento Dashboard (`home_screen.dart`)**:
  - Asymmetric `7:5` 2-column Bento layout on `>=760px`; dark slate Hero Workout card, clickable Daily Mystery Puzzle card, interactive 7-day habit circles, and Try Economy card.
- **Train Cognitive Library (`train_screen.dart`)**:
  - Real-time Search Bar + wrapped Category Filter Chips + responsive 1/2/3-column grid across all 12 unified cognitive fields with domain icons + real Seeded Friend Challenge dialog (`13+` only).
- **Active Question Canvas (`question_canvas_screen.dart` & `shape_cell_canvas.dart`)**:
  - Single polymorphic canvas for all 6 mechanics; desktop keyboard shortcuts (`1–4` select option, `Enter` submits); responsive 2-column options on `>=720px`; sequential 1-by-1 Memory Spotlight; animated live audio equalizer bars; vector matrix shapes.
- **Growth Analytics Studio (`growth_screen.dart`)**:
  - Top 2×2 / 4-column KPI tile row; 2-column desktop layout; 6-week CI trend chart; interactive `Bars / 12-Skill Radar` toggle; Milestones chips; Privacy-safe Share Card.
- **Profile & Governance (`profile_screen.dart`)**:
  - 2-column desktop layout; Comfort/Audio/Theme/Alternate-Icon switches; live Home-Screen Widget Preview + setup guide; honest `Plan & Try Economy` card; In-App Privacy Policy & Data Disclosures dialog; `Erase All Local Profile Data` confirmation.
