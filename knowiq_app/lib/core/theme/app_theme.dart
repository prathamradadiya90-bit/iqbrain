import 'package:flutter/material.dart';

/// Semantic design-system colors adapting cleanly across Light, Dark, and Comfort modes.
@immutable
class KnowColors extends ThemeExtension<KnowColors> {
  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;
  final Color primarySoft;
  final Color emerald;
  final Color emeraldSoft;
  final Color amber;
  final Color amberSoft;
  final Color danger;
  final Color dangerSoft;
  final Color heroBackground;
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
    required this.emerald,
    required this.emeraldSoft,
    required this.amber,
    required this.amberSoft,
    required this.danger,
    required this.dangerSoft,
    required this.heroBackground,
    required this.heroForeground,
    required this.shadow,
  });

  static const light = KnowColors(
    canvas: Color(0xFFF8F5FA),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF0EBF5),
    border: Color(0xFFDFD7E6),
    borderStrong: Color(0xFFC5B8D1),
    textPrimary: Color(0xFF292039),
    textSecondary: Color(0xFF655B70),
    primary: Color(0xFF653AA3),
    primarySoft: Color(0xFFEEE4FF),
    emerald: Color(0xFF167253),
    emeraldSoft: Color(0xFFDDF5E8),
    amber: Color(0xFF994712),
    amberSoft: Color(0xFFFFE9D7),
    danger: Color(0xFFAC3347),
    dangerSoft: Color(0xFFFEEBEF),
    heroBackground: Color(0xFF583681),
    heroForeground: Color(0xFFFFFFFF),
    shadow: Colors.transparent,
  );

  static const dark = KnowColors(
    canvas: Color(0xFF16121E),
    surface: Color(0xFF211B2C),
    surfaceSubtle: Color(0xFF2D2539),
    border: Color(0xFF40364D),
    borderStrong: Color(0xFF655473),
    textPrimary: Color(0xFFF8F2FC),
    textSecondary: Color(0xFFCDC1D7),
    primary: Color(0xFFBFA1F1),
    primarySoft: Color(0xFF3B2953),
    emerald: Color(0xFF25C287),
    emeraldSoft: Color(0xFF122C24),
    amber: Color(0xFFFF8F4D),
    amberSoft: Color(0xFF2F1F18),
    danger: Color(0xFFF06470),
    dangerSoft: Color(0xFF311820),
    heroBackground: Color(0xFF503476),
    heroForeground: Color(0xFFFFFFFF),
    shadow: Colors.transparent,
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
    Color? emerald,
    Color? emeraldSoft,
    Color? amber,
    Color? amberSoft,
    Color? danger,
    Color? dangerSoft,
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
      emerald: emerald ?? this.emerald,
      emeraldSoft: emeraldSoft ?? this.emeraldSoft,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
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
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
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

/// Editorial-Cognitive Material 3 Theme builder supporting Light, Dark, and Comfort (50+).
abstract final class AppTheme {
  static ThemeData build({
    required Brightness brightness,
    required bool comfortMode,
  }) {
    final isDark = brightness == Brightness.dark;
    final c = isDark ? KnowColors.dark : KnowColors.light;
    final bodySize = comfortMode ? 18.5 : 16.0;
    final titleSize = comfortMode ? 23.0 : 20.0;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.canvas,
      shadowColor: Colors.transparent,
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
          borderRadius: BorderRadius.circular(12),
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
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          side: BorderSide(color: c.borderStrong),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
        backgroundColor: isDark ? c.surfaceSubtle : c.heroBackground,
        contentTextStyle: TextStyle(color: c.heroForeground),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: c.borderStrong),
        ),
      ),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary,
        onPrimary: isDark ? c.canvas : Colors.white,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.primary,
        secondary: c.emerald,
        onSecondary: isDark ? const Color(0xFF0A0D18) : Colors.white,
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
            fontSize: 13,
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
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: c.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 13,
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
            if (states.contains(WidgetState.selected)) return Colors.white;
            return c.textPrimary;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: c.borderStrong)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: comfortMode ? c.borderStrong : c.border,
            width: comfortMode ? 1.8 : 1.3,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.primarySoft,
        labelStyle: TextStyle(
          fontSize: comfortMode ? 16.0 : 14.5,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: c.border, width: 1.3),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c.primary, width: 1.8),
        ),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: comfortMode ? 32.0 : 29.0,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.9,
          color: c.textPrimary,
          height: 1.2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        titleLarge: TextStyle(
          fontSize: titleSize,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: c.textPrimary,
          height: 1.28,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        titleMedium: TextStyle(
          fontSize: comfortMode ? 18.5 : 16.5,
          fontWeight: FontWeight.w700,
          color: c.textPrimary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        bodyLarge: TextStyle(
          fontSize: bodySize,
          color: c.textPrimary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: comfortMode ? 16.5 : 14.5,
          color: c.textSecondary,
          height: 1.45,
        ),
        labelSmall: TextStyle(
          fontSize: comfortMode ? 15.0 : 13.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.15,
          color: c.textSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: comfortMode ? 17.5 : 15.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: isDark ? c.canvas : Colors.white,
          shadowColor: Colors.transparent,
          minimumSize: Size(double.infinity, comfortMode ? 56.0 : 48.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: isDark ? c.canvas : Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          side: BorderSide(color: c.borderStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
