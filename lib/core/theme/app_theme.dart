import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // 清透珍珠白 + 弥散光晕色板（干净、通透、轻盈）
  static const Color bgCream = Color(0xFFF5F6FA);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color borderWarm = Color(0xFFE6E8F0);
  static const Color surfaceTint = Color(0xFFECEEF5);

  // 弥散光晕色（粉桃晨光 + 冰川淡紫 + 香槟微光）
  static const Color orbRose = Color(0xFFFFB7CC);
  static const Color orbSky = Color(0xFFC5D5FF);
  static const Color orbPeach = Color(0xFFFFDFC4);

  // 品牌强调色（清透玫瑰粉 / 薄荷青 / 柔和暖金 / 天空蓝）
  static const Color primaryCoral = Color(0xFFEA6B8B);
  static const Color primaryPeach = Color(0xFFFF9A9E);
  static const Color primarySoft = Color(0xFFFFEEF3);
  static const Color sageGreen = Color(0xFF42A883);
  static const Color sageSoft = Color(0xFFEAF8F2);
  static const Color wheatGold = Color(0xFFE09F46);
  static const Color wheatSoft = Color(0xFFFFF6E8);
  static const Color hazeBlue = Color(0xFF5D8BF4);
  static const Color hazeSoft = Color(0xFFEEF3FF);
  static const Color alertRed = Color(0xFFE05263);
  static const Color alertSoft = Color(0xFFFFECEF);

  // 文字色（清透深灰，不用浑浊土褐）
  static const Color textPrimary = Color(0xFF1B1C22);
  static const Color textSecondary = Color(0xFF6E7180);
  static const Color textMuted = Color(0xFF9EA2B3);

  // 暗黑模式（深空蓝黑 + 微光玻璃）
  static const Color darkBg = Color(0xFF10121A);
  static const Color darkCard = Color(0xFF1B1E2B);
  static const Color darkBorder = Color(0xFF2B2F42);
  static const Color darkTextPrimary = Color(0xFFF4F5FA);
  static const Color darkTextSecondary = Color(0xFFB4B9CE);
  static const Color darkTextMuted = Color(0xFF8389A1);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFFFF8BA7), Color(0xFF8E9BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// 自适应浅色 / 深色文字令牌（保证暗黑模式下同样满足高对比度可读性）
extension AppInkContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  Color get inkPrimary =>
      isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get inkSecondary =>
      isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get inkMuted =>
      isDarkMode ? AppColors.darkTextMuted : AppColors.textMuted;
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgCream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryCoral,
        onPrimary: Colors.white,
        secondary: AppColors.sageGreen,
        onSecondary: Colors.white,
        surface: AppColors.cardWhite,
        onSurface: AppColors.textPrimary,
        error: AppColors.alertRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryCoral,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryCoral,
          side: const BorderSide(color: AppColors.borderWarm, width: 1.0),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withAlpha(190),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.borderWarm, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.primaryCoral, width: 1.2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        labelStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFEAECEB),
        thickness: 0.6,
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryCoral,
        onPrimary: Colors.white,
        secondary: AppColors.sageGreen,
        onSecondary: Colors.white,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.alertRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryCoral,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.primaryCoral, width: 1.2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        labelStyle: const TextStyle(fontSize: 13, color: AppColors.darkTextSecondary),
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.darkTextMuted),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 0.6,
      ),
    );
  }
}
