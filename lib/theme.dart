import 'package:flutter/material.dart';

/// Charte Elmedrassa : vert oasis + or du soleil, police Tajawal (arabe + latin).
class Em {
  // Verts
  static const deep = Color(0xFF07382C);
  static const dark = Color(0xFF0B4A3B);
  static const primary = Color(0xFF136B55);
  static const light = Color(0xFF1F9678);
  static const primary50 = Color(0xFFEDF7F3);
  static const primary100 = Color(0xFFD3ECE2);
  // Or
  static const accent = Color(0xFFC4852A);
  static const gold = Color(0xFFE3A23B);
  static const goldLight = Color(0xFFF6C870);
  static const gold50 = Color(0xFFFDF4E1);
  // Neutres
  static const bg = Color(0xFFF3F6F4);
  static const line = Color(0xFFE3E8E5);
  static const ink = Color(0xFF16201C);
  static const ink2 = Color(0xFF4E5B55);
  static const ink3 = Color(0xFF7A8680);
  // Sémantiques
  static const success = Color(0xFF2F8F4E);
  static const success50 = Color(0xFFE6F5EB);
  static const warning = Color(0xFFD08A12);
  static const warning50 = Color(0xFFFDF1DA);
  static const danger = Color(0xFFC8372D);
  static const danger50 = Color(0xFFFCE9E7);
  static const info = Color(0xFF2A5BAD);
  static const info50 = Color(0xFFE8EFFA);

  static const heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [light, primary, dark],
    stops: [0, 0.45, 1],
  );
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold],
  );

  static List<BoxShadow> shadow([double o = .06]) => [
        BoxShadow(color: const Color(0xFF0B4A3B).withValues(alpha: o), blurRadius: 18, offset: const Offset(0, 6)),
      ];

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: accent,
      surface: Colors.white,
      error: danger,
    );
    final r = BorderRadius.circular(14);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Tajawal',
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      }),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w800, color: ink),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: ink),
        bodyLarge: TextStyle(color: ink, height: 1.4),
        bodyMedium: TextStyle(color: ink2, height: 1.4),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: line)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: r, borderSide: const BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: r, borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: r, borderSide: const BorderSide(color: primary, width: 1.8)),
        labelStyle: const TextStyle(color: ink3),
        floatingLabelStyle: const TextStyle(color: primary, fontWeight: FontWeight.w700),
        prefixIconColor: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.focused) ? primary : ink3),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: r),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: r),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark,
        contentTextStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 14, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(color: line, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primary),
    );
  }
}
