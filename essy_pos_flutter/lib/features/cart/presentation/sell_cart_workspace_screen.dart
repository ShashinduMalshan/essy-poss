import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_error_messages.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Phase 2B-1 Sell workspace connecting indexed offline product lookup to the
/// persistent crash-resilient [CartPanel] (checkout & payment land in Phase 2B-2).
class SellCartWorkspaceScreen extends ConsumerStatefulWidget {
  const SellCartWorkspaceScreen({super.key});

  static const Key screenKey = Key('sell_cart_workspace_screen');
  static const Key mobileCartTabKey = Key('sell_mobile_cart_tab');
  static const Key mobileCatalogTabKey = Key('sell_mobile_catalog_tab');

  @override
  ConsumerState<SellCartWorkspaceScreen> createState() =>
      _SellCartWorkspaceScreenState();
}

class _SellCartWorkspaceScreenState
    extends ConsumerState<SellCartWorkspaceScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showCartOnMobile = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addProduct(ProductModel product) async {
    final res = await ref.read(cartControllerProvider).addProduct(product.id);
    if (!mounted) {
      return;
    }
    if (res case PosError<CartSummary>(message: final msg, code: final code)) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeCartError(l10n, code, msg))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final width = MediaQuery.sizeOf(context).width;
    final twoPane = EssyBreakpoints.useTwoPaneBilling(width);
    final bootstrapAsync = ref.watch(shopFoundationBootstrapProvider);
    final cart = ref.watch(activeCartProvider).valueOrNull ?? CartSummary.empty;

    return Scaffold(
      key: SellCartWorkspaceScreen.screenKey,
      appBar: AppBar(
        title: Text(
          l10n.sellHeaderTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: bootstrapAsync.when(
        loading: () => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: spacing.md),
              Text(l10n.statusInitializingDb),
            ],
          ),
        ),
        error: (_, __) => Center(
          child: FilledButton.icon(
            onPressed: () => ref.invalidate(shopFoundationBootstrapProvider),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.statusRetryAction),
          ),
        ),
        data: (snapshot) {
          final shopId =
              ref.watch(authenticatedSessionContextProvider)?.shopId ??
                  snapshot?.shopId;
          if (shopId == null) {
            return Center(
              child: Text(l10n.statusInitializingDb),
            );
          }
          final catalogPane = _QuickCatalogPane(
            shopId: shopId,
            searchController: _searchController,
            searchQuery: _searchQuery,
            onQueryChanged: (q) => setState(() => _searchQuery = q),
            onAddProduct: _addProduct,
          );

          if (twoPane) {
            return Row(
              children: [
                Expanded(flex: 58, child: catalogPane),
                const VerticalDivider(width: 1),
                const Expanded(flex: 42, child: CartPanel()),
              ],
            );
          }

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.md,
                  spacing.xs,
                  spacing.md,
                  spacing.xs,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _showCartOnMobile
                          ? OutlinedButton(
                              key: SellCartWorkspaceScreen.mobileCatalogTabKey,
                              onPressed: () =>
                                  setState(() => _showCartOnMobile = false),
                              child: Text(
                                l10n.sellQuickCatalogTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : FilledButton(
                              key: SellCartWorkspaceScreen.mobileCatalogTabKey,
                              onPressed: () =>
                                  setState(() => _showCartOnMobile = false),
                              child: Text(
                                l10n.sellQuickCatalogTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                    ),
                    SizedBox(width: spacing.sm),
                    Expanded(
                      child: _showCartOnMobile
                          ? FilledButton(
                              key: SellCartWorkspaceScreen.mobileCartTabKey,
                              onPressed: () =>
                                  setState(() => _showCartOnMobile = true),
                              child: Text(
                                l10n.sellViewCartCta(cart.itemCount),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : OutlinedButton(
                              key: SellCartWorkspaceScreen.mobileCartTabKey,
                              onPressed: () =>
                                  setState(() => _showCartOnMobile = true),
                              child: Text(
                                l10n.sellViewCartCta(cart.itemCount),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _showCartOnMobile ? const CartPanel() : catalogPane,
              ),
              if (!_showCartOnMobile && cart.isNotEmpty)
                Container(
                  color: theme.colorScheme.primaryContainer,
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.md,
                    vertical: spacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l10n.sellViewCartCta(cart.itemCount)} • '
                          '${LkrMoney.format(cart.subtotalCents)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      FilledButton(
                        key: const Key('sell_open_cart_dock_button'),
                        onPressed: () =>
                            setState(() => _showCartOnMobile = true),
                        child: Text(l10n.sellCartTitle),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickCatalogPane extends ConsumerWidget {
  const _QuickCatalogPane({
    required this.shopId,
    required this.searchController,
    required this.searchQuery,
    required this.onQueryChanged,
    required this.onAddProduct,
  });

  final String shopId;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<ProductModel> onAddProduct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final repo = ref.watch(productRepositoryProvider);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(spacing.md),
          child: TextField(
            key: const Key('sell_catalog_search_field'),
            controller: searchController,
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: l10n.sellSearchPlaceholder,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        searchController.clear();
                        onQueryChanged('');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: StreamBuilder<List<ProductModel>>(
            stream: repo.watchProducts(
              shopId: shopId,
              filter: ProductSearchFilter(
                query: searchQuery,
                statusFilter: ProductStatusFilter.activeOnly,
                limit: 80,
              ),
            ),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final products = snapshot.data!;
              if (products.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.lg),
                    child: Text(l10n.sellEmptyCatalog),
                  ),
                );
              }
              return ListView.separated(
                padding: EdgeInsets.all(spacing.md),
                itemCount: products.length,
                separatorBuilder: (_, __) => SizedBox(height: spacing.sm),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Card(
                    child: InkWell(
                      key: Key('sell_add_product_${product.id}'),
                      borderRadius: EssyShapes.borderMedium,
                      onTap: () => onAddProduct(product),
                      child: Padding(
                        padding: EdgeInsets.all(spacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: theme.textTheme.titleMedium,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    l10n.sellStockLeft(
                                      LkrMoney.formatQuantity(
                                        product.currentStockMilli,
                                      ),
                                      product.unitType.displayLabel,
                                    ),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: spacing.sm),
                            Text(
                              LkrMoney.format(product.sellingPriceCents),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: spacing.xs),
                            Icon(
                              Icons.add_circle_outline,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
