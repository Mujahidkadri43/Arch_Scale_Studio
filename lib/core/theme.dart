import 'package:flutter/material.dart';

/// Architectural / engineering visual theme with high-contrast drafting aesthetics.
class ScaleStudioTheme {
  static const Color primarySlate = Color(0xFF0F2942);
  static const Color accentBlueprint = Color(0xFF0077B6);
  static const Color accentAmber = Color(0xFFD97706);
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color surfaceDark = Color(0xFF0B1220);

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: accentBlueprint,
      primary: primarySlate,
      secondary: accentBlueprint,
      tertiary: accentAmber,
      brightness: Brightness.light,
      surface: surfaceLight,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: primarySlate,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: accentBlueprint,
      primary: const Color(0xFF38BDF8),
      secondary: const Color(0xFF0EA5E9),
      tertiary: const Color(0xFFF59E0B),
      brightness: Brightness.dark,
      surface: const Color(0xFF111C2E),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: const Color(0xFF162235),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: const Color(0xFF162235),
      ),
    );
  }
}
