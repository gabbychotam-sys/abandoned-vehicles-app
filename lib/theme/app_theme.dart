import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF1565C0);
  static const Color secondary = Color(0xFF42A5F5);
  static const Color warning = Color(0xFFFFA000);
  static const Color danger = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color grey = Color(0xFF607D8B);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary),
    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );

  static Color stageColor(String stage) {
    switch (stage) {
      case 'new': return primary;
      case 'warning1': return warning;
      case 'warning2': return danger;
      case 'towed': return grey;
      case 'closed': return success;
      default: return grey;
    }
  }

  static String stageLabel(String stage) {
    switch (stage) {
      case 'new': return 'חדש';
      case 'warning1': return '🟡 התראה ראשונה';
      case 'warning2': return '🔴 התראה שנייה';
      case 'towed': return '⚫ נגרר';
      case 'closed': return '✅ סגור';
      default: return stage;
    }
  }

  static int stageDays(String stage) {
    switch (stage) {
      case 'warning1': return 30;
      case 'warning2': return 14;
      case 'towed': return 45;
      default: return 0;
    }
  }
}
