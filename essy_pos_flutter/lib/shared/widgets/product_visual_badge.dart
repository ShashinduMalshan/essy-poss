import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:flutter/material.dart';

/// Lightweight, deterministic category- and unit-aware visual placeholder for
/// grocery products, with optional bounded network image rendering and instant
/// offline vector-icon fallback for 2 GB RAM Android phones.
class ProductVisualBadge extends StatelessWidget {
  const ProductVisualBadge({
    super.key,
    required this.productName,
    required this.unitType,
    this.categoryName,
    this.imageUrl,
    this.size = 52,
    this.iconSize = 26,
  });

  final String productName;
  final UnitType unitType;
  final String? categoryName;
  final String? imageUrl;
  final double size;
  final double iconSize;

  static final RegExp _driveFileIdPattern =
      RegExp(r'drive\.google\.com/file/d/([a-zA-Z0-9_-]+)');
  static final RegExp _driveUcIdPattern =
      RegExp(r'drive\.google\.com/uc\?[^#]*id=([a-zA-Z0-9_-]+)');

  /// Bounded in-memory cache of URLs that failed during this session (e.g.,
  /// offline or non-public Google Drive links) so scrolling never retries
  /// failing HTTP requests or stalls low-end Android devices.
  static final Set<String> _failedUrls = <String>{};

  /// Clears cached failed image URLs (e.g., if connectivity or sharing changes).
  static void clearFailedImageCache() => _failedUrls.clear();

  /// Converts Google Drive `/file/d/<ID>/view` share links into direct-view
  /// image URLs (`https://drive.google.com/uc?export=view&id=<ID>`).
  static String? normalizeImageUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    final match = _driveFileIdPattern.firstMatch(trimmed);
    if (match != null) {
      return 'https://drive.google.com/uc?export=view&id=${match.group(1)}';
    }
    return trimmed;
  }

  /// Resolves a fast 256px thumbnail URL for Google Drive links to avoid
  /// multi-hop redirect stalls on mobile networks.
  static String _resolveFetchUrl(String normalizedUrl) {
    final ucMatch = _driveUcIdPattern.firstMatch(normalizedUrl);
    if (ucMatch != null) {
      return 'https://lh3.googleusercontent.com/d/${ucMatch.group(1)}=w256';
    }
    return normalizedUrl;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visual = _resolveVisual(
      category: categoryName?.toLowerCase() ?? '',
      name: productName.toLowerCase(),
      unitType: unitType,
      isDark: isDark,
    );

    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: visual.background,
        borderRadius: EssyShapes.borderMedium,
      ),
      alignment: Alignment.center,
      child: Icon(
        visual.icon,
        size: iconSize,
        color: visual.foreground,
      ),
    );

    final resolvedUrl = normalizeImageUrl(imageUrl);
    if (resolvedUrl == null || _failedUrls.contains(resolvedUrl)) {
      return fallback;
    }

    final cachePx = (size * 2).round().clamp(48, 256);
    if (resolvedUrl.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: EssyShapes.borderMedium,
        child: Image.asset(
          resolvedUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: cachePx,
          cacheHeight: cachePx,
          errorBuilder: (_, __, ___) => fallback,
        ),
      );
    }

    final fetchUrl = _resolveFetchUrl(resolvedUrl);
    return ClipRRect(
      borderRadius: EssyShapes.borderMedium,
      child: Image.network(
        fetchUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: cachePx,
        cacheHeight: cachePx,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return fallback;
        },
        errorBuilder: (_, __, ___) {
          if (_failedUrls.length < 250) {
            _failedUrls.add(resolvedUrl);
          }
          return fallback;
        },
      ),
    );
  }

  static ({IconData icon, Color background, Color foreground}) _resolveVisual({
    required String category,
    required String name,
    required UnitType unitType,
    required bool isDark,
  }) {
    final combined = '$category $name';

    if (combined.contains('beverage') ||
        combined.contains('drink') ||
        combined.contains('water') ||
        combined.contains('soda') ||
        combined.contains('cola') ||
        combined.contains('juice')) {
      return (
        icon: Icons.local_drink_outlined,
        background: isDark ? const Color(0xFF172554) : const Color(0xFFDBEAFE),
        foreground: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
      );
    }
    if (combined.contains('tea') || combined.contains('coffee')) {
      return (
        icon: Icons.emoji_food_beverage_outlined,
        background: isDark ? const Color(0xFF422006) : const Color(0xFFFEF3C7),
        foreground: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
      );
    }
    if (combined.contains('dairy') ||
        combined.contains('milk') ||
        combined.contains('egg') ||
        combined.contains('cheese') ||
        combined.contains('butter')) {
      return (
        icon: Icons.egg_outlined,
        background: isDark ? const Color(0xFF1E293B) : const Color(0xFFE0F2FE),
        foreground: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1),
      );
    }
    if (combined.contains('bread') ||
        combined.contains('bakery') ||
        combined.contains('paan') ||
        combined.contains('bun') ||
        combined.contains('cake')) {
      return (
        icon: Icons.bakery_dining_outlined,
        background: isDark ? const Color(0xFF431407) : const Color(0xFFFFEDD5),
        foreground: isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C),
      );
    }
    if (combined.contains('biscuit') ||
        combined.contains('snack') ||
        combined.contains('chip') ||
        combined.contains('cracker') ||
        combined.contains('sweet')) {
      return (
        icon: Icons.cookie_outlined,
        background: isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
        foreground: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
      );
    }
    if (combined.contains('rice') ||
        combined.contains('dhal') ||
        combined.contains('grain') ||
        combined.contains('flour') ||
        combined.contains('sugar') ||
        combined.contains('spice')) {
      return (
        icon: Icons.rice_bowl_outlined,
        background: isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
        foreground: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0B6E4F),
      );
    }
    if (combined.contains('household') ||
        combined.contains('soap') ||
        combined.contains('clean') ||
        combined.contains('detergent')) {
      return (
        icon: Icons.cleaning_services_outlined,
        background: isDark ? const Color(0xFF2E1065) : const Color(0xFFEDE9FE),
        foreground: isDark ? const Color(0xFFC4B5FD) : const Color(0xFF6D28D9),
      );
    }
    if (combined.contains('oil') || combined.contains('cooking')) {
      return (
        icon: Icons.kitchen_outlined,
        background: isDark ? const Color(0xFF3F2305) : const Color(0xFFFEF9C3),
        foreground: isDark ? const Color(0xFFFDE047) : const Color(0xFFA16207),
      );
    }

    return switch (unitType) {
      UnitType.KG || UnitType.G => (
          icon: Icons.scale_outlined,
          background:
              isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
          foreground:
              isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0B6E4F),
        ),
      UnitType.L || UnitType.ML => (
          icon: Icons.water_drop_outlined,
          background:
              isDark ? const Color(0xFF172554) : const Color(0xFFDBEAFE),
          foreground:
              isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
        ),
      UnitType.PACK => (
          icon: Icons.inventory_2_outlined,
          background:
              isDark ? const Color(0xFF431407) : const Color(0xFFFFEDD5),
          foreground:
              isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C),
        ),
      UnitType.PCS => (
          icon: Icons.shopping_bag_outlined,
          background:
              isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          foreground:
              isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
        ),
    };
  }
}
