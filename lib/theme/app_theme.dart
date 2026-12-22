import 'package:flutter/material.dart';

import '../models/circle.dart';

class AppColors {
  const AppColors._();

  static const background = Color(0xFFE6D9FC);
  static const surface = Color(0xFFE6D9FC);
  static const border = Color(0xFF3A3160);
  static const primary = Color(0xFFB794F6);
  static const primaryDark = Color(0xFF7C4DDB);
  static const onPrimary = Colors.black;
  static const muted = Colors.black;
  static const positive = Color(0xFF6EE7A0);
  static const negative = Color(0xFFFF8A8A);

  static Color circle(CircleColor color) => switch (color) {
    CircleColor.purple => const Color(0xFF9F7AEA),
    CircleColor.pink => const Color(0xFFF687B3),
    CircleColor.orange => const Color(0xFFF6AD55),
    CircleColor.green => const Color(0xFF68D391),
    CircleColor.blue => const Color(0xFF63B3ED),
  };
}

ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primaryDark,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        surface: AppColors.background,
        secondary: Colors.black,
        onSurface: Colors.black,
      );
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary),
    ),
  );
}
