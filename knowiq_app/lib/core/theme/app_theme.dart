import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../features/monetization/domain/ad_policy_guard.dart';

/// Semantic KnowIQ? color tokens across v3.0 Lavender Mist Light, Night Purple Dark, and High-Contrast modes.
@immutable
class KnowColors extends ThemeExtension<KnowColors> {
  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary; // Electric Violet #5C11ED
  final Color primarySoft; // Soft Lavender
  final Color secondary; // Lime #CEF818
  final Color secondaryInk; // Night Purple #1E0B5C
  final Color orchid; // Orchid #B455FC
  final Color orchidSoft;
  final Color coral; // Warm Coral
  final Color coralSoft;
  final Color mutedBlue;
  final Color warmYellow;
  final Color lightMint; // Pale Lime #EFFCA8
  final Color emerald;
  final Color emeraldSoft;
  final Color amber; // Review & Energy Orange #FF9F43
  final Color amberSoft;
  final Color danger; // Gentle Miss Ink #7A1235
  final Color dangerSoft; // Gentle Miss Rose #FFE3EC
  Color get errorSoft => dangerSoft;
  final Color locked; // Disabled / Locked #D9D2EE
  final Color heroBackground; // Night Purple #1E0B5C
  final Color heroForeground;
  final Color shadow;

  const KnowColors({
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.primarySoft,
    required this.secondary,
    required this.secondaryInk,
    required this.orchid,
    required this.orchidSoft,
    required this.coral,
    required this.coralSoft,
    required this.mutedBlue,
    required this.warmYellow,
    required this.lightMint,
    required this.emerald,
    required this.emeraldSoft,
    required this.amber,
    required this.amberSoft,
    required this.danger,
    required this.dangerSoft,
    required this.locked,
    required this.heroBackground,
    required this.heroForeground,
    required this.shadow,
  });

  static const light = KnowColors(
    canvas: Color(0xFFF5F0FF), // Lavender mist
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEBE4FA),
    border: Color(0xFFDCD3F2),
    borderStrong: Color(0xFFBEB0E4),
    textPrimary: Color(0xFF1E0B5C), // Night purple
    textSecondary: Color(0xFF5B4C9A), // Muted violet
    primary: Color(0xFF5C11ED), // Electric violet
    primarySoft: Color(0xFFEDE4FF),
    secondary: Color(0xFFCEF818), // Lime
    secondaryInk: Color(0xFF1E0B5C), // Night purple on Lime
    orchid: Color(0xFFB455FC), // Soft accent Orchid
    orchidSoft: Color(0xFFF4E6FF),
    coral: Color(0xFFFF6B57),
    coralSoft: Color(0xFFFFEFEA),
    mutedBlue: Color(0xFF4E8DF5),
    warmYellow: Color(0xFFF6C945),
    lightMint: Color(0xFFEFFCA8), // Pale lime soft highlight
    emerald: Color(0xFF128C63),
    emeraldSoft: Color(0xFFE2F6EE),
    amber: Color(0xFFFF9F43), // Review and energy orange
    amberSoft: Color(0xFFFFF1DF),
    danger: Color(0xFF7A1235), // Gentle miss ink (WCAG ~8.9:1 on rose)
    dangerSoft: Color(0xFFFFE3EC), // Gentle miss rose
    locked: Color(0xFFD9D2EE), // Disabled and locked
    heroBackground: Color(0xFF1E0B5C), // Night purple
    heroForeground: Color(0xFFFEFBED), // Warm cream
    shadow: Color(0x141E0B5C),
  );

  static const dark = KnowColors(
    canvas: Color(0xFF14083D), // Deep night purple
    surface: Color(0xFF1E0B5C), // Night purple
    surfaceSubtle: Color(0xFF2B1775),
    border: Color(0xFF3A248A),
    borderStrong: Color(0xFF543BA8),
    textPrimary: Color(0xFFFEFBED), // Warm cream
    textSecondary: Color(0xFFC5B9EC),
    primary: Color(0xFF8E5CFF),
    primarySoft: Color(0xFF2B1775),
    secondary: Color(0xFFCEF818), // Lime
    secondaryInk: Color(0xFF1E0B5C),
    orchid: Color(0xFFB455FC),
    orchidSoft: Color(0xFF351B6B),
    coral: Color(0xFFFF9380),
    coralSoft: Color(0xFF3B2223),
    mutedBlue: Color(0xFF6BA3FF),
    warmYellow: Color(0xFFFFD666),
    lightMint: Color(0xFF253512),
    emerald: Color(0xFF34C993),
    emeraldSoft: Color(0xFF14352A),
    amber: Color(0xFFFF9F43),
    amberSoft: Color(0xFF332312),
    danger: Color(0xFFFFB3C9),
    dangerSoft: Color(0xFF4A182B),
    locked: Color(0xFF3B2C78),
    heroBackground: Color(0xFF2B1775),
    heroForeground: Color(0xFFFEFBED),
    shadow: Color(0x33000000),
  );

  @override
  KnowColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? primarySoft,
    Color? secondary,
    Color? secondaryInk,
    Color? orchid,
    Color? orchidSoft,
    Color? coral,
    Color? coralSoft,
    Color? mutedBlue,
    Color? warmYellow,
    Color? lightMint,
    Color? emerald,
    Color? emeraldSoft,
    Color? amber,
    Color? amberSoft,
    Color? danger,
    Color? dangerSoft,
    Color? locked,
    Color? heroBackground,
    Color? heroForeground,
    Color? shadow,
  }) {
    return KnowColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      secondary: secondary ?? this.secondary,
      secondaryInk: secondaryInk ?? this.secondaryInk,
      orchid: orchid ?? this.orchid,
      orchidSoft: orchidSoft ?? this.orchidSoft,
      coral: coral ?? this.coral,
      coralSoft: coralSoft ?? this.coralSoft,
      mutedBlue: mutedBlue ?? this.mutedBlue,
      warmYellow: warmYellow ?? this.warmYellow,
      lightMint: lightMint ?? this.lightMint,
      emerald: emerald ?? this.emerald,
      emeraldSoft: emeraldSoft ?? this.emeraldSoft,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      locked: locked ?? this.locked,
      heroBackground: heroBackground ?? this.heroBackground,
      heroForeground: heroForeground ?? this.heroForeground,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  KnowColors lerp(ThemeExtension<KnowColors>? other, double t) {
    if (other is! KnowColors) return this;
    return KnowColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryInk: Color.lerp(secondaryInk, other.secondaryInk, t)!,
      orchid: Color.lerp(orchid, other.orchid, t)!,
      orchidSoft: Color.lerp(orchidSoft, other.orchidSoft, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      coralSoft: Color.lerp(coralSoft, other.coralSoft, t)!,
      mutedBlue: Color.lerp(mutedBlue, other.mutedBlue, t)!,
      warmYellow: Color.lerp(warmYellow, other.warmYellow, t)!,
      lightMint: Color.lerp(lightMint, other.lightMint, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      locked: Color.lerp(locked, other.locked, t)!,
      heroBackground: Color.lerp(heroBackground, other.heroBackground, t)!,
      heroForeground: Color.lerp(heroForeground, other.heroForeground, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension KnowColorsContext on BuildContext {
  KnowColors get kc =>
      Theme.of(this).extension<KnowColors>() ?? KnowColors.light;
}

/// Material 3 Theme builder supporting Light, Dark, Comfort, High-Contrast,
/// 7 Age Tiers, and script-matched typography (Mukta Vaani / Mukta / Noto Sans / Plus Jakarta Sans).
abstract final class AppTheme {
  static String? fontFamilyForLanguage(String languageCode) {
    return switch (languageCode) {
      'gu' => GoogleFonts.muktaVaani().fontFamily,
      'hi' || 'mr' => GoogleFonts.mukta().fontFamily,
      'ta' => GoogleFonts.muktaMalar().fontFamily,
      'bn' => GoogleFonts.notoSansBengali().fontFamily,
      'te' => GoogleFonts.notoSansTelugu().fontFamily,
      'kn' => GoogleFonts.notoSansKannada().fontFamily,
      'or' => GoogleFonts.notoSansOriya().fontFamily,
      'ml' => GoogleFonts.notoSansMalayalam().fontFamily,
      'ar' || 'ur' => GoogleFonts.notoSansArabic().fontFamily,
      'zh' => GoogleFonts.notoSansSc().fontFamily,
      _ => GoogleFonts.plusJakartaSans().fontFamily,
    };
  }

  static TextTheme applyLanguageFont(TextTheme base, String languageCode) {
    final family = fontFamilyForLanguage(languageCode);
    if (family == null) return base;
    return base.apply(fontFamily: family);
  }

  static Color _accessiblePrimary(Color accent, bool isDark) {
    var hsl = HSLColor.fromColor(accent);
    if (!isDark) {
      // Ensure >= 4.6:1 contrast against white (#FFFFFF) surfaces and onPrimary text.
      for (var i = 0; i < 16; i++) {
        final col = hsl.toColor();
        final cr = 1.05 / (col.computeLuminance() + 0.05);
        if (cr >= 4.6 || hsl.lightness <= 0.18) return col;
        hsl = hsl.withLightness((hsl.lightness - 0.035).clamp(0.18, 0.95));
      }
    } else {
      // Ensure >= 4.6:1 contrast against dark card surface (#1E0B5C).
      final darkSurfaceLum = KnowColors.dark.surface.computeLuminance();
      for (var i = 0; i < 16; i++) {
        final col = hsl.toColor();
        final cr = (col.computeLuminance() + 0.05) / (darkSurfaceLum + 0.05);
        if (cr >= 4.6 || hsl.lightness >= 0.88) return col;
        hsl = hsl.withLightness((hsl.lightness + 0.04).clamp(0.2, 0.88));
      }
    }
    return hsl.toColor();
  }

  static Color _contrastingInk(Color bg, KnowColors c) =>
      bg.computeLuminance() > 0.179 ? c.secondaryInk : Colors.white;

  static ThemeData build({
    required Brightness brightness,
    required bool comfortMode,
    bool highContrast = false,
    AgeTier ageTier = AgeTier.adult,
    String languageCode = 'en',
    Color? accentOverride,
  }) {
    final isDark = brightness == Brightness.dark;
    var c = isDark ? KnowColors.dark : KnowColors.light;
    if (accentOverride != null) {
      final safePrimary = _accessiblePrimary(accentOverride, isDark);
      c = c.copyWith(
        primary: safePrimary,
        primarySoft: safePrimary.withValues(alpha: isDark ? 0.24 : 0.13),
      );
    }
    final onPrimaryInk = _contrastingInk(c.primary, c);
    if (highContrast) {
      c = c.copyWith(
        border: c.borderStrong,
        textSecondary: c.textPrimary,
      );
    }

    final scale = ageTier.fontScale;
    final bodySize = 17.0 * scale; // Section 13.4: 17pt minimum in-app body text
    final titleSize = 21.0 * scale;
    final minTouch = comfortMode ? 58.0 : ageTier.minTouch;
    final fontFamily = fontFamilyForLanguage(languageCode);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: c.canvas,
      shadowColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      extensions: [c],
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.borderStrong),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        modalElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          side: BorderSide(color: c.borderStrong),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
        backgroundColor: isDark ? c.surfaceSubtle : const Color(0xFF171725),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary,
        onPrimary: onPrimaryInk,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.primary,
        secondary: c.secondary,
        onSecondary: c.secondaryInk,
        secondaryContainer: c.primarySoft,
        onSecondaryContainer: c.primary,
        error: c.danger,
        onError: Colors.white,
        surface: c.surface,
        onSurface: c.textPrimary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primarySoft,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? c.primary : c.textSecondary,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? c.primary : c.textSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primarySoft,
        selectedIconTheme: IconThemeData(color: c.primary, size: 22),
        unselectedIconTheme: IconThemeData(color: c.textSecondary, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: c.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: c.textSecondary,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return c.primary;
            return c.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return onPrimaryInk;
            return c.textPrimary;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: c.borderStrong)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: (comfortMode || highContrast) ? c.borderStrong : c.border,
            width: (comfortMode || highContrast) ? 1.5 : 1.0,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceSubtle,
        selectedColor: c.primarySoft,
        labelStyle: TextStyle(
          fontSize: 13.5 * scale,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide(color: c.border),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.primary, width: 2.0),
        ),
      ),
      textTheme: applyLanguageFont(
        TextTheme(
          displaySmall: TextStyle(
            fontSize: 30.0 * scale,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: c.textPrimary,
            height: 1.15,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineMedium: TextStyle(
            fontSize: 24.0 * scale,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.35,
            color: c.textPrimary,
            height: 1.2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          titleLarge: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: c.textPrimary,
            height: 1.26,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          titleMedium: TextStyle(
            fontSize: 16.5 * scale,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          bodyLarge: TextStyle(
            fontSize: bodySize,
            color: c.textPrimary,
            height: 1.48,
          ),
          bodyMedium: TextStyle(
            fontSize: 13.5 * scale,
            color: c.textSecondary,
            height: 1.44,
          ),
          labelSmall: TextStyle(
            fontSize: 12.0 * scale,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.35,
            color: c.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 15.0 * scale,
            fontWeight: FontWeight.w700,
          ),
        ),
        languageCode,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: onPrimaryInk,
          shadowColor: Colors.transparent,
          minimumSize: Size(double.infinity, minTouch),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: onPrimaryInk,
          minimumSize: Size(0, minTouch),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          minimumSize: Size(0, minTouch),
          elevation: 0,
          shadowColor: Colors.transparent,
          side: BorderSide(color: c.borderStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
