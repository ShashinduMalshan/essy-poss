import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_error_messages.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_brand_mark.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_empty_error_state.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_pos_app_bar.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_status_badge.dart';
import 'package:essy_pos_flutter/shared/widgets/product_visual_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Main Sell workspace matching the exact clean Sri Lankan Grocery POS mockup:
/// - Clean white top header with cashier avatar, shop name, lock button & offline badge
/// - Rounded search bar with barcode icon
/// - Horizontal category filter pills from real SQLite categories
/// - Spacious 2-column mobile (3–4 col tablet) product cards with real photos,
///   stock badges, bold LKR prices, and emerald `+` / inline stepper buttons
/// - Floating dark-emerald cart bar with orange `View Cart & Pay →` CTA
class SellCartWorkspaceScreen extends ConsumerStatefulWidget {
  const SellCartWorkspaceScreen({super.key});

  static const Key screenKey = Key('sell_cart_workspace_screen');
  static const Key mobileCartTabKey = Key('sell_mobile_cart_tab');
  static const Key mobileCatalogTabKey = Key('sell_mobile_catalog_tab');
  static const Key searchFieldKey = Key('sell_catalog_search_field');
  static const Key shopBannerKey = Key('sell_shop_banner');
  static const Key categoryAllChipKey = Key('sell_category_chip_all');
  static const Key categoryListKey = Key('sell_category_list');
  static const Key productGridKey = Key('sell_product_grid');
  static const Key openCartDockButtonKey = Key('sell_open_cart_dock_button');
  static const Key lockCounterButtonKey = Key('sell_lock_counter_button');

  static Key categoryChipKey(String categoryId) =>
      Key('sell_category_chip_$categoryId');

  static Key productCardKey(String productId) =>
      Key('sell_add_product_$productId');

  @override
  ConsumerState<SellCartWorkspaceScreen> createState() =>
      _SellCartWorkspaceScreenState();
}

class _SellCartWorkspaceScreenState
    extends ConsumerState<SellCartWorkspaceScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;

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

  Future<void> _decreaseProduct(ProductModel product) async {
    final res =
        await ref.read(cartControllerProvider).decreaseQuantity(product.id);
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

  static String _initialsForName(String? fullName) {
    final cleaned =
        (fullName ?? '').replaceAll(RegExp(r'\([^)]*\)'), '').trim();
    if (cleaned.isEmpty) {
      return 'EP';
    }
    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) {
      return 'EP';
    }
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final width = MediaQuery.sizeOf(context).width;
    final twoPane = EssyBreakpoints.useTwoPaneBilling(width);
    final sessionHeader = ref.watch(
      authenticatedSessionContextProvider.select(
        (s) => s == null
            ? null
            : (
                shopId: s.shopId,
                shopName: s.shopName,
                userFullName: s.userFullName,
              ),
      ),
    );
    final cashierName = sessionHeader?.userFullName ?? l10n.sellDefaultCounter;
    final initials = _initialsForName(sessionHeader?.userFullName);

    Widget buildWorkspace({
      required String shopId,
      required String shopName,
    }) {
      final catalogPane = _SellCatalogPane(
        shopId: shopId,
        shopName: shopName,
        cashierName: cashierName,
        cashierInitials: initials,
        showMobileHeader: !twoPane,
        searchController: _searchController,
        searchQuery: _searchQuery,
        selectedCategoryId: _selectedCategoryId,
        onLockCounter: () =>
            ref.read(authSessionControllerProvider.notifier).lockSession(),
        onQueryChanged: (q) => setState(() => _searchQuery = q),
        onCategorySelected: (catId) =>
            setState(() => _selectedCategoryId = catId),
        onAddProduct: _addProduct,
        onDecreaseProduct: _decreaseProduct,
      );

      if (twoPane) {
        return Row(
          children: [
            Expanded(flex: 60, child: catalogPane),
            VerticalDivider(
              width: 1,
              color: theme.colorScheme.outlineVariant,
            ),
            const Expanded(flex: 40, child: CartPanel()),
          ],
        );
      }

      // Mobile single-pane: Catalog <-> Cart with floating dark-emerald dock
      final showCartOnMobile = ref.watch(mobileCartOverlayVisibleProvider);
      if (showCartOnMobile) {
        return CartPanel(
          onBackToCatalog: () =>
              ref.read(mobileCartOverlayVisibleProvider.notifier).state = false,
        );
      }

      return Stack(
        children: [
          catalogPane,
          // Keep mobileCatalogTabKey & mobileCartTabKey accessible in top-right / floating dock
          _MobileCartDockOverlay(
            horizontalInset: spacing.md,
            bottomInset: spacing.sm,
            onOpenCart: () => ref
                .read(mobileCartOverlayVisibleProvider.notifier)
                .state = true,
          ),
        ],
      );
    }

    final Widget bodyContent;
    if (sessionHeader != null) {
      // Verified authenticated session is already active: render immediately
      // without blocking on unrelated bootstrap refreshes.
      bodyContent = buildWorkspace(
        shopId: sessionHeader.shopId,
        shopName: sessionHeader.shopName,
      );
    } else {
      final bootstrapAsync = ref.watch(shopFoundationBootstrapProvider);
      bodyContent = bootstrapAsync.when(
        loading: () => EssyEmptyErrorState.loading(
          title: l10n.statusInitializingDb,
        ),
        error: (_, __) => EssyEmptyErrorState(
          icon: Icons.error_outline_rounded,
          title: l10n.statusStartupErrorTitle,
          isError: true,
          actionLabel: l10n.statusRetryAction,
          onAction: () => ref.invalidate(shopFoundationBootstrapProvider),
        ),
        data: (snapshot) {
          if (snapshot == null) {
            return EssyEmptyErrorState.loading(
              title: l10n.statusInitializingDb,
            );
          }
          return buildWorkspace(
            shopId: snapshot.shopId,
            shopName: snapshot.shopName,
          );
        },
      );
    }

    return Scaffold(
      key: SellCartWorkspaceScreen.screenKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: twoPane
          ? EssyPosAppBar(
              showBrandMark: true,
              cashierInitials: initials,
            )
          : null,
      body: SafeArea(
        top: !twoPane,
        child: bodyContent,
      ),
    );
  }
}

class _MobileCartDockOverlay extends ConsumerWidget {
  const _MobileCartDockOverlay({
    required this.horizontalInset,
    required this.bottomInset,
    required this.onOpenCart,
  });

  final double horizontalInset;
  final double bottomInset;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dockSummary = ref.watch(
      activeCartProvider.select(
        (a) => (
          itemCount: a.valueOrNull?.itemCount ?? 0,
          subtotalCents: a.valueOrNull?.subtotalCents ?? 0,
        ),
      ),
    );

    if (dockSummary.itemCount > 0) {
      return Positioned(
        left: horizontalInset,
        right: horizontalInset,
        bottom: bottomInset,
        child: _FloatingEmeraldCartBar(
          itemCount: dockSummary.itemCount,
          subtotalCents: dockSummary.subtotalCents,
          onOpenCart: onOpenCart,
        ),
      );
    }

    return Positioned(
      right: horizontalInset,
      bottom: bottomInset,
      child: Semantics(
        button: true,
        child: FloatingActionButton.extended(
          key: SellCartWorkspaceScreen.mobileCartTabKey,
          heroTag: null,
          elevation: 2,
          backgroundColor: EssyColors.darkGreen,
          foregroundColor: Colors.white,
          onPressed: onOpenCart,
          icon: const Icon(Icons.shopping_cart_outlined),
          label: Text(l10n.sellViewCartCta(0)),
        ),
      ),
    );
  }
}

class _FloatingEmeraldCartBar extends StatelessWidget {
  const _FloatingEmeraldCartBar({
    required this.itemCount,
    required this.subtotalCents,
    required this.onOpenCart,
  });

  final int itemCount;
  final int subtotalCents;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ext = context.essyColors;

    return Material(
      key: SellCartWorkspaceScreen.mobileCartTabKey,
      color: EssyColors.darkGreen,
      elevation: 4,
      borderRadius: EssyShapes.borderLarge,
      child: InkWell(
        borderRadius: EssyShapes.borderLarge,
        onTap: onOpenCart,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const Icon(
                Icons.shopping_basket_outlined,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.sellViewCartCta(itemCount),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withOpacity(0.85),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      LkrMoney.format(subtotalCents),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: SellCartWorkspaceScreen.openCartDockButtonKey,
                style: FilledButton.styleFrom(
                  backgroundColor: ext.accentOrange,
                  foregroundColor: ext.onAccentOrange,
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: EssyShapes.borderMedium,
                  ),
                ),
                onPressed: onOpenCart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.sellCartTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SellCatalogPane extends ConsumerWidget {
  const _SellCatalogPane({
    required this.shopId,
    required this.shopName,
    required this.cashierName,
    required this.cashierInitials,
    required this.showMobileHeader,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategoryId,
    required this.onLockCounter,
    required this.onQueryChanged,
    required this.onCategorySelected,
    required this.onAddProduct,
    required this.onDecreaseProduct,
  });

  final String shopId;
  final String shopName;
  final String cashierName;
  final String cashierInitials;
  final bool showMobileHeader;
  final TextEditingController searchController;
  final String searchQuery;
  final String? selectedCategoryId;
  final VoidCallback onLockCounter;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onCategorySelected;
  final ValueChanged<ProductModel> onAddProduct;
  final ValueChanged<ProductModel> onDecreaseProduct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final categoriesAsync = ref.watch(activeShopCategoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? const <CategoryModel>[];

    final effectiveCategoryId = selectedCategoryId != null &&
            categories.any((c) => c.id == selectedCategoryId)
        ? selectedCategoryId
        : null;

    final productsAsync = ref.watch(
      sellCatalogProductsProvider(
        SellCatalogQuery(
          shopId: shopId,
          query: searchQuery,
          categoryId: effectiveCategoryId,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Clean White Top Header matching the mockup (Avatar + Shop + Cashier + Lock + Offline)
        Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            spacing.sm,
            spacing.md,
            spacing.xs,
          ),
          child: _CleanShopHeader(
            shopName: shopName,
            cashierPrompt: l10n.sellTapItemsPrompt(cashierName),
            cashierInitials: cashierInitials,
            offlineLabel: l10n.statusOfflineReady,
            showLockButton: showMobileHeader,
            onLockCounter: onLockCounter,
          ),
        ),

        // Rounded Search Input with Barcode Icon
        Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            spacing.xs,
            spacing.md,
            spacing.sm,
          ),
          child: TextField(
            key: SellCartWorkspaceScreen.searchFieldKey,
            controller: searchController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.sellSearchPlaceholder,
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.onSurfaceVariant,
              ),
              suffixIcon: searchQuery.isEmpty
                  ? Icon(
                      Icons.qr_code_scanner_rounded,
                      color: colors.onSurfaceVariant,
                    )
                  : IconButton(
                      onPressed: () {
                        searchController.clear();
                        onQueryChanged('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),

        // Active Category Filter Pills (Real SQLite Categories)
        SizedBox(
          height: 46,
          child: ListView.separated(
            key: SellCartWorkspaceScreen.categoryListKey,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: spacing.md),
            itemCount: categories.length + 1,
            separatorBuilder: (_, __) => SizedBox(width: spacing.sm),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _CategoryFilterPill(
                  chipKey: SellCartWorkspaceScreen.categoryAllChipKey,
                  label: l10n.sellFilterAll,
                  selected: effectiveCategoryId == null,
                  onTap: () => onCategorySelected(null),
                );
              }
              final cat = categories[index - 1];
              return _CategoryFilterPill(
                chipKey: SellCartWorkspaceScreen.categoryChipKey(cat.id),
                label: cat.name,
                selected: effectiveCategoryId == cat.id,
                onTap: () => onCategorySelected(cat.id),
              );
            },
          ),
        ),

        SizedBox(height: spacing.xs),

        // Spacious Lazy Product Grid (2 columns on mobile like mockup, 3–4 on tablet)
        Expanded(
          child: productsAsync.when(
            error: (_, __) => EssyEmptyErrorState(
              icon: Icons.error_outline_rounded,
              title: l10n.statusStartupErrorTitle,
              isError: true,
            ),
            loading: () => EssyEmptyErrorState.loading(
              title: l10n.statusInitializingDb,
            ),
            data: (products) {
              if (products.isEmpty) {
                return EssyEmptyErrorState(
                  icon: Icons.inventory_2_outlined,
                  title: l10n.sellEmptyCatalog,
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final availWidth = constraints.maxWidth;
                  final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                  final int crossAxisCount;
                  if (availWidth >= 760) {
                    crossAxisCount = 4;
                  } else if (availWidth >= 560 && textScale <= 1.15) {
                    crossAxisCount = 3;
                  } else {
                    crossAxisCount = 2;
                  }
                  final double mainAxisExtent = textScale > 1.15 ? 236 : 210;

                  return GridView.builder(
                    key: SellCartWorkspaceScreen.productGridKey,
                    padding: EdgeInsets.fromLTRB(
                      spacing.md,
                      spacing.xs,
                      spacing.md,
                      showMobileHeader ? 92 : spacing.lg,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: spacing.md,
                      mainAxisSpacing: spacing.md,
                      mainAxisExtent: mainAxisExtent,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _SellProductGridCard(
                        product: product,
                        onAdd: () => onAddProduct(product),
                        onDecrease: () => onDecreaseProduct(product),
                      );
                    },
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

class _CleanShopHeader extends StatelessWidget {
  const _CleanShopHeader({
    required this.shopName,
    required this.cashierPrompt,
    required this.cashierInitials,
    required this.offlineLabel,
    required this.showLockButton,
    required this.onLockCounter,
  });

  final String shopName;
  final String cashierPrompt;
  final String cashierInitials;
  final String offlineLabel;
  final bool showLockButton;
  final VoidCallback onLockCounter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;

    return Row(
      key: SellCartWorkspaceScreen.shopBannerKey,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          key: EssyPosAppBar.cashierAvatarKey,
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            cashierInitials,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(width: spacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      shopName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Text(
                cashierPrompt,
                style: theme.textTheme.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        SizedBox(width: spacing.xs),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLockButton)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const EssyBrandMark(
                    onDark: false,
                    showIcon: false,
                    fontSize: 13,
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: OutlinedButton(
                      key: SellCartWorkspaceScreen.lockCounterButtonKey,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(40, 40),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: EssyShapes.borderSmall,
                        ),
                      ),
                      onPressed: onLockCounter,
                      child: const Icon(Icons.lock_outline_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: EssyStatusBadge(
                label: offlineLabel,
                tone: EssyStatusTone.success,
                showDot: true,
                compact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryFilterPill extends StatelessWidget {
  const _CategoryFilterPill({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? colors.primary : colors.surface,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
            ),
          ),
          child: InkWell(
            key: chipKey,
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? colors.onPrimary : colors.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SellProductGridCard extends StatelessWidget {
  const _SellProductGridCard({
    required this.product,
    required this.onAdd,
    required this.onDecrease,
  });

  final ProductModel product;
  final VoidCallback onAdd;
  final VoidCallback onDecrease;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;

    final stockText = product.isOutOfStock
        ? l10n.sellOutOfStock
        : l10n.sellStockLeft(
            LkrMoney.formatQuantity(product.currentStockMilli),
            product.unitType.displayLabel,
          );
    final stockTone = product.isOutOfStock
        ? EssyStatusTone.error
        : product.isLowStock
            ? EssyStatusTone.warning
            : EssyStatusTone.success;

    return Card(
      clipBehavior: Clip.none,
      child: InkWell(
        key: SellCartWorkspaceScreen.productCardKey(product.id),
        borderRadius: EssyShapes.borderLarge,
        onTap: onAdd,
        child: Padding(
          padding: EdgeInsets.all(spacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Large centered product photo
              Expanded(
                child: Center(
                  child: ProductVisualBadge(
                    productName: product.name,
                    categoryName: product.categoryName,
                    unitType: product.unitType,
                    imageUrl: product.imageUrl,
                    size: 86,
                    iconSize: 34,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // Stock badge pill right below image (matching mockup)
              EssyStatusBadge(
                label: stockText,
                tone: stockTone,
                compact: true,
              ),
              const SizedBox(height: 4),
              // Left-aligned product name
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              // Bottom row: Bold LKR price + emerald square `+` (or inline stepper)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LkrMoney.format(product.sellingPriceCents),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _ProductCardCartControl(
                    productId: product.id,
                    onAdd: onAdd,
                    onDecrease: onDecrease,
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

/// Isolated cart-quantity control for a single product card so adding or
/// adjusting one product never rebuilds untouched product cards or the grid.
class _ProductCardCartControl extends ConsumerWidget {
  const _ProductCardCartControl({
    required this.productId,
    required this.onAdd,
    required this.onDecrease,
  });

  final String productId;
  final VoidCallback onAdd;
  final VoidCallback onDecrease;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final quantityInCartMilli = ref.watch(
      activeCartProvider.select((asyncCart) {
        final items = asyncCart.valueOrNull?.items;
        if (items == null) {
          return 0;
        }
        for (final item in items) {
          if (item.productId == productId) {
            return item.quantityMilli;
          }
        }
        return 0;
      }),
    );

    if (quantityInCartMilli > 0) {
      return Container(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: EssyShapes.borderSmall,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              borderRadius: EssyShapes.borderSmall,
              onTap: onDecrease,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.remove_rounded, size: 16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                LkrMoney.formatQuantity(quantityInCartMilli),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            InkWell(
              borderRadius: EssyShapes.borderSmall,
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: EssyShapes.borderSmall,
      ),
      child: const Icon(
        Icons.add_rounded,
        size: 20,
        color: Colors.white,
      ),
    );
  }
}
