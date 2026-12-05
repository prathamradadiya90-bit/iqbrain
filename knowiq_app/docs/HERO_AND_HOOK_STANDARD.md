# KnowIQ? Hero Visual & Magnetic Micro-Hook Standard

Saved as the unified design rule for **Welcome** and **all upcoming KnowIQ? screens** (Flutter `knowiq_app/lib/` + `preview/knowiq_v3_preview.html`).

---

## 1. Black Highlighted Area -> `KnowHeroStage` (Replaces Double-Box Card)

### What We Replaced
- **Old:** Two separate square thumbnails (`knowiq_logo.png` + `hero_3d_iq.png`) crammed side-by-side inside a plain white rounded rectangle.
- **Why It Underperformed:** Split visual attention between two disconnected square badges and felt like a rigid placeholder box instead of an inviting character guide.

### New Standard: Unified Floating Hero Mascot Stage
- **Core Asset:** `assets/images/knowiq_hero_mascot.png` (`1024×1024`, soft-feathered radial alpha vignette matching the official purple-glasses KnowIQ? Brain Genius character + orbiting 3D puzzle cube, lime spark streaks, and lightning bolt).
- **Presentation Rules Across Every Screen:**
  1. **No heavy white card border** around the hero on open gradient backgrounds. Use a soft translucent **Orbital Glow Halo** (`radial-gradient` / `BoxShadow`) behind the character so it floats natively in 3D space.
  2. **Consistent Motion (`KnowFloatingPulse` / `floatBob`):** Gentle ±6px vertical hover (3.2s `ease-in-out`, zero jitter, disabled when `prefers-reduced-motion` is on).
  3. **Hierarchy Sizes:**
     - **Welcome Screen Centerpiece:** `168×168` – `184×184` px circular hero stage.
     - **Onboarding Step Header (`Name`, `Age`, `Calibration`):** `88×88` – `108×108` px compact mascot badge.
     - **Session Complete / Level-Up Celebration:** `128×128` px mascot + trophy pairing.
  4. **Never Stack App Icon Beside Another Photo Box:** `knowiq_logo.png` stays dedicated to the launcher icon, splash screen, and sidebar brand badge (`36–44px`), while `knowiq_hero_mascot.png` acts as the expressive hero guide.

---

## 2. Green Highlighted Area -> Magnetic Couple-of-Words Line (Replaces Spec Paragraph Box)

### What We Replaced
- **Old:** Multi-line bordered overview card (`"10 themed chapters (Jungle, School, College, Hospital, Modern & Cosmic) • 10 units × 10 tasks × 10 questions • 5 hearts (-1 mistake, +1 every 5h & 5 wins) • Max 3 tests / 24h • Male/Female photo-to-cartoon avatars & competitions."`).
- **Why It Underperformed:** Reads like a technical manual, creates instant cognitive fatigue above the CTA, and pushes action down.

### New Standard: Borderless Single-Line Hook (Max 5–7 Words)
- **Rules:** Zero bordered overview box on Welcome. Render as clean, centered single-line body copy (`15px–16px`, muted contrast, 1 short breath of space before `GET STARTED`).

#### Locked Primary Welcome Hook
> **"Play daily puzzles. Watch your IQ rise."** *(7 words)*

*(Short optional variants saved for A/B or localization tone: `"Fun daily puzzles. Smarter every day."` / `"Quick 3D games for sharper thinking."`)*

#### Unified Micro-Hooks for All Upcoming Pages
| Screen | Couple-of-Words Hook Line |
| :--- | :--- |
| **Welcome (Step 0)** | **Play daily puzzles. Watch your IQ rise.** |
| **Name & Gender (Step 1)** | **Meet the brain buddy built for you.** |
| **Age, Language & Country (Step 2)** | **Tuned to your pace and world.** |
| **IQ Calibration (Step 3)** | **Nine skills. One clear starting score.** |
| **Home / Daily Quest** | **Small daily wins build sharpest minds.** |
| **Growth / Friends / Me** | **Track every leap in your thinking.** |

---

## 3. Ready-to-Use Implementation Targets
Once confirmed by the user, apply this exact pair (`assets/images/knowiq_hero_mascot.png` + `"Play daily puzzles. Watch your IQ rise."`) cleanly across:
1. `knowiq_app/lib/core/constants/brand_tokens.dart` (`welcomeHeroMascotAsset`, `welcomeSubline`)
2. `knowiq_app/lib/features/onboarding/presentation/age_gate_screen.dart` (Step 0 Hero + hook copy; remove `overview` spec box)
3. `knowiq_app/lib/core/l10n/app_strings.dart` (clean short localized hooks replacing technical multi-sentence blurbs)
4. `knowiq_app/preview/knowiq_v3_preview.html` (Welcome screen + `BASE_EN` / `OVERVIEWS` cleanup)
5. All upcoming Growth, Friends, Sound Suite, Calibration, and Competition celebration headers.
