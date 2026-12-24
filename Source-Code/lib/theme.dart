import 'package:flutter/material.dart';

/// GroomGo pastel pet-care design system (Material 3, light + dark).
class GroomColors {
  static const Color mint = Color(0xFF63C7A6);
  static const Color mintSoft = Color(0xFFDDF5EC);
  static const Color peach = Color(0xFFFFB38A);
  static const Color peachSoft = Color(0xFFFFE8DB);
  static const Color lavender = Color(0xFFB39DDB);
  static const Color lavenderSoft = Color(0xFFEDE7F6);
  static const Color ink = Color(0xFF24343A);
  static const Color mutedInk = Color(0xFF617176);
  static const Color cream = Color(0xFFFFFAF5);

  static ColorScheme lightScheme() => ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.light,
        primary: const Color(0xFF1E8A6E),
        onPrimary: Colors.white,
        secondary: const Color(0xFFE07A4F),
        surface: cream,
        error: const Color(0xFFC2394B),
      );

  static ColorScheme darkScheme() => ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
        primary: const Color(0xFF7BD9BC),
        onPrimary: const Color(0xFF123129),
        secondary: const Color(0xFFFFB38A),
        surface: const Color(0xFF172326),
        error: const Color(0xFFFF8A99),
      );
}

class GroomSpacing {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double cardRadius = 20;
  static const double pillRadius = 999;
}

class GroomTheme {
  static ThemeData light() => _build(GroomColors.lightScheme(), Brightness.light);
  static ThemeData dark() => _build(GroomColors.darkScheme(), Brightness.dark);

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: scheme.onSurface,
        ),
        headlineSmall: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: isDark ? const Color(0xFFC7D3D5) : GroomColors.mutedInk,
          height: 1.45,
        ),
        labelLarge: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF203136) : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GroomSpacing.cardRadius),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.5),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF203136) : const Color(0xFFF5F9F7),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: isDark ? const Color(0xFF1E2E33) : Colors.white,
        indicatorColor: isDark
            ? const Color(0xFF2D5550)
            : GroomColors.mintSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected)
                  ? scheme.primary
                  : scheme.onSurfaceVariant,
            )),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GroomSpacing.pillRadius),
        ),
        side: BorderSide.none,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        space: 20,
      ),
    );
  }
}
