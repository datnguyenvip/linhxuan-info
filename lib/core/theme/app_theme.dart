import 'package:flutter/material.dart';

import '../../design_system/tokens/lx_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: LXColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LXColors.primary,
      primary: LXColors.primary,
      secondary: LXColors.red,
      surface: LXColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: LXColors.surface,
      foregroundColor: LXColors.textPrimary,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: LXColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: LXColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LXColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
