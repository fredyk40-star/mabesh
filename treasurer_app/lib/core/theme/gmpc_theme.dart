import 'package:flutter/material.dart';

/// GMPC brand palette and senior-friendly layout metrics.
class GmpcColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8FAFC);
  static const Color primary = Color(0xFF0B4DBB);
  static const Color accent = Color(0xFF1E88E5);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color border = Color(0xFFE2E8F0);
  static const Color error = Color(0xFFDC2626);
}

/// Large, consistent touch targets for all users.
class GmpcSizes {
  static const double minTapHeight = 52;
  static const double fieldHeight = 56;
  static const double radius = 12;
  static const double pagePadding = 20;
  static const double gap = 16;
}

/// Single source of truth for the app's visual style.
ThemeData gmpcTheme() {
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(GmpcSizes.radius)),
    borderSide: BorderSide(color: GmpcColors.border),
  );
  const focusedBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(GmpcSizes.radius)),
    borderSide: BorderSide(color: GmpcColors.primary, width: 2),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: GmpcColors.background,
    colorScheme: const ColorScheme.light(
      primary: GmpcColors.primary,
      secondary: GmpcColors.accent,
      surface: GmpcColors.surface,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: GmpcColors.textPrimary,
      error: GmpcColors.error,
      onError: Colors.white,
      outline: GmpcColors.border,
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
      headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 18),
      bodyMedium: TextStyle(fontSize: 16),
      labelLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: GmpcColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, GmpcSizes.minTapHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GmpcSizes.radius),
        ),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: GmpcColors.accent,
        minimumSize: const Size(0, GmpcSizes.minTapHeight),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: GmpcColors.surface,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
      labelStyle: TextStyle(fontSize: 16, color: GmpcColors.textSecondary),
      hintStyle: TextStyle(fontSize: 16, color: GmpcColors.textSecondary),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return GmpcColors.primary;
        return GmpcColors.border;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return GmpcColors.accent;
        return GmpcColors.surface;
      }),
    ),
    dividerTheme: const DividerThemeData(color: GmpcColors.border),
  );
}
