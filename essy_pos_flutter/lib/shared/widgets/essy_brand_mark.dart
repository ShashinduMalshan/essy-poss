import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:flutter/material.dart';

/// Reusable Essy POS brand wordmark and optional cart emblem.
///
/// Uses high-contrast white/dark-emerald ink for "Essy" paired with
/// accent orange (`#F97316`) for "POS", matching the modern showcase identity.
class EssyBrandMark extends StatelessWidget {
  const EssyBrandMark({
    super.key,
    this.onDark = true,
    this.showIcon = true,
    this.fontSize = 20,
    this.iconSize = 24,
  });

  final bool onDark;
  final bool showIcon;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = context.essyColors;
    final primaryWordColor =
        onDark ? Colors.white : theme.colorScheme.onSurface;
    final iconColor = onDark ? Colors.white : theme.colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showIcon) ...[
          Icon(
            Icons.shopping_cart_outlined,
            size: iconSize,
            color: iconColor,
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Essy ',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: primaryWordColor,
                    letterSpacing: -0.3,
                  ),
                ),
                TextSpan(
                  text: 'POS',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: ext.accentOrange,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
