import 'package:flutter/material.dart';

/// Centralised color palette for the application.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF111111);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color surfaceHover = Color(0xFF222222);
  static const Color accent = Color(0xFFF45D48);
  static const Color accentDim = Color(0x20F45D48);
  static const Color accentDisabled = Color(0xFF8A3228);
  static const Color accentHover = Color(0xFFE04D38);
  static const Color textPrimary = Color(0xFFE8E8E8);
  static const Color textSecondary = Color(0xFF888888);
  static const Color textMuted = Color(0xFF666666);
  static const Color border = Color(0xFF333333);
  static const Color transparent = Colors.transparent;
}

/// Builds the dark [ThemeData] used throughout the app.
class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        surface: AppColors.surface,
      ),
    );
  }
}
