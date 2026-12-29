import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_brand_mark.dart';
import 'package:flutter/material.dart';

/// Deep-emerald (`#0B6E4F`) top AppBar for Essy POS screens.
///
/// Supports either the branded [EssyBrandMark] (default on Sell) or a
/// localized screen title, plus an optional circular cashier initials avatar.
class EssyPosAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EssyPosAppBar({
    super.key,
    this.title,
    this.showBrandMark = false,
    this.cashierInitials,
    this.onCashierTap,
    this.leading,
    this.actions,
  });

  static const Key cashierAvatarKey = Key('essy_app_bar_cashier_avatar');

  final String? title;
  final bool showBrandMark;
  final String? cashierInitials;
  final VoidCallback? onCashierTap;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headerBg =
        isDark ? EssyColors.darkGreen : EssyColors.kadeEmeraldLight;

    final resolvedActions = <Widget>[
      if (actions != null) ...actions!,
      if (cashierInitials != null && cashierInitials!.trim().isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Semantics(
            button: onCashierTap != null,
            child: InkWell(
              key: cashierAvatarKey,
              onTap: onCashierTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.85),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  cashierInitials!,
                  style: const TextStyle(
                    color: EssyColors.darkGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ),
    ];

    return AppBar(
      backgroundColor: headerBg,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: leading,
      title: showBrandMark
          ? const EssyBrandMark(onDark: true, showIcon: true)
          : Text(
              title ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
      actions: resolvedActions,
    );
  }
}
