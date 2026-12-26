import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/categories/presentation/categories_screen.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/receipt_detail_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_overview_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/low_stock_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/receive_stock_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/stock_adjustment_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/stock_movement_history_screen.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_detail_screen.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_form_screen.dart';
import 'package:essy_pos_flutter/features/products/presentation/products_screen.dart';
import 'package:essy_pos_flutter/features/sales/presentation/sales_receipts_screen.dart';
import 'package:essy_pos_flutter/features/settings/presentation/more_foundation_placeholder_screen.dart';
import 'package:essy_pos_flutter/shared/widgets/adaptive_pos_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String lock = '/lock';

  static const String sell = '/sell';
  static const String products = '/products';
  static const String productNew = '/products/new';
  static const String categories = '/products/categories';
  static const String stock = '/stock';
  static const String stockReceive = '/stock/receive';
  static const String stockAdjust = '/stock/adjust';
  static const String stockLowStock = '/stock/low-stock';
  static const String stockHistory = '/stock/history';
  static const String sales = '/sales';
  static const String more = '/more';
  static const String moreCashiers = '/more/cashiers';
  static const String moreShopSettings = '/more/shop-settings';

  static String productDetail(String productId) => '/products/$productId';
  static String productEdit(String productId) => '/products/$productId/edit';
  static String saleReceipt(String saleId) => '/sales/receipt/$saleId';

  static const Set<String> publicAuthGateRoutes = <String>{
    splash,
    onboarding,
    login,
    lock,
  };
}

/// Deterministic, loop-free route guard resolving the target redirect path
/// strictly from the live verified [AuthSessionControllerState].
///
/// Returns `null` when [matchedLocation] is already permitted (preventing
/// redirect loops).
String? resolveAuthRedirect({
  required AuthSessionControllerState authState,
  required String matchedLocation,
}) {
  switch (authState.status) {
    case AuthSessionStatus.initializing:
    case AuthSessionStatus.error:
      return matchedLocation == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthSessionStatus.onboardingRequired:
      return matchedLocation == AppRoutes.onboarding
          ? null
          : AppRoutes.onboarding;
    case AuthSessionStatus.unauthenticated:
      return matchedLocation == AppRoutes.login ? null : AppRoutes.login;
    case AuthSessionStatus.locked:
      return matchedLocation == AppRoutes.lock ? null : AppRoutes.lock;
    case AuthSessionStatus.authenticated:
      final session = authState.session;
      if (session == null) {
        return matchedLocation == AppRoutes.login ? null : AppRoutes.login;
      }

      // Prevent authenticated users from returning to splash, onboarding, login, or lock.
      if (AppRoutes.publicAuthGateRoutes.contains(matchedLocation)) {
        return AppRoutes.sell;
      }

      // OWNER-only route guards.
      if (matchedLocation == AppRoutes.moreCashiers &&
          !session.hasPermission(PosPermission.manageCashiers)) {
        return AppRoutes.more;
      }
      if (matchedLocation == AppRoutes.moreShopSettings &&
          !session.hasPermission(PosPermission.manageShopSettings)) {
        return AppRoutes.more;
      }

      // Catalog & Inventory management route guards (OWNER / MANAGER).
      if ((matchedLocation == AppRoutes.productNew ||
              matchedLocation.endsWith('/edit')) &&
          !session.hasPermission(PosPermission.manageProducts)) {
        return AppRoutes.products;
      }
      if (matchedLocation == AppRoutes.categories &&
          !session.hasPermission(PosPermission.manageCategories)) {
        return AppRoutes.products;
      }
      if ((matchedLocation == AppRoutes.stockReceive ||
              matchedLocation == AppRoutes.stockAdjust) &&
          !session.hasPermission(PosPermission.manageInventory)) {
        return AppRoutes.stock;
      }

      return null;
  }
}

GoRouter createEssyRouter({
  String initialLocation = AppRoutes.splash,
  AuthSessionControllerState Function()? readAuthState,
  Listenable? refreshListenable,
}) {
  final rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: readAuthState == null
        ? null
        : (context, state) => resolveAuthRedirect(
              authState: readAuthState(),
              matchedLocation: state.matchedLocation,
            ),
    routes: [
      // Phase 3B-3 Step 1 route-gate targets (Step 3 replaces placeholders with full UI).
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: _AuthRouteGatePlaceholder(
            screenKey: Key('route_gate_splash'),
            title: 'Essy POS',
            subtitle: 'Initializing local shop session...',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: _AuthRouteGatePlaceholder(
            screenKey: Key('route_gate_onboarding'),
            title: 'Shop Setup Required',
            subtitle: 'Onboarding route gate active.',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: _AuthRouteGatePlaceholder(
            screenKey: Key('route_gate_login'),
            title: 'Sign In Required',
            subtitle: 'Login route gate active.',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.lock,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: _AuthRouteGatePlaceholder(
            screenKey: Key('route_gate_lock'),
            title: 'Session Locked',
            subtitle: 'Lock route gate active.',
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdaptivePosScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sell,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: SellCartWorkspaceScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.products,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ProductsScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'new',
                    pageBuilder: (context, state) => const NoTransitionPage(
                      child: ProductFormScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'categories',
                    pageBuilder: (context, state) => const NoTransitionPage(
                      child: CategoriesScreen(),
                    ),
                  ),
                  GoRoute(
                    path: ':productId',
                    pageBuilder: (context, state) {
                      final productId = state.pathParameters['productId']!;
                      return NoTransitionPage(
                        child: ProductDetailScreen(productId: productId),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        pageBuilder: (context, state) {
                          final productId = state.pathParameters['productId']!;
                          return NoTransitionPage(
                            child: ProductFormScreen(productId: productId),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stock,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: InventoryOverviewScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'receive',
                    pageBuilder: (context, state) => NoTransitionPage(
                      child: ReceiveStockScreen(
                        initialProductId:
                            state.uri.queryParameters['productId'],
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'adjust',
                    pageBuilder: (context, state) => NoTransitionPage(
                      child: StockAdjustmentScreen(
                        initialProductId:
                            state.uri.queryParameters['productId'],
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'low-stock',
                    pageBuilder: (context, state) => const NoTransitionPage(
                      child: LowStockScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'history',
                    pageBuilder: (context, state) => NoTransitionPage(
                      child: StockMovementHistoryScreen(
                        productId: state.uri.queryParameters['productId'],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sales,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: SalesReceiptsScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'receipt/:saleId',
                    pageBuilder: (context, state) {
                      final saleId = state.pathParameters['saleId']!;
                      return NoTransitionPage(
                        child: ReceiptDetailScreen(saleId: saleId),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: MoreFoundationPlaceholderScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'cashiers',
                    pageBuilder: (context, state) => const NoTransitionPage(
                      child: _AuthRouteGatePlaceholder(
                        screenKey: Key('route_gate_more_cashiers'),
                        title: 'Cashier Management',
                        subtitle: 'OWNER-only route gate active.',
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'shop-settings',
                    pageBuilder: (context, state) => const NoTransitionPage(
                      child: _AuthRouteGatePlaceholder(
                        screenKey: Key('route_gate_more_shop_settings'),
                        title: 'Shop Settings',
                        subtitle: 'OWNER-only route gate active.',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _AuthRouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterRefreshNotifier();

  // Trigger AuthSessionController build & notify GoRouter on every auth transition.
  ref.listen<AuthSessionControllerState>(
    authSessionControllerProvider,
    (previous, next) {
      if (previous?.status != next.status ||
          previous?.session?.userId != next.session?.userId ||
          previous?.session?.role != next.session?.role) {
        refreshNotifier.refresh();
      }
    },
  );

  // Ensure AuthSessionController is eagerly initialized on router creation.
  ref.read(authSessionControllerProvider);

  final router = createEssyRouter(
    initialLocation: AppRoutes.splash,
    readAuthState: () => ref.read(authSessionControllerProvider),
    refreshListenable: refreshNotifier,
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});

/// Minimal neutral placeholder for Step-1 auth & OWNER-only route gates.
/// Replaced with full trilingual Material 3 screens in Phase 3B-3 Step 3/4.
class _AuthRouteGatePlaceholder extends StatelessWidget {
  const _AuthRouteGatePlaceholder({
    required this.screenKey,
    required this.title,
    required this.subtitle,
  });

  final Key screenKey;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: screenKey,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(subtitle, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
