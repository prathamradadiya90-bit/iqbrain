/// Single source of truth for KnowIQ? layout scales, breakpoints, brand copy, and tokens.
abstract final class BrandTokens {
  // Responsive Breakpoints (dp/px)
  static const double compactBreakpoint = 640.0;
  static const double expandedBreakpoint = 1024.0;
  static const double maxDesktopContentWidth = 1160.0;
  static const double maxMobileColumnWidth = 560.0;

  // 4dp Spacing Scale
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double space2xl = 32.0;
  static const double space3xl = 40.0;

  // Modern Friendly-Productivity Radii
  static const double radiusSm = 10.0;
  static const double radiusMd = 14.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 26.0;

  // Touch Targets & Ad Clearance
  static const double minTouchTarget = 48.0;
  static const double comfortTouchTarget = 60.0;
  static const double adBannerClearance = 16.0;

  // Brand Assets (used by KnowLogo alongside custom vector fallbacks)
  static const String primaryLogoAsset = 'assets/images/smart_brain_learner_icon.png';
  static const String altLogoAsset = 'assets/images/glowing_brain_icon.png';

  // Core Taglines & Honest Non-Clinical Copy
  static const String brandName = 'KnowIQ?';
  static const String tagline = 'Small challenges. Visible progress.';
  static const String welcomeHeadline = 'Your mind has more to explore.';
  static const String baselineTitle = "Let's discover your thinking strengths.";
  static const String clinicalDisclaimer =
      'Personal practice snapshot & thinking growth — not a clinical or validated IQ test.';
  static const String coachDisclaimer =
      'AI Brain Coach provides step-by-step puzzle explanations only—never medical or psychological diagnosis.';
  static const String neutralDismissLabel = 'Cancel';
  static const String welcomeBackMessage =
      'Your next challenge is ready whenever you are.';
}
