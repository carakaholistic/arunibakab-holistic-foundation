import 'package:flutter/material.dart';

// =============================================================================
// ARUNIBAKAB MASTER BRANDING, LOGO & STYLING CONTROL FILE
// =============================================================================
// Edit this single file to update the app name, logo, colours, spacing,
// borders, shadows, and responsive layout across the entire Flutter app.
//
// REMINDER — If you change the Foundation Name, Colours, or App Icon later,
// also update these 3 external files that load outside Flutter:
//   1. web/index.html         (in GitHub — browser tab title & pre-boot screen)
//   2. web/manifest.json      (in GitHub — installed PWA name & colours)
//   3. ARUNIBAKAB_Mailer      (in Google Apps Script via arunibakab.app@gmail.com)
// =============================================================================

class AppColors {
  // Exact brand palette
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
  static const String tagline = 'Clinic Inventory, Billing & Prescription Suite';
  static const String adminLabel = 'ARUNIBAKAB Admin';
  static const String securityFooterText =
      'Secured with DataLock Shield Protection';
  static const String unregisteredMessage =
      'You are not a registered user of this app. Kindly upgrade your plan to use.';

  // ===========================================================================
  // EASY FUTURE LOGO SWITCH (Currently OFF — no logo shown beside the app name)
  // ===========================================================================
  // Option A (Bundled image — recommended):
  //   1. Upload your logo to GitHub at: assets/images/app_logo.png
  //   2. Change `showBrandLogo` below from `false` to `true`
  //   3. Set `brandLogoAssetPath = 'assets/images/app_logo.png'`
  // Option B (Hosted HTTPS logo URL):
  //   1. Change `showBrandLogo` to `true` and set `brandLogoNetworkUrl = 'https://...'`
  // Option C (Frame shape):
  //   Set `brandLogoCircular = true` for circle, or `false` for rounded square.
  static const bool showBrandLogo = false;
  static const String? brandLogoAssetPath = null;
  static const String? brandLogoNetworkUrl = null;
  static const bool brandLogoCircular = true;
}

class AppLayout {
  // Responsive Breakpoints
  static const double desktopBreakpoint = 900;
  static const double dashboardWideBreakpoint = 980;
  static const double companyWideBreakpoint = 1060;
  static const double compactBrandBreakpoint = 760;
  static const double kpiTwoColBreakpoint = 520;
  static const double splitFormBreakpoint = 480;

  // Core Structural Dimensions
  static const double sidebarWidth = 248;
  static const double loginCardMaxWidth = 460;
  static const double loaderBoxSize = 96;

  // Standard Border Radii
  static const double radiusSm = 8;
  static const double radiusMd = 10;
  static const double radiusCard = 12;
  static const double radiusCardLg = 14;
  static const double radiusModal = 18;
  static const double radiusLoader = 22;
  static const double radiusPill = 24;

  // Standard Paddings
  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(18, 16, 18, 32);
  static const EdgeInsets dashboardPadding =
      EdgeInsets.fromLTRB(18, 14, 18, 28);
  static const EdgeInsets cardPadding = EdgeInsets.all(18);
  static const EdgeInsets cardPaddingLg = EdgeInsets.all(20);
}

class AppDecorations {
  static BoxDecoration standardCard({
    double radius = AppLayout.radiusCardLg,
    Color color = AppColors.surfaceSage,
    Color borderColor = AppColors.cardBorder,
    double borderWidth = 1.2,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
    );
  }

  static BoxDecoration accentCard({
    double radius = AppLayout.radiusCard,
    Color color = AppColors.surfaceSage,
    double borderWidth = 1.2,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.mutedGold, width: borderWidth),
    );
  }

  static BoxDecoration subtleCard({
    double radius = AppLayout.radiusCard,
    double alpha = 0.65,
    double borderWidth = 1.0,
  }) {
    return BoxDecoration(
      color: AppColors.surfaceSage.withValues(alpha: alpha),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.cardBorder, width: borderWidth),
    );
  }

  static BoxDecoration topBarCard() {
    return BoxDecoration(
      color: AppColors.surfaceSage,
      borderRadius: BorderRadius.circular(AppLayout.radiusCard),
      border: Border.all(color: AppColors.mutedGold, width: 1.4),
      boxShadow: [
        BoxShadow(
          color: AppColors.deepTeal.withValues(alpha: 0.08),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  static BoxDecoration loginCard() {
    return BoxDecoration(
      color: AppColors.backgroundCream,
      borderRadius: BorderRadius.circular(AppLayout.radiusModal),
      border: Border.all(color: AppColors.mutedGold, width: 1.8),
      boxShadow: [
        BoxShadow(
          color: AppColors.deepTeal.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  static BoxDecoration loaderCard({double shadowAlpha = 0.18}) {
    return BoxDecoration(
      color: AppColors.surfaceSage,
      borderRadius: BorderRadius.circular(AppLayout.radiusLoader),
      border: Border.all(color: AppColors.mutedGold, width: 2),
      boxShadow: [
        BoxShadow(
          color: AppColors.deepTeal.withValues(alpha: shadowAlpha),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static BoxDecoration bannerHeader({
    double topRadius = 16,
    double borderWidth = 2.5,
    Color color = AppColors.primaryTeal,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.vertical(top: Radius.circular(topRadius)),
      border: Border(
        bottom: BorderSide(color: AppColors.mutedGold, width: borderWidth),
      ),
    );
  }

  static BoxDecoration pillContainer({
    Color color = AppColors.backgroundCream,
    Color borderColor = AppColors.mutedGold,
    double borderWidth = 1.2,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppLayout.radiusPill),
      border: Border.all(color: borderColor, width: borderWidth),
    );
  }
}

/// Optional plug-and-play slot for the Foundation brand logo.
/// Collapses to zero space while [AppBrand.showBrandLogo] is `false`.
class BrandLogoSlot extends StatelessWidget {
  final double size;
  final EdgeInsetsGeometry padding;

  const BrandLogoSlot({
    super.key,
    this.size = 34,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (!AppBrand.showBrandLogo) {
      return const SizedBox.shrink();
    }

    final assetPath = AppBrand.brandLogoAssetPath;
    final networkUrl = AppBrand.brandLogoNetworkUrl;

    Widget? imageChild;
    if (assetPath != null && assetPath.trim().isNotEmpty) {
      imageChild = Image.asset(
        assetPath.trim(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    } else if (networkUrl != null && networkUrl.trim().isNotEmpty) {
      imageChild = Image.network(
        networkUrl.trim(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    }

    if (imageChild == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: padding,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primaryTeal,
          shape: AppBrand.brandLogoCircular
              ? BoxShape.circle
              : BoxShape.rectangle,
          borderRadius: AppBrand.brandLogoCircular
              ? null
              : BorderRadius.circular(size * 0.2),
          border: Border.all(color: AppColors.mutedGold, width: 1.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: imageChild,
      ),
    );
  }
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
            borderRadius: BorderRadius.circular(AppLayout.radiusMd),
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
            borderRadius: BorderRadius.circular(AppLayout.radiusMd),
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
          borderRadius: BorderRadius.circular(AppLayout.radiusSm),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusSm),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusSm),
          borderSide: const BorderSide(color: AppColors.primaryTeal, width: 1.6),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusSm),
          borderSide: const BorderSide(color: AppColors.surfaceSage),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceSage,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusCard),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.backgroundCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusCardLg),
          side: const BorderSide(color: AppColors.mutedGold, width: 1.5),
        ),
      ),
      dividerColor: AppColors.cardBorder,
    );
  }
}
