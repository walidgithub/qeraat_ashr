import 'package:flutter/material.dart';

/// Color palette and typography tailored for an authentic yet modern
/// Ten Qira'at (القراءات العشر) Mushaf and side-margin experience.
class AppColors {
  // Light (Parchment Mushaf) palette
  static const Color lightBackground = Color(0xFFF6F1E5);
  static const Color lightMushafSurface = Color(0xFFFDF9F0);
  static const Color lightMarginSurface = Color(0xFFF2EBDC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE0D5BC);
  static const Color lightText = Color(0xFF1E2420);
  static const Color lightMutedText = Color(0xFF5D655E);

  // Dark (Night Reading) palette
  static const Color darkBackground = Color(0xFF101512);
  static const Color darkMushafSurface = Color(0xFF171E1A);
  static const Color darkMarginSurface = Color(0xFF131915);
  static const Color darkCard = Color(0xFF1E2722);
  static const Color darkBorder = Color(0xFF2D3932);
  static const Color darkText = Color(0xFFEDE6D6);
  static const Color darkMutedText = Color(0xFFA2ACA4);

  // Brand & Qira'at semantic accents
  static const Color emerald = Color(0xFF145A40);
  static const Color emeraldLight = Color(0xFF23825E);
  static const Color gold = Color(0xFFB8892E);
  static const Color goldSoft = Color(0xFFF4E8CE);

  // Difference category colors (inspired by classical Qira'at Mushafs)
  static const Color farshColor = Color(0xFFB33232);
  static const Color farshBgLight = Color(0xFFFBEAEA);
  static const Color farshBgDark = Color(0xFF3A1D1D);

  static const Color usulColor = Color(0xFF1A5E82);
  static const Color usulBgLight = Color(0xFFE7F2F8);
  static const Color usulBgDark = Color(0xFF182F3D);

  static const Color bothColor = Color(0xFFB4690E);
  static const Color bothBgLight = Color(0xFFFCF1E2);
  static const Color bothBgDark = Color(0xFF3A2914);

  // Pathway badges
  static const Color shatibiyyahBadge = Color(0xFF145A40);
  static const Color durrahBadge = Color(0xFF7D4B19);
}

class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.emerald,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: Colors.white,
      surface: AppColors.lightMushafSurface,
      onSurface: AppColors.lightText,
      outline: AppColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightBackground,
      cardColor: AppColors.lightCard,
      dividerColor: AppColors.lightBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightMushafSurface,
        foregroundColor: AppColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightMarginSurface,
        selectedColor: AppColors.emerald.withValues(alpha: 0.14),
        side: const BorderSide(color: AppColors.lightBorder),
        labelStyle: const TextStyle(color: AppColors.lightText, fontSize: 13),
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.emeraldLight,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: Colors.black,
      surface: AppColors.darkMushafSurface,
      onSurface: AppColors.darkText,
      outline: AppColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkCard,
      dividerColor: AppColors.darkBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkMushafSurface,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkCard,
        selectedColor: AppColors.emeraldLight.withValues(alpha: 0.24),
        side: const BorderSide(color: AppColors.darkBorder),
        labelStyle: const TextStyle(color: AppColors.darkText, fontSize: 13),
      ),
    );
  }
}
