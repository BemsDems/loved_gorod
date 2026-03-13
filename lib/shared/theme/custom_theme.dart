import 'package:flutter/material.dart';
import 'package:loved_gorod/shared/theme/theme_extensions.dart';

class CustomTheme {
  static ThemeData light() {
    final colors = CustomColorsExtensions.light;

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        primary: colors.primary,
        secondary: Colors.blueAccent,
        surface: colors.bgSurface,
      ),
      useMaterial3: true,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: colors.bgBody,
      ),
    );
  }
}
