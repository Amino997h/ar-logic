import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF070A12);
  static const Color surfaceDark = Color(0xFF111827);
  static const Color surfaceGlass = Color(0xB8111827);
  static const Color accentCyan = Color(0xFF00E5FF);
  static const Color accentPurple = Color(0xFF7C4DFF);
  static const Color accentEmerald = Color(0xFF00E676);
  static const Color accentAmber = Color(0xFFFFB300);
  static const Color textPrimary = Color(0xFFF3F6FC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: accentCyan,
        secondary: accentPurple,
        surface: surfaceDark,
        onPrimary: Color(0xFF031018),
        onSurface: textPrimary,
      ),
      fontFamily: 'sans-serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: textPrimary,
      ),
    );
  }
}
