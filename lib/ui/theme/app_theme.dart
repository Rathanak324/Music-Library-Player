import 'package:flutter/material.dart';

class AppTheme {
  // Colors (change primary here to recolor the whole app)
  static const Color primary = Color(0xFF45AAE0);
  static const Color primaryMuted = Color(0xFF297BA3);
  static const Color background = Color(0xFF191A1C);
  static const Color surface = Color(0xFF242527);
  static const Color surfaceBox = Color(0xFF2C2F34);
  static const Color textPrimary = Colors.white;
  static const Color textMuted = Color(0xFFB2B3B7);
  static const Color border = Color(0xFF393A3E);

  static final ThemeData theme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
      
    scaffoldBackgroundColor: background,

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      prefixIconColor: primary,
      hintStyle: const TextStyle(color: textMuted),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: primary),
      ),
    ),

  );
}
