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
  static const Color success = Color(0xFF15803D);
  static const Color successSurface = Color(0xFFDCFCE7);
  static const Color primaryDark = Color(0xFF073A8C);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSurface = Color(0xFFFFFBEB);
  static const Color infoSurface = Color(0xFFEAF3FF);
  static const Color shadow = Color(0x140F172A);
}

/// Large, consistent touch targets for all users.
class GmpcSizes {
  static const double minTapHeight = 52;
  static const double fieldHeight = 56;

  /// Small controls (chips, icon tiles).
  static const double radiusSmall = 12;

  /// Standard cards and tiles.
  static const double radiusCard = 16;

  /// Rounded bottom edge of page headers and sheets.
  static const double radiusHeader = 24;

  static const double radius = 12;
  static const double pagePadding = 20;
  static const double gap = 16;
}

/// Consistent typography scale: caption, body, subtitle, title, hero.
class GmpcText {
  static const TextStyle caption = TextStyle(
    fontSize: 13,
    color: GmpcColors.textSecondary,
  );
  static const TextStyle body = TextStyle(fontSize: 15);
  static const TextStyle subtitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: GmpcColors.textPrimary,
  );
  static const TextStyle title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
  static const TextStyle hero = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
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
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: GmpcColors.background,
      surfaceTintColor: Colors.transparent,
      indicatorColor: GmpcColors.primary.withValues(alpha: 0.12),
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? GmpcColors.primary : GmpcColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 26,
          color: selected ? GmpcColors.primary : GmpcColors.textSecondary,
        );
      }),
    ),
  );
}
