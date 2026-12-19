import 'package:flutter/material.dart';

/// Dawn Chapter (https://stringers.io/styles/cards/dawn-chapter.md)
/// Warm literary paper canvas, dawn haze behind the hero only,
/// cream cards with soft warm shadows, black ink capsules, and one ember accent.
class AppColors {
  AppColors._();

  // Primary Dawn Chapter Accents
  static const Color ember = Color(0xFFF07A3B); // "you are here" signal
  static const Color inkPill = Color(0xFF1C1A17); // primary action & active tab
  static const Color tick = Color(0xFFC9C2B8);
  static const Color tickRead = Color(0xFFF2A77A);

  // Dawn Haze (hero atmosphere only)
  static const Color orbRose = Color(0xFFF6C9A8); // haze-peach
  static const Color orbSky = Color(0xFFDCE6EE); // haze-mist
  static const Color orbPeach = Color(0xFFD9EBE1); // haze-mint

  // Light Surfaces
  static const Color bgCream = Color(0xFFFAF8F5); // canvas
  static const Color cardWhite = Color(0xFFFFFDFA); // card
  static const Color borderWarm = Color(0xFFEBE6DF); // hairline
  static const Color surfaceTint = Color(0xFFF1EEE9); // chip / track
  static const Color peachSoft = Color(0xFFFBE3D0);
  static const Color peachTint = Color(0xFFFDEEE2);
  static const Color warmShadow = Color(0xFF5A4632);

  // Light Text
  static const Color textPrimary = Color(0xFF1C1A17); // ink
  static const Color textBody = Color(0xFF3A3631); // text
  static const Color textSecondary = Color(0xFF857E75); // secondary
  static const Color textMuted = Color(0xFFADA69C); // tertiary

  // Dark Surfaces (Dawn Chapter Dark)
  static const Color darkBg = Color(0xFF15130F);
  static const Color darkCard = Color(0xFF201D18);
  static const Color darkChip = Color(0xFF2B2721);
  static const Color darkBorder = Color(0xFF332E27);
  static const Color darkTick = Color(0xFF4D463D);
  static const Color darkTickRead = Color(0xFFC9774A);
  static const Color darkPeachSoft = Color(0xFF3A2A1F);
  static const Color darkPeachTint = Color(0xFF2C221B);
  static const Color darkTextPrimary = Color(0xFFF3EEE6);
  static const Color darkTextBody = Color(0xFFD9D2C7);
  static const Color darkTextSecondary = Color(0xFF9C948A);
  static const Color darkTextMuted = Color(0xFF6F685F);
  static const Color darkHazePeach = Color(0xFF5A3524);
  static const Color darkHazeMist = Color(0xFF1F2A33);
  static const Color darkHazeMint = Color(0xFF1D2B24);

  // Semantic roles mapped quietly to Dawn Chapter's editorial palette
  // (keeps full compatibility across secondary screens with zero purple/neon)
  static const Color primaryCoral = ember;
  static const Color primaryPeach = tickRead;
  static const Color primarySoft = peachSoft;
  static const Color sageGreen = Color(0xFF5B806B);
  static const Color sageSoft = Color(0xFFEAF1EC);
  static const Color wheatGold = Color(0xFFC98741);
  static const Color wheatSoft = peachTint;
  static const Color hazeBlue = Color(0xFF5E7488);
  static const Color hazeSoft = Color(0xFFECF1F5);
  static const Color alertRed = Color(0xFFC95A42);
  static const Color alertSoft = Color(0xFFF9EAE6);

  // Restrained warm apricot cover gradient (used ONLY for the physical cover object)
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFFF6C6A5), Color(0xFFECE2DA), Color(0xFFCDE0EC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

/// Editorial serif + UI sans helper matching Dawn Chapter typography rules:
/// serif stays regular weight (hierarchy via size), UI stays clean sans.
class AppType {
  AppType._();

  static const List<String> _serifFallbacks = [
    'Georgia',
    'Noto Serif CJK SC',
    'Source Han Serif SC',
    'Songti SC',
    'STSong',
    'serif',
  ];

  static TextStyle serif(
    double size, {
    Color? color,
    double height = 1.15,
    double letterSpacing = -0.3,
    FontWeight weight = FontWeight.w400,
    FontStyle style = FontStyle.normal,
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: 'serif',
      fontFamilyFallback: _serifFallbacks,
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }
}

/// 自适应浅色 / 深色 Dawn Chapter 令牌
extension AppInkContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  Color get inkCanvas => isDarkMode ? AppColors.darkBg : AppColors.bgCream;
  Color get inkCard => isDarkMode ? AppColors.darkCard : AppColors.cardWhite;
  Color get inkChip => isDarkMode ? AppColors.darkChip : AppColors.surfaceTint;
  Color get inkHairline =>
      isDarkMode ? AppColors.darkBorder : AppColors.borderWarm;
  Color get inkPrimary =>
      isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get inkBody => isDarkMode ? AppColors.darkTextBody : AppColors.textBody;
  Color get inkSecondary =>
      isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get inkMuted =>
      isDarkMode ? AppColors.darkTextMuted : AppColors.textMuted;
  Color get inkPillBg =>
      isDarkMode ? AppColors.darkTextPrimary : AppColors.inkPill;
  Color get inkPillFg => isDarkMode ? AppColors.darkBg : AppColors.bgCream;
  Color get inkPeachSoft =>
      isDarkMode ? AppColors.darkPeachSoft : AppColors.peachSoft;
  Color get inkPeachTint =>
      isDarkMode ? AppColors.darkPeachTint : AppColors.peachTint;
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgCream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.inkPill,
        onPrimary: AppColors.bgCream,
        secondary: AppColors.ember,
        onSecondary: AppColors.bgCream,
        surface: AppColors.cardWhite,
        onSurface: AppColors.textPrimary,
        error: AppColors.alertRed,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppType.serif(
          20,
          color: AppColors.textPrimary,
          letterSpacing: -0.2,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.inkPill,
          foregroundColor: AppColors.bgCream,
          elevation: 0,
          minimumSize: const Size(0, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.cardWhite,
          side: const BorderSide(color: AppColors.borderWarm, width: 1.0),
          minimumSize: const Size(0, 46),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderWarm, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderWarm, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.inkPill, width: 1.2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        labelStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.inkPill,
        contentTextStyle: TextStyle(color: AppColors.bgCream, fontSize: 13),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderWarm,
        thickness: 0.7,
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkTextPrimary,
        onPrimary: AppColors.darkBg,
        secondary: AppColors.ember,
        onSecondary: AppColors.darkBg,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.alertRed,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppType.serif(
          20,
          color: AppColors.darkTextPrimary,
          letterSpacing: -0.2,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.darkTextPrimary,
          foregroundColor: AppColors.darkBg,
          elevation: 0,
          minimumSize: const Size(0, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkTextPrimary,
          side: const BorderSide(color: AppColors.darkBorder, width: 1.0),
          minimumSize: const Size(0, 46),
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.ember, width: 1.2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        labelStyle: const TextStyle(fontSize: 13, color: AppColors.darkTextSecondary),
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.darkTextMuted),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.darkCard,
        contentTextStyle: TextStyle(color: AppColors.darkTextPrimary, fontSize: 13),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 0.7,
      ),
    );
  }
}
