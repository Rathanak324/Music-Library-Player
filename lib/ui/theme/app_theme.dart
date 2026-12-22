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

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: primary,
      surface: background,
      surfaceContainerHighest: surfaceBox,
      onSurface: textPrimary,
      onSurfaceVariant: textMuted,
      outlineVariant: border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        prefixIconColor: primary,
        hintStyle: const TextStyle(color: textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: primary),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? primary : textMuted);
        }),
      ),
    );
  }
}