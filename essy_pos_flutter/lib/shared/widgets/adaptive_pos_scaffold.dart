import 'dart:async';

import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Adaptive cross-platform POS navigation shell.
///
/// - Mobile (`width < 720dp`): Bottom Material 3 [NavigationBar] with 5 primary
///   sections (`Sell`, `Products`, `Stock`, `Sales`, `More`) optimized for
///   one-handed cashier reach.
/// - Desktop & Tablet (`width >= 720dp`): Left Material 3 [NavigationRail] with
///   live offline-ready status badge.
class AdaptivePosScaffold extends ConsumerWidget {
  const AdaptivePosScaffold({
    super.key,
    required this.navigationShell,
  });

  static const Key mobileNavigationBarKey = Key('pos_mobile_navigation_bar');
  static const Key desktopNavigationRailKey =
      Key('pos_desktop_navigation_rail');

  final StatefulNavigationShell navigationShell;

  void _onSelectBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final useDesktopRail = EssyBreakpoints.useDesktopRail(width);

    final items = <_PosNavItem>[
      _PosNavItem(
        label: l10n.navSell,
        icon: Icons.point_of_sale_outlined,
        selectedIcon: Icons.point_of_sale,
      ),
      _PosNavItem(
        label: l10n.navProducts,
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2,
      ),
      _PosNavItem(
        label: l10n.navStock,
        icon: Icons.warehouse_outlined,
        selectedIcon: Icons.warehouse,
      ),
      _PosNavItem(
        label: l10n.navSales,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
      ),
      _PosNavItem(
        label: l10n.navMore,
        icon: Icons.menu_outlined,
        selectedIcon: Icons.menu,
      ),
    ];

    void recordActivity() {
      unawaited(
        ref.read(authSessionControllerProvider.notifier).recordUserActivity(),
      );
    }

    if (useDesktopRail) {
      final theme = Theme.of(context);
      final bootstrapState = ref.watch(shopFoundationBootstrapProvider);
      return Listener(
        key: const Key('pos_activity_listener'),
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => recordActivity(),
        child: Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                NavigationRail(
                  key: desktopNavigationRailKey,
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onSelectBranch,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.storefront,
                          color: theme.colorScheme.primary,
                          size: 28,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.appName,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _OfflineStatusPill(
                          isReady: bootstrapState.hasValue,
                          label: l10n.statusOfflineReady,
                        ),
                      ],
                    ),
                  ),
                  destinations: [
                    for (final item in items)
                      NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        ),
      );
    }

    return Listener(
      key: const Key('pos_activity_listener'),
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => recordActivity(),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: navigationShell,
        ),
        bottomNavigationBar: NavigationBar(
          key: mobileNavigationBarKey,
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onSelectBranch,
          destinations: [
            for (final item in items)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
          ],
        ),
      ),
    );
  }
}

class _PosNavItem {
  const _PosNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _OfflineStatusPill extends StatelessWidget {
  const _OfflineStatusPill({
    required this.isReady,
    required this.label,
  });

  final bool isReady;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ext = context.essyColors;
    final bg = isReady ? ext.successContainer : ext.warningContainer;
    final fg = isReady ? ext.onSuccessContainer : ext.onWarningContainer;
    return Container(
      constraints: const BoxConstraints(maxWidth: 96),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: EssyShapes.borderExtraSmall,
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
        textAlign: TextAlign.center,
      ),
    );
  }
}
