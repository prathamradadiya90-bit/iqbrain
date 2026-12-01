/// Single source of truth for KnowIQ? layout scales, breakpoints, assets, and safe copy.
abstract final class BrandTokens {
  // Responsive Breakpoints (dp/px)
  static const double compactBreakpoint = 640.0;
  static const double expandedBreakpoint = 1024.0;
  static const double maxDesktopContentWidth = 1120.0;
  static const double maxMobileColumnWidth = 540.0;

  // 4dp Spacing Scale
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double space2xl = 32.0;

  // Friendly rounded radii matching gamified learning aesthetic
  static const double radiusSm = 10.0;
  static const double radiusMd = 18.0;
  static const double radiusLg = 24.0;

  // Touch Targets & Ad Clearance
  static const double minTouchTarget = 48.0;
  static const double comfortTouchTarget = 60.0;
  static const double adBannerClearance = 16.0;

  // Brand Assets
  static const String primaryLogoAsset = 'assets/images/neon_brainbulb_logo.png';
  static const String altLogoAsset = 'assets/images/glowing_brain_icon.png';

  // Policy-safe plain-language copy
  static const String clinicalDisclaimer =
      'For fun & daily practice — not a medical or IQ test.';
  static const String neutralDismissLabel = 'Cancel';
  static const String welcomeBackMessage =
      'Welcome back! Pick up right where you left off.';
}
