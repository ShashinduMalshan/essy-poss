import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  static const Key screenKey = Key('products_screen');
  static const Key searchFieldKey = Key('products_search_field');
  static const Key newProductButtonKey = Key('products_new_button');
  static const Key categoriesButtonKey = Key('products_categories_button');
  static const Key loadSampleCatalogButtonKey =
      Key('products_load_sample_catalog_button');
  static const Key loadSampleCatalogActionKey =
      Key('products_load_sample_catalog_action');

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  late final TextEditingController _searchController;
  bool _isImportingSample = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(productFilterControllerProvider).query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSampleCatalog() async {
    if (_isImportingSample) {
      return;
    }
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return;
    }
    setState(() => _isImportingSample = true);
    try {
      final result = await ref
          .read(sampleCatalogSeederProvider)
          .importIntoActiveShop(session: session);
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      switch (result) {
        case PosSuccess<int>(data: final addedCount):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(l10n.productsSampleCatalogLoaded(addedCount))),
          );
        case PosError<int>(message: final msg):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isImportingSample = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final filter = ref.watch(productFilterControllerProvider);
    final bootstrapAsync = ref.watch(shopFoundationBootstrapProvider);
    final categoriesAsync = ref.watch(allShopCategoriesProvider);
    final productsAsync = ref.watch(filteredProductsProvider);

    final productCount = productsAsync.valueOrNull?.length ?? 0;
    final canManageProducts =
        ref.watch(hasPermissionProvider(PosPermission.manageProducts));

    return Scaffold(
      key: ProductsScreen.screenKey,
      appBar: AppBar(
        title: Text(
          l10n.productsHeaderTitle(productCount),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (canManageProducts)
            IconButton(
              key: ProductsScreen.loadSampleCatalogActionKey,
              tooltip: l10n.productsLoadSampleCatalogCta,
              onPressed: _isImportingSample ? null : _loadSampleCatalog,
              icon: _isImportingSample
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_for_offline_outlined),
            ),
        ],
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
          child: Padding(
            padding: EdgeInsets.all(spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.statusStartupErrorTitle,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing.md),
                FilledButton.icon(
                  onPressed: () =>
                      ref.invalidate(shopFoundationBootstrapProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.statusRetryAction),
                ),
              ],
            ),
          ),
        ),
        data: (_) => Column(
          children: [
            _SearchAndFilterHeader(
              searchController: _searchController,
              filter: filter,
              categories:
                  categoriesAsync.valueOrNull ?? const <CategoryModel>[],
              onOpenCategories: () => context.go(AppRoutes.categories),
              onCreateProduct: () => context.go(AppRoutes.productNew),
              onQueryChanged: (q) => ref
                  .read(productFilterControllerProvider.notifier)
                  .setQuery(q),
              onClearQuery: () {
                _searchController.clear();
                ref.read(productFilterControllerProvider.notifier).setQuery('');
              },
              onSearchModeChanged: (mode) => ref
                  .read(productFilterControllerProvider.notifier)
                  .setSearchMode(mode),
              onStatusFilterChanged: (status) => ref
                  .read(productFilterControllerProvider.notifier)
                  .setStatusFilter(status),
              onCategorySelected: (catId) => ref
                  .read(productFilterControllerProvider.notifier)
                  .setCategoryId(catId),
            ),
            const Divider(height: 1),
            Expanded(
              child: productsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.lg),
                    child: Text(l10n.statusStartupErrorTitle),
                  ),
                ),
                data: (products) {
                  if (products.isEmpty) {
                    return _EmptyProductsState(
                      onCreateTap: () => context.go(AppRoutes.productNew),
                      onLoadSampleTap: canManageProducts && !_isImportingSample
                          ? _loadSampleCatalog
                          : null,
                    );
                  }
                  final canLoadMore =
                      products.length >= filter.limit && filter.limit < 250;
                  return ListView.separated(
                    padding: EdgeInsets.all(spacing.md),
                    itemCount: products.length + (canLoadMore ? 1 : 0),
                    separatorBuilder: (_, __) => SizedBox(height: spacing.sm),
                    itemBuilder: (context, index) {
                      if (index == products.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: spacing.sm),
                          child: OutlinedButton(
                            onPressed: () => ref
                                .read(productFilterControllerProvider.notifier)
                                .loadNextPage(),
                            child: Text(l10n.productsLoadMore),
                          ),
                        );
                      }
                      final product = products[index];
                      return _ProductListTile(
                        product: product,
                        onTap: () => context.go(
                          AppRoutes.productDetail(product.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchAndFilterHeader extends StatelessWidget {
  const _SearchAndFilterHeader({
    required this.searchController,
    required this.filter,
    required this.categories,
    required this.onOpenCategories,
    required this.onCreateProduct,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onSearchModeChanged,
    required this.onStatusFilterChanged,
    required this.onCategorySelected,
  });

  final TextEditingController searchController;
  final ProductSearchFilter filter;
  final List<CategoryModel> categories;
  final VoidCallback onOpenCategories;
  final VoidCallback onCreateProduct;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<ProductSearchMode> onSearchModeChanged;
  final ValueChanged<ProductStatusFilter> onStatusFilterChanged;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.essySpacing;
    final visibleCategories = categories
        .where((c) => c.isActive || c.hasProducts || c.id == filter.categoryId)
        .toList(growable: false);

    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        spacing.sm,
        spacing.md,
        spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.xs,
            children: [
              FilledButton.icon(
                key: ProductsScreen.newProductButtonKey,
                onPressed: onCreateProduct,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.productsNewCta),
              ),
              OutlinedButton.icon(
                key: ProductsScreen.categoriesButtonKey,
                onPressed: onOpenCategories,
                icon: const Icon(Icons.category_outlined, size: 18),
                label: Text(l10n.productsCategoriesCta),
              ),
            ],
          ),
          SizedBox(height: spacing.sm),
          TextField(
            key: ProductsScreen.searchFieldKey,
            controller: searchController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.productsSearchPlaceholder,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filter.query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClearQuery,
                      icon: const Icon(Icons.close),
                      tooltip: l10n.actionClearEntry,
                    ),
            ),
          ),
          SizedBox(height: spacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _CompactChoiceChip(
                  chipKey: const Key('mode_chip_auto'),
                  label: l10n.productsSearchModeAuto,
                  selected: filter.searchMode == ProductSearchMode.auto,
                  onSelected: () => onSearchModeChanged(ProductSearchMode.auto),
                ),
                SizedBox(width: spacing.xs),
                _CompactChoiceChip(
                  chipKey: const Key('mode_chip_name'),
                  label: l10n.productsSearchModeName,
                  selected: filter.searchMode == ProductSearchMode.name,
                  onSelected: () => onSearchModeChanged(ProductSearchMode.name),
                ),
                SizedBox(width: spacing.xs),
                _CompactChoiceChip(
                  chipKey: const Key('mode_chip_barcode'),
                  label: l10n.productsSearchModeBarcode,
                  selected:
                      filter.searchMode == ProductSearchMode.barcodePrefix ||
                          filter.searchMode == ProductSearchMode.barcodeExact,
                  onSelected: () =>
                      onSearchModeChanged(ProductSearchMode.barcodePrefix),
                ),
                SizedBox(width: spacing.xs),
                _CompactChoiceChip(
                  chipKey: const Key('mode_chip_sku'),
                  label: l10n.productsSearchModeSku,
                  selected: filter.searchMode == ProductSearchMode.sku,
                  onSelected: () => onSearchModeChanged(ProductSearchMode.sku),
                ),
                SizedBox(width: spacing.md),
                _CompactChoiceChip(
                  chipKey: const Key('status_chip_active'),
                  label: l10n.productsFilterActive,
                  selected:
                      filter.statusFilter == ProductStatusFilter.activeOnly,
                  onSelected: () =>
                      onStatusFilterChanged(ProductStatusFilter.activeOnly),
                ),
                SizedBox(width: spacing.xs),
                _CompactChoiceChip(
                  chipKey: const Key('status_chip_inactive'),
                  label: l10n.productsFilterInactive,
                  selected:
                      filter.statusFilter == ProductStatusFilter.inactiveOnly,
                  onSelected: () =>
                      onStatusFilterChanged(ProductStatusFilter.inactiveOnly),
                ),
                SizedBox(width: spacing.xs),
                _CompactChoiceChip(
                  chipKey: const Key('status_chip_all'),
                  label: l10n.productsFilterAll,
                  selected: filter.statusFilter == ProductStatusFilter.all,
                  onSelected: () =>
                      onStatusFilterChanged(ProductStatusFilter.all),
                ),
              ],
            ),
          ),
          if (visibleCategories.isNotEmpty) ...[
            SizedBox(height: spacing.xs),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    key: const Key('category_filter_all'),
                    label: Text(l10n.sellFilterAll),
                    selected: filter.categoryId == null,
                    onSelected: (_) => onCategorySelected(null),
                  ),
                  for (final cat in visibleCategories) ...[
                    SizedBox(width: spacing.xs),
                    FilterChip(
                      key: Key('category_filter_${cat.id}'),
                      label: Text(
                        cat.isActive
                            ? cat.name
                            : '${cat.name} (${l10n.categoriesStatusInactive})',
                      ),
                      selected: filter.categoryId == cat.id,
                      onSelected: (_) => onCategorySelected(
                        filter.categoryId == cat.id ? null : cat.id,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompactChoiceChip extends StatelessWidget {
  const _CompactChoiceChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({
    required this.product,
    required this.onTap,
  });

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ext = context.essyColors;
    final spacing = context.essySpacing;

    final stockText =
        '${LkrMoney.formatQuantity(product.currentStockMilli)} ${product.unitType.displayLabel}';
    final barcodeDisplay = product.barcode ?? l10n.labelNone;

    return Card(
      child: InkWell(
        key: Key('product_tile_${product.id}'),
        borderRadius: EssyShapes.borderMedium,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      l10n.productsRowSubtitle(
                        barcodeDisplay,
                        LkrMoney.formatQuantity(product.currentStockMilli),
                        product.unitType.displayLabel,
                      ),
                      style: theme.textTheme.bodyMedium,
                    ),
                    SizedBox(height: spacing.xs),
                    Wrap(
                      spacing: spacing.xs,
                      runSpacing: spacing.xs,
                      children: [
                        if (product.sku != null)
                          _BadgePill(
                            text: 'SKU: ${product.sku}',
                            bg: theme.colorScheme.surfaceContainerHighest,
                            fg: theme.colorScheme.onSurfaceVariant,
                          ),
                        if (product.categoryName != null)
                          _BadgePill(
                            text: product.hasInactiveCategory
                                ? '${product.categoryName} (${l10n.productsInactiveCategoryBadge})'
                                : product.categoryName!,
                            bg: product.hasInactiveCategory
                                ? ext.warningContainer
                                : theme.colorScheme.tertiaryContainer,
                            fg: product.hasInactiveCategory
                                ? ext.onWarningContainer
                                : theme.colorScheme.onTertiaryContainer,
                          ),
                        if (!product.isActive)
                          _BadgePill(
                            text: l10n.productsStatusInactive,
                            bg: theme.colorScheme.errorContainer,
                            fg: theme.colorScheme.onErrorContainer,
                          ),
                        if (product.isOutOfStock)
                          _BadgePill(
                            text: l10n.sellOutOfStock,
                            bg: theme.colorScheme.errorContainer,
                            fg: theme.colorScheme.onErrorContainer,
                          )
                        else if (product.isLowStock)
                          _BadgePill(
                            text: l10n.sellLowStock,
                            bg: ext.warningContainer,
                            fg: ext.onWarningContainer,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: spacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    LkrMoney.format(product.sellingPriceCents),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    stockText,
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.text,
    required this.bg,
    required this.fg,
  });

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: EssyShapes.borderExtraSmall,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}

class _EmptyProductsState extends StatelessWidget {
  const _EmptyProductsState({
    required this.onCreateTap,
    this.onLoadSampleTap,
  });

  final VoidCallback onCreateTap;
  final VoidCallback? onLoadSampleTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: theme.colorScheme.outline,
            ),
            SizedBox(height: spacing.md),
            Text(
              l10n.productsEmptyTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.xs),
            Text(
              l10n.productsEmptySubtitle,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.lg),
            FilledButton.icon(
              onPressed: onCreateTap,
              icon: const Icon(Icons.add),
              label: Text(l10n.productsNewCta),
            ),
            if (onLoadSampleTap != null) ...[
              SizedBox(height: spacing.sm),
              OutlinedButton.icon(
                key: ProductsScreen.loadSampleCatalogButtonKey,
                onPressed: onLoadSampleTap,
                icon: const Icon(Icons.download_for_offline_outlined),
                label: Text(l10n.productsLoadSampleCatalogCta),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
