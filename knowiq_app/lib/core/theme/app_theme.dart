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
    canvas: Color(0xFFF5F3EE),
    surface: Color(0xFFFAF9F6),
    surfaceSubtle: Color(0xFFEBE8E0),
    border: Color(0xFFDCD8CC),
    borderStrong: Color(0xFFC0BAAF),
    textPrimary: Color(0xFF13161F),
    textSecondary: Color(0xFF4A4F5C),
    primary: Color(0xFF1F3A8A),
    primarySoft: Color(0xFFE8ECF7),
    emerald: Color(0xFF136F52),
    emeraldSoft: Color(0xFFE4F0EB),
    amber: Color(0xFFC25918),
    amberSoft: Color(0xFFFAECE3),
    danger: Color(0xFFB91C1C),
    dangerSoft: Color(0xFFFCE4E4),
    heroBackground: Color(0xFF13161F),
    heroForeground: Color(0xFFFAF8F4),
    shadow: Colors.transparent,
  );

  static const dark = KnowColors(
    canvas: Color(0xFF090B0E),
    surface: Color(0xFF11141A),
    surfaceSubtle: Color(0xFF171B24),
    border: Color(0xFF232834),
    borderStrong: Color(0xFF343B4C),
    textPrimary: Color(0xFFECEAE4),
    textSecondary: Color(0xFFB2B8C6),
    primary: Color(0xFF5D7DF2),
    primarySoft: Color(0xFF161E34),
    emerald: Color(0xFF2DA480),
    emeraldSoft: Color(0xFF10241E),
    amber: Color(0xFFD97D45),
    amberSoft: Color(0xFF271911),
    danger: Color(0xFFE05D5D),
    dangerSoft: Color(0xFF2B1416),
    heroBackground: Color(0xFF151922),
    heroForeground: Color(0xFFF3F1EC),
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
        onPrimary: Colors.white,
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
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: comfortMode ? c.borderStrong : c.border,
            width: comfortMode ? 1.5 : 1.0,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceSubtle,
        selectedColor: c.primarySoft,
        labelStyle: TextStyle(
          fontSize: comfortMode ? 16.0 : 14.5,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: c.border),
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
          fontSize: comfortMode ? 29.0 : 25.0,
          fontWeight: FontWeight.w700,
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
          foregroundColor: Colors.white,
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
          foregroundColor: Colors.white,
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
