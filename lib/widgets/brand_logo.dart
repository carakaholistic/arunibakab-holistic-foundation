import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Optional plug-and-play slot for the Foundation brand logo.
///
/// While [AppBrand.showBrandLogo] is `false` (current default), this widget
/// collapses cleanly to zero size with zero extra spacing, so only the text
/// "ARUNIBAKAB Holistic Healthcare Foundation" appears.
///
/// Whenever you are ready to display a logo across the Login screen and Top Bar
/// automatically, set [AppBrand.showBrandLogo] to `true` and provide either
/// [AppBrand.brandLogoAssetPath] or [AppBrand.brandLogoNetworkUrl] in
/// `lib/theme/app_theme.dart`.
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
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    } else if (networkUrl != null && networkUrl.trim().isNotEmpty) {
      imageChild = Image.network(
        networkUrl.trim(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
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
