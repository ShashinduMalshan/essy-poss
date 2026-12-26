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

  static String productDetail(String productId) => '/products/$productId';
  static String productEdit(String productId) => '/products/$productId/edit';
  static String saleReceipt(String saleId) => '/sales/receipt/$saleId';
}

GoRouter createEssyRouter({String initialLocation = AppRoutes.sell}) {
  final rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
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
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createEssyRouter();
  ref.onDispose(router.dispose);
  return router;
});
