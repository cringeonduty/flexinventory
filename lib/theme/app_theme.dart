import 'package:flutter/material.dart';

class AppColors {
  static bool isDark = false;

  static const accent = Color(0xFFD9A441);

  static const accentSecondary = Color(0xFF7B61FF);

  static const statusNormal = Color(0xFF34C759);
  static const statusLow = Color(0xFFFF9F0A);
  static const statusEmpty = Color(0xFFFF3B30);

  static Color get background => isDark ? const Color(0xFF0B0B0F) : const Color(0xFFF7F7F9);
  static Color get surface => isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
  static Color get surfaceElevated => isDark ? const Color(0xFF2A2A2D) : const Color(0xFFF0F0F3);

  static Color get textPrimary => isDark ? Colors.white : const Color(0xFF1C1C1E);
  static Color get textSecondary => isDark ? const Color(0xFFAEAEB2) : const Color(0xFF6E6E73);
  static Color get textMuted => isDark ? const Color(0xFF6E6E73) : const Color(0xFFAEAEB2);

  static Color get divider => isDark ? const Color(0xFF2F2F32) : const Color(0xFFE5E5EA);
}

class AppTheme {
  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: brightness,
      ).copyWith(
        primary: AppColors.accent,
        secondary: AppColors.accentSecondary,
        surface: AppColors.surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        hintStyle: TextStyle(color: AppColors.textMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      dividerColor: AppColors.divider,
    );
  }

  static ThemeData get current => _build(AppColors.isDark ? Brightness.dark : Brightness.light);
}
