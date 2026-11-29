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

  // Refined Architectural Radii (crisp, non-bubbly)
  static const double radiusSm = 6.0;
  static const double radiusMd = 10.0;
  static const double radiusLg = 12.0;

  // Touch Targets & Ad Clearance
  static const double minTouchTarget = 48.0;
  static const double comfortTouchTarget = 60.0;
  static const double adBannerClearance = 16.0;

  // Brand Assets
  static const String primaryLogoAsset = 'assets/images/neon_brainbulb_logo.png';
  static const String altLogoAsset = 'assets/images/glowing_brain_icon.png';

  // Policy-safe growth mindset copy (FTC Lumosity & India CCPA Dark Patterns compliant)
  static const String clinicalDisclaimer =
      'Practice estimate for personal tracking — not a clinical or certified IQ test.';
  static const String neutralDismissLabel = 'Not now';
  static const String welcomeBackMessage =
      'Welcome back. Your progress and mistakes notebook are right here.';
}
