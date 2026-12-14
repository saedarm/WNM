import 'package:flutter/material.dart';

class WingColors {
  static const wingOrange = Color(0xFFE8630A);
  static const wingAmber = Color(0xFFF5A623);
  static const wingRed = Color(0xFFD32F2F);
  static const wingBrown = Color(0xFF5D4037);
  static const darkBg = Color(0xFF1A1A2E);
  static const darkSurface = Color(0xFF16213E);
  static const darkCard = Color(0xFF1E2A45);
  static const textPrimary = Color(0xFFF0F0F0);
  static const textSecondary = Color(0xFFB0B0C0);
}

final wingTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: WingColors.darkBg,
  colorScheme: const ColorScheme.dark(
    primary: WingColors.wingOrange,
    secondary: WingColors.wingAmber,
    surface: WingColors.darkSurface,
    error: WingColors.wingRed,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: WingColors.darkSurface,
    foregroundColor: WingColors.textPrimary,
    elevation: 0,
  ),
  cardTheme: CardThemeData(
    color: WingColors.darkCard,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 0,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: WingColors.darkCard,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: WingColors.wingOrange),
    ),
    labelStyle: const TextStyle(color: WingColors.textSecondary),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: WingColors.wingOrange,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: WingColors.darkCard,
    selectedColor: WingColors.wingOrange.withValues(alpha: 0.3),
    labelStyle: const TextStyle(color: WingColors.textPrimary),
    secondaryLabelStyle: const TextStyle(color: WingColors.textPrimary),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    side: BorderSide(color: WingColors.textSecondary.withValues(alpha: 0.2)),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: WingColors.darkSurface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: WingColors.darkCard,
    contentTextStyle: TextStyle(color: WingColors.textPrimary),
  ),
);
