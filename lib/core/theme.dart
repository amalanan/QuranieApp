import 'package:flutter/material.dart';

class AppColors {
  static const sage = Color(0xFF518D70);
  static const darkGreen = Color(0xFF376B56);
  static const softGreen = Color(0xFFE7EFE9);
  static const warmBg = Color(0xFFF8F7F3);
  static const lavender = Color(0xFFEAE3F2);
  static const peach = Color(0xFFF5E8E1);
  static const text = Color(0xFF293238);
  static const textSecondary = Color(0xFF5E6665);
  static const border = Color(0xFFE9E9E4);
}

/// Quranic Arabic always uses its own font, never a Latin or UI font.
const quranTextStyle = TextStyle(fontFamily: 'AmiriQuran', fontSize: 34, height: 2.0);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'PlusJakartaSans',
      scaffoldBackgroundColor: AppColors.warmBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.sage,
        primary: AppColors.darkGreen,
        surface: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
