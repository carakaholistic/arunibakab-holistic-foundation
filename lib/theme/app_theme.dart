import 'package:flutter/material.dart';

class AppColors {
  // Exact brand palette requested by user
  static const Color primaryTeal = Color(0xFF4A7C59);
  static const Color deepTeal = Color(0xFF1E352F);
  static const Color sidebarTeal = Color(0xFF1A2F2A);
  static const Color mutedGold = Color(0xFFC89B3C);
  static const Color softGold = Color(0xFFF3E7C9);
  static const Color backgroundCream = Color(0xFFFAF8F5);
  static const Color surfaceSage = Color(0xFFE6F0E8);
  static const Color cardBorder = Color(0xFFC8D9CC);
  static const Color textDark = Color(0xFF1E352F);
  static const Color textMuted = Color(0xFF4E6860);

  // Minor bright blue strictly reserved for subtle status dots / minor markings
  static const Color minorBrightBlue = Color(0xFF38BDF8);

  // Semantic muted tones
  static const Color danger = Color(0xFFB43C3C);
  static const Color white = Color(0xFFFFFFFF);
}

class AppBrand {
  static const String fullName = 'ARUNIBAKAB Holistic Healthcare Foundation';
  static const String shortName = 'ARUNIBAKAB';
  static const String unregisteredMessage =
      'You are not a registered user of this app. Kindly upgrade your plan to use.';

  // ===========================================================================
  // EASY FUTURE LOGO SWITCH (Currently OFF — no logo shown beside the app name)
  // ===========================================================================
  // To add your official foundation logo later:
  //   Option A (Bundled image):
  //     1. Upload your logo file to: assets/brand_logo.png
  //     2. Uncomment `- assets/brand_logo.png` in pubspec.yaml
  //     3. Change showBrandLogo to `true` and set brandLogoAssetPath = 'assets/brand_logo.png'
  //   Option B (Hosted HTTPS logo URL):
  //     1. Change showBrandLogo to `true` and set brandLogoNetworkUrl = 'https://...'
  //   Option C (Circular vs Rounded Square frame):
  //     Adjust brandLogoCircular below (`true` for circle, `false` for rounded square).
  static const bool showBrandLogo = false;
  static const String? brandLogoAssetPath = null;
  static const String? brandLogoNetworkUrl = null;
  static const bool brandLogoCircular = true;
}

class AppTheme {
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.backgroundCream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryTeal,
        onPrimary: AppColors.backgroundCream,
        secondary: AppColors.mutedGold,
        onSecondary: AppColors.deepTeal,
        surface: AppColors.backgroundCream,
        onSurface: AppColors.textDark,
        surfaceContainerHighest: AppColors.surfaceSage,
        error: AppColors.danger,
        onError: AppColors.white,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textDark,
        displayColor: AppColors.textDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundCream,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: AppColors.backgroundCream,
          disabledBackgroundColor: AppColors.surfaceSage,
          disabledForegroundColor: AppColors.textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: AppColors.mutedGold, width: 1),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryTeal,
          side: const BorderSide(color: AppColors.mutedGold, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        hintStyle: TextStyle(
          color: AppColors.textMuted.withValues(alpha: 0.65),
          fontSize: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primaryTeal, width: 1.6),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.surfaceSage),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceSage,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.backgroundCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.mutedGold, width: 1.5),
        ),
      ),
      dividerColor: AppColors.cardBorder,
    );
  }
}
