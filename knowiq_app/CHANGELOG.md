# Changelog — KnowIQ? (`com.knowiq.knowiq_app`)

## [1.0.0+2] — 2026-12-06
### Added
- Interactive **Reverse Sequence Builder** (`QuestionMechanic.reverseOrder`) with numbered slots, Undo, Reset, and deterministic pool shuffling.
- Optional active-recall typing toggle and live `?` preview for `QuestionMechanic.numberSeries`.
- Contextual first-time per-mechanic exercise tips (`seenMechanicTips` persistence) with skip & replay support (`Reset Exercise Tips` in Profile).
- `SessionShuffler` mechanic diversity interleaving (`diversifyMechanicSequence`) with single-mechanic fallback.
- Equivalent non-memorization Mistake Review variations (`ItemRepository.buildEquivalentMistakeReview`) plus read-only Learning History & Explanations sheet in `GrowthScreen`.
- Enriched session completion breakdown (accuracy %, skills practiced, exercise formats completed, and non-clinical practice note).
- Comprehensive automated QA suites (`interactive_practice_qa_test.dart`, `bank_and_engine_stress_test.dart`, `production_release_qa_test.dart`) totaling `76 / 76` passing tests.

### Changed & Fixed
- Replaced IQ-rise taglines (`BrandTokens.tagline`, `AppStrings`, `AgeGateScreen`, `HomeScreen`) with honest non-clinical cognitive practice framing.
- Replaced unbacked `$4.16/mo` demo unlock toggle in `PremiumPlansScreen` with an honest **Free Practice Plan** overview.
- Removed static hardcoded `"SPONSORED"` wait-screen card from `_SessionSummaryScreen`.
- Replaced fabricated `% gain` formulas on `GrowthScreen` with real stored accuracy and per-skill attempt counts.
- Hardened `AdMobGateway` (`canRequestAds()` verification, `AgeBand.unknown` suppression, concurrent init/preload guards, safe exception handling).
- Fixed `AppState.recommendedField` unmodifiable-list `.sort()` crash when interests are empty/unmatched.
- Fixed `320×568` + `2.0x` text-scale overflows in `ProfileScreen` and `QuestionCanvasScreen`.
- Removed `~3.27 MB` of unreferenced image assets from `pubspec.yaml` bundle list.
