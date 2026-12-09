import 'package:flutter/material.dart';

/// Calm neutral palette — no red/yellow/black "hacker" aesthetic.
/// Light and dark modes are both polished and follow system appearance.
abstract class AppColors {
  // Brand / accent (muted indigo — premium, calm)
  static const Color brand = Color(0xFF5B6BC7);
  static const Color brandDark = Color(0xFF4A59B8);
  static const Color brandLight = Color(0xFF8A95E8);

  // Neutral surface colors
  static const Color surface = Color(0xFFFAFAF9);
  static const Color surfaceVariant = Color(0xFFF5F5F4);
  static const Color background = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF1C1C1E);
  static const Color surfaceTint = Color(0xFFE7E5E4);

  // Dark mode
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceVariant = Color(0xFF2A2A2E);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkOnBackground = Color(0xFFEDEDED);
  static const Color darkSurfaceTint = Color(0xFF3A3A3E);

  // Text hierarchy
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF5F5F63);
  static const Color textTertiary = Color(0xFF8E8E93);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF6E6E73);

  // Status colors (calm — no alarming red)
  static const Color success = Color(0xFF34C759);
  static const Color info = Color(0xFF0A84FF);
  static const Color warn = Color(0xFFD4A017);
  static const Color error = Color(0xFF9E3B3B);

  static const Color borderLight = Color(0xFFE5E5E5);
  static const Color borderDark = Color(0xFF38383D);

  static Color cardBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkSurface
          : surface;

  static Color scaffoldBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkBackground
          : background;

  static Color cardBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? borderDark
          : borderLight;

  static Color textPrimaryColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkOnBackground
          : textPrimary;

  static Color textSecondaryColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? textMuted
          : textSecondary;

  static Color textTertiaryColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Color(0xFF8E8E8E)
          : textTertiary;
}

/// Strong typography hierarchy.
abstract class AppTextTheme {
  static const double _base = 16;

  static TextStyle h1({Color? color}) => TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle h2({Color? color}) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
        letterSpacing: -0.4,
        height: 1.25,
      );

  static TextStyle h3({Color? color}) => TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
        letterSpacing: -0.2,
        height: 1.3,
      );

  static TextStyle body({Color? color}) => TextStyle(
        fontSize: _base,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle bodyMedium({Color? color}) => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle caption({Color? color}) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.4,
      );

  static TextStyle label({Color? color}) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textSecondary,
        letterSpacing: 0.1,
      );

  static TextStyle button({Color? color}) => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color ?? Colors.white,
        letterSpacing: 0.2,
      );
}

abstract class AppSpacing {
  static const double xs = 6;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract class AppRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.brand,
        secondary: AppColors.brandLight,
        surface: AppColors.surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      cardColor: AppColors.surface,
      dividerColor: AppColors.borderLight,
      fontFamily: 'System',
      textTheme: TextTheme(
        displayLarge: AppTextTheme.h1(),
        displayMedium: AppTextTheme.h2(),
        titleLarge: AppTextTheme.h3(),
        bodyLarge: AppTextTheme.body(),
        bodyMedium: AppTextTheme.bodyMedium(),
        labelLarge: AppTextTheme.label(),
        bodySmall: AppTextTheme.caption(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextTheme.button(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brand,
          side: const BorderSide(color: AppColors.brand, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextTheme.button(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        labelStyle: AppTextTheme.label(),
        hintStyle: AppTextTheme.caption().copyWith(
          color: AppColors.textTertiary,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.borderLight),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        space: 1,
        thickness: 1,
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.brandLight,
        secondary: AppColors.brandDark,
        surface: AppColors.darkSurface,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: AppColors.darkOnBackground,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkSurface,
      dividerColor: AppColors.borderDark,
      fontFamily: 'System',
      textTheme: TextTheme(
        displayLarge: AppTextTheme.h1(color: AppColors.darkOnBackground),
        displayMedium: AppTextTheme.h2(color: AppColors.darkOnBackground),
        titleLarge: AppTextTheme.h3(color: AppColors.darkOnBackground),
        bodyLarge: AppTextTheme.body(color: AppColors.darkOnBackground),
        bodyMedium: AppTextTheme.bodyMedium(color: AppColors.darkOnBackground),
        labelLarge: AppTextTheme.label(color: AppColors.textMuted),
        bodySmall: AppTextTheme.caption(color: AppColors.textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandLight,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextTheme.button().copyWith(
            color: Colors.black,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandLight,
          side: const BorderSide(color: AppColors.brandLight, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextTheme.button().copyWith(
            color: AppColors.brandLight,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.brandLight, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        labelStyle: AppTextTheme.label().copyWith(
          color: AppColors.textMuted,
        ),
        hintStyle: AppTextTheme.caption().copyWith(
          color: AppColors.textTertiary,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.borderDark),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDark,
        space: 1,
        thickness: 1,
      ),
    );
  }
}
