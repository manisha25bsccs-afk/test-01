import 'package:flutter/material.dart';

/// GroomGo premium pet-care design tokens (Material 3, light + dark).
class GroomColors {
  // Brand palette — soft pastels with accessible deep accents
  static const Color mint = Color(0xFF63C7A6);
  static const Color mintDeep = Color(0xFF1E8A6E);
  static const Color mintDark = Color(0xFF0E4B3E);
  static const Color mintSoft = Color(0xFFDDF5EC);
  static const Color peach = Color(0xFFFFB38A);
  static const Color peachDeep = Color(0xFFD97042);
  static const Color peachSoft = Color(0xFFFFE8DB);
  static const Color lavender = Color(0xFFB39DDB);
  static const Color lavenderSoft = Color(0xFFEDE7F6);
  static const Color sky = Color(0xFF7EA8E8);
  static const Color blush = Color(0xFFF2A6C2);

  // Neutrals
  static const Color ink = Color(0xFF24343A);
  static const Color mutedInk = Color(0xFF617176);
  static const Color cream = Color(0xFFFFFAF5);
  static const Color white = Colors.white;
  static const Color darkSurface = Color(0xFF172326);
  static const Color darkCard = Color(0xFF203136);
  static const Color darkNav = Color(0xFF1E2E33);
  static const Color darkText = Color(0xFFC7D3D5);

  // Semantic
  static const Color success = Color(0xFF2E9E5B);
  static const Color warning = Color(0xFFD9822B);
  static const Color danger = Color(0xFFC2394B);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [mint, Color(0xFF8ED8C4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient logoGradient = LinearGradient(
    colors: [mint, Color(0xFF3FA98C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ColorScheme lightScheme() => ColorScheme.fromSeed(
        seedColor: mintDeep,
        brightness: Brightness.light,
        primary: mintDeep,
        onPrimary: white,
        primaryContainer: mintSoft,
        onPrimaryContainer: mintDark,
        secondary: peachDeep,
        onSecondary: white,
        secondaryContainer: peachSoft,
        onSecondaryContainer: const Color(0xFF7A3618),
        tertiary: lavender,
        surface: cream,
        onSurface: ink,
        surfaceContainerLowest: white,
        surfaceContainerLow: cream,
        surfaceContainer: const Color(0xFFF7FBF9),
        surfaceContainerHigh: mintSoft,
        onSurfaceVariant: mutedInk,
        outline: Color(0xFFC8D8D3),
        outlineVariant: Color(0xFFE1ECE8),
        error: danger,
      );

  static ColorScheme darkScheme() => ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
        primary: const Color(0xFF7BD9BC),
        onPrimary: const Color(0xFF123129),
        primaryContainer: const Color(0xFF2D5550),
        onPrimaryContainer: const Color(0xFFDDF5EC),
        secondary: peach,
        onSecondary: const Color(0xFF4A2110),
        secondaryContainer: const Color(0xFF5A3524),
        onSecondaryContainer: peachSoft,
        tertiary: lavender,
        surface: darkSurface,
        onSurface: const Color(0xFFE9F0EE),
        surfaceContainerLowest: const Color(0xFF111C1F),
        surfaceContainerLow: darkSurface,
        surfaceContainer: darkCard,
        surfaceContainerHigh: darkNav,
        onSurfaceVariant: darkText,
        outline: const Color(0xFF42605E),
        outlineVariant: const Color(0xFF2D4345),
        error: const Color(0xFFFF8A99),
      );
}

class GroomSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double cardRadius = 22;
  static const double buttonRadius = 16;
  static const double inputRadius = 14;
  static const double pillRadius = 999;
}

/// Typography scale for GroomGo (no network fonts — offline-first).
class GroomTypography {
  static TextTheme build(ColorScheme scheme) => TextTheme(
        displayLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          height: 1.15,
          color: scheme.onSurface,
        ),
        displaySmall: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          height: 1.2,
          color: scheme.onSurface,
        ),
        headlineSmall: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.5,
          color: scheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.45,
          color: scheme.onSurfaceVariant,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          height: 1.4,
          color: scheme.onSurfaceVariant,
        ),
        labelLarge: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
        labelMedium: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      );
}

/// Theme extension exposing GroomGo-specific brand tokens.
class GroomBrandTheme extends ThemeExtension<GroomBrandTheme> {
  final LinearGradient heroGradient;
  final List<BoxShadow> cardShadow;
  final Color bannerInk;

  const GroomBrandTheme({
    required this.heroGradient,
    required this.cardShadow,
    required this.bannerInk,
  });

  static const light = GroomBrandTheme(
    heroGradient: GroomColors.heroGradient,
    cardShadow: [
      BoxShadow(
        color: Color(0x141E4B3E),
        blurRadius: 16,
        offset: Offset(0, 6),
      ),
    ],
    bannerInk: GroomColors.mintDark,
  );

  static const dark = GroomBrandTheme(
    heroGradient: LinearGradient(
      colors: [Color(0xFF2D6E5E), Color(0xFF1E4A45)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardShadow: [
      BoxShadow(
        color: Color(0x40000000),
        blurRadius: 14,
        offset: Offset(0, 6),
      ),
    ],
    bannerInk: Color(0xFFE9F8F2),
  );

  @override
  GroomBrandTheme copyWith({
    LinearGradient? heroGradient,
    List<BoxShadow>? cardShadow,
    Color? bannerInk,
  }) =>
      GroomBrandTheme(
        heroGradient: heroGradient ?? this.heroGradient,
        cardShadow: cardShadow ?? this.cardShadow,
        bannerInk: bannerInk ?? this.bannerInk,
      );

  @override
  GroomBrandTheme lerp(ThemeExtension<GroomBrandTheme>? other, double t) {
    if (other is! GroomBrandTheme) return this;
    return GroomBrandTheme(
      heroGradient: LinearGradient(
        colors: [
          Color.lerp(heroGradient.colors.first, other.heroGradient.colors.first, t)!,
          Color.lerp(heroGradient.colors.last, other.heroGradient.colors.last, t)!,
        ],
        begin: AlignmentGeometry.lerp(
          heroGradient.begin,
          other.heroGradient.begin,
          t,
        )!,
        end: AlignmentGeometry.lerp(
          heroGradient.end,
          other.heroGradient.end,
          t,
        )!,
      ),
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      bannerInk: Color.lerp(bannerInk, other.bannerInk, t)!,
    );
  }
}

class GroomTheme {
  static ThemeData light() => _build(GroomColors.lightScheme(), Brightness.light);
  static ThemeData dark() => _build(GroomColors.darkScheme(), Brightness.dark);

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final brand = isDark ? GroomBrandTheme.dark : GroomBrandTheme.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      textTheme: GroomTypography.build(scheme),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? GroomColors.darkCard : GroomColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GroomSpacing.cardRadius),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GroomSpacing.buttonRadius),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GroomSpacing.buttonRadius),
          ),
          side: BorderSide(color: scheme.outline),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? GroomColors.darkCard : const Color(0xFFF4F9F7),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.7)),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(color: scheme.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GroomSpacing.inputRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GroomSpacing.inputRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GroomSpacing.inputRadius),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GroomSpacing.inputRadius),
          borderSide: const BorderSide(color: GroomColors.danger, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 74,
        backgroundColor: isDark ? GroomColors.darkNav : GroomColors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? const Color(0xFF2D5550)
            : GroomColors.mintSoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? scheme.primary
                  : scheme.onSurfaceVariant,
            )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              size: 24,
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
        backgroundColor: scheme.surfaceContainerHigh,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? GroomColors.darkCard : GroomColors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? GroomColors.darkCard : GroomColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        space: 20,
        thickness: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
      ),
      extensions: <ThemeExtension<dynamic>>[brand],
    );
  }
}

/// Convenience accessor for GroomGo brand theme tokens.
GroomBrandTheme groomBrandOf(BuildContext context) =>
    Theme.of(context).extension<GroomBrandTheme>() ??
    (Theme.of(context).brightness == Brightness.dark
        ? GroomBrandTheme.dark
        : GroomBrandTheme.light);
