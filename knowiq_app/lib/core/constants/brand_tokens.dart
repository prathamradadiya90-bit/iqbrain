/// Single source of truth for KnowIQ? layout scales, breakpoints, brand copy, and tokens (v3.0).
abstract final class BrandTokens {
  // Responsive Breakpoints (dp/px)
  static const double compactBreakpoint = 640.0;
  static const double expandedBreakpoint = 1024.0;
  static const double maxDesktopContentWidth = 1160.0;
  static const double maxMobileColumnWidth = 560.0;

  // Spacing Scale: 4, 8, 12, 16, 24, 32, 48 px (Section 13.2)
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double space2xl = 32.0;
  static const double space3xl = 48.0;

  // Shape Language Radii (Section 13.1)
  static const double radiusSm = 12.0; // Small buttons & inputs (12-16)
  static const double radiusMd = 16.0; // Cards & option tiles (16-24)
  static const double radiusLg = 20.0; // Primary raised buttons & large cards
  static const double radiusXl = 28.0; // Bottom sheets & feedback panel (24-32)
  static const double radiusPill = 999.0; // Chips & tags

  // Touch Targets & Ad Clearance (Section 14 & 15.2)
  static const double minTouchTarget = 48.0;
  static const double comfortTouchTarget = 60.0;
  static const double adBannerClearance = 20.0;

  // Brand Assets (v3.0 Brain Genius Mascot & Launcher Icon)
  static const String primaryLogoAsset = 'assets/images/knowiq_logo.png';
  static const String heroMascotAsset = 'assets/images/knowiq_hero_mascot.png';
  static const String squareLogoAsset = 'assets/images/knowiq_logo_square.png';
  static const String altLogoAsset = 'assets/images/knowiq_logo.png';

  // Core Taglines & Honest Non-Clinical Copy (Section 2, 3.4, 6.2, 7.3, 10.4)
  static const String brandName = 'KnowIQ?';
  static const String handleName = 'KnowIQ';
  static const String tagline =
      'Practice daily puzzles. Track your cognitive progress.';
  static const String welcomeHeadline = 'Train your thinking in 2 minutes a day';
  static const String welcomeSubline =
      'Practice daily puzzles. Track your cognitive progress.';
  static const String dailyExcitementHook = 'Level Up Daily!';
  static const String baselineTitle = "Let's find your starting point.";
  static const String clinicalDisclaimer =
      'KnowIQ? provides cognitive practice activities for learning and entertainment. Results represent performance within the application and are not a clinical assessment, standardized IQ measurement, medical diagnosis, or guarantee of improved intelligence.';
  static const String betaScoreLabel = 'Practice Index (beta)';
  static const String coachDisclaimer =
      'Step-by-step puzzle explanations only — never medical or psychological diagnosis.';
  static const String neutralDismissLabel = 'Not now';
  static const String welcomeBackMessage =
      'Welcome back. Your progress is still here.';
}
