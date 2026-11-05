import 'package:flutter/material.dart';

/// Charte Elmedrassa (reprise de tailwind.config.js du web).
class Em {
  static const primary = Color(0xFF136B55);
  static const primary50 = Color(0xFFEDF7F3);
  static const primary100 = Color(0xFFD3ECE2);
  static const accent = Color(0xFFC4852A);
  static const bg = Color(0xFFF7F8F7);
  static const line = Color(0xFFE1E5E3);
  static const ink = Color(0xFF1B211E);
  static const ink2 = Color(0xFF56625C);
  static const ink3 = Color(0xFF6F7B75);
  static const success = Color(0xFF3F7F24);
  static const warning = Color(0xFFB85F08);
  static const danger = Color(0xFFB32B22);
  static const info = Color(0xFF2A5BAD);

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: accent,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: primary100,
        backgroundColor: Colors.white,
      ),
    );
  }
}
