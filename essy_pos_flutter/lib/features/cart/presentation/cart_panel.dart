import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_error_messages.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/cash_checkout_dialog.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_empty_error_state.dart';
import 'package:essy_pos_flutter/shared/widgets/product_visual_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Persistent offline shopping cart panel matching the clean Essy POS mobile
/// checkout design (white header, cashier pill, real product photo item cards,
/// compact steppers, and elevated Grand Total + emerald Proceed to Payment CTA).
class CartPanel extends ConsumerWidget {
  const CartPanel({
    super.key,
    this.onBackToCatalog,
  });

  /// When rendered as a full-screen mobile view inside [SellCartWorkspaceScreen],
  /// tapping the back button returns to the product catalog.
  final VoidCallback? onBackToCatalog;

  static const Key panelKey = Key('cart_panel');
  static const Key clearCartButtonKey = Key('cart_clear_button');
  static const Key subtotalTextKey = Key('cart_subtotal_text');
  static const Key checkoutButtonKey = Key('cart_checkout_button');

  Future<void> _openCashCheckout(
    BuildContext context,
    WidgetRef ref,
    CartSummary cart,
  ) async {
    if (!cart.isReadyForCheckout) {
      return;
    }
    final receipt = await showDialog<SaleReceipt>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CashCheckoutDialog(
        totalDueCents: cart.subtotalCents,
        itemCount: cart.itemCount,
      ),
    );
    if (receipt != null && context.mounted) {
      // DEF-PILOT-01: Close the mobile cart overlay on checkout completion so
      // returning to /sell via "+ Next Customer" lands directly on the catalog.
      ref.read(mobileCartOverlayVisibleProvider.notifier).state = false;
      context.go(AppRoutes.saleReceipt(receipt.saleId));
    }
  }

  Future<void> _handleResult(
    BuildContext context,
    PosResult<CartSummary> result,
  ) async {
    if (result
        case PosError<CartSummary>(message: final msg, code: final code)) {
      if (!context.mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeCartError(l10n, code, msg))),
      );
    }
  }

  Future<void> _confirmClearCart(
    BuildContext context,
    WidgetRef ref,
    int itemCount,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cartClearConfirmTitle),
        content: Text(l10n.cartClearConfirmMessage(itemCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('cart_clear_confirm_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.cartClearConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final res = await ref.read(cartControllerProvider).clearCart();
      if (context.mounted) {
        await _handleResult(context, res);
      }
    }
  }

  Future<void> _openExactQuantityDialog(
    BuildContext context,
    WidgetRef ref,
    CartItemModel item,
  ) async {
    final enteredMilli = await showDialog<int>(
      context: context,
      builder: (_) => _ExactQuantityDialog(item: item),
    );
    if (enteredMilli == null || !context.mounted) {
      return;
    }
    final res = await ref.read(cartControllerProvider).setExactQuantity(
          item.productId,
          quantityMilli: enteredMilli,
        );
    if (context.mounted) {
      await _handleResult(context, res);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final isDark = theme.brightness == Brightness.dark;
    final cartAsync = ref.watch(activeCartProvider);
    final session = ref.watch(authenticatedSessionContextProvider);

    return Container(
      key: CartPanel.panelKey,
      color: theme.scaffoldBackgroundColor,
      child: cartAsync.when(
        loading: () => EssyEmptyErrorState.loading(
          title: l10n.statusInitializingDb,
        ),
        error: (_, __) => EssyEmptyErrorState(
          icon: Icons.error_outline_rounded,
          title: l10n.statusStartupErrorTitle,
          isError: true,
        ),
        data: (cart) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Clean White Shopping Cart Header
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    bottom: BorderSide(color: colors.outlineVariant),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  onBackToCatalog != null ? spacing.xs : spacing.md,
                  spacing.sm,
                  spacing.md,
                  spacing.sm,
                ),
                child: Row(
                  children: [
                    if (onBackToCatalog != null)
                      IconButton(
                        key: SellCartWorkspaceScreen.mobileCatalogTabKey,
                        tooltip: l10n.navSell,
                        onPressed: onBackToCatalog,
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.onSurface,
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: onBackToCatalog != null
                            ? CrossAxisAlignment.center
                            : CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.sellCartTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '(${l10n.cartItemCountLabel(cart.itemCount)})',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (cart.isNotEmpty)
                      OutlinedButton.icon(
                        key: CartPanel.clearCartButtonKey,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          side: BorderSide(color: colors.outlineVariant),
                          foregroundColor: colors.onSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () =>
                            _confirmClearCart(context, ref, cart.itemCount),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                        ),
                        label: Text(
                          l10n.sellClearCart,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else if (onBackToCatalog != null)
                      const SizedBox(width: 48),
                  ],
                ),
              ),

              // Centered Cashier Pill
              if (session != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.md,
                    spacing.sm,
                    spacing.md,
                    spacing.xs,
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? EssyColors.darkGreen.withOpacity(0.5)
                            : const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${l10n.receiptCashierLabel}: ${session.userFullName}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isDark
                              ? const Color(0xFF86EFAC)
                              : EssyColors.darkGreen,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),

              // Cart items or empty state
              Expanded(
                child: cart.isEmpty
                    ? EssyEmptyErrorState(
                        icon: Icons.shopping_cart_outlined,
                        title: l10n.sellCartEmpty,
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          spacing.md,
                          spacing.sm,
                          spacing.md,
                          spacing.md,
                        ),
                        itemCount: cart.items.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(height: spacing.sm),
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          return _CartItemCard(
                            item: item,
                            onDecrease: () async {
                              final res = await ref
                                  .read(cartControllerProvider)
                                  .decreaseQuantity(item.productId);
                              if (context.mounted) {
                                await _handleResult(context, res);
                              }
                            },
                            onIncrease: () async {
                              final res = await ref
                                  .read(cartControllerProvider)
                                  .increaseQuantity(item.productId);
                              if (context.mounted) {
                                await _handleResult(context, res);
                              }
                            },
                            onSetExactQty: () =>
                                _openExactQuantityDialog(context, ref, item),
                            onRemove: () async {
                              final res = await ref
                                  .read(cartControllerProvider)
                                  .removeItem(item.productId);
                              if (context.mounted) {
                                await _handleResult(context, res);
                              }
                            },
                            onConfirmNewPrice: () async {
                              final res = await ref
                                  .read(cartControllerProvider)
                                  .confirmPriceChange(item.productId);
                              if (context.mounted) {
                                await _handleResult(context, res);
                              }
                            },
                            onUseAvailableStock: () async {
                              final res = await ref
                                  .read(cartControllerProvider)
                                  .setExactQuantity(
                                    item.productId,
                                    quantityMilli: item.availableStockMilli,
                                  );
                              if (context.mounted) {
                                await _handleResult(context, res);
                              }
                            },
                          );
                        },
                      ),
              ),

              // Clean White Summary Sheet & Emerald Proceed to Payment CTA
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: colors.outlineVariant,
                      width: 1.25,
                    ),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  spacing.md,
                  spacing.sm,
                  spacing.md,
                  spacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Subtle handle bar
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: colors.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l10n.sellSubtotal} (${cart.itemCount})',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          LkrMoney.format(cart.subtotalCents),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.sellDiscount,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          LkrMoney.format(0),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: spacing.sm),
                      child: Divider(height: 1, color: colors.outlineVariant),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.sellTotal,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Text(
                          LkrMoney.format(cart.subtotalCents),
                          key: CartPanel.subtotalTextKey,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    if (cart.isNotEmpty) ...[
                      SizedBox(height: spacing.md),
                      if (cart.isReadyForCheckout)
                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            key: CartPanel.checkoutButtonKey,
                            style: FilledButton.styleFrom(
                              backgroundColor: EssyColors.kadeEmeraldLight,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () =>
                                _openCashCheckout(context, ref, cart),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    l10n.sellCheckoutCta(
                                      LkrMoney.format(cart.subtotalCents),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        _CartReadinessBanner(
                          cart: cart,
                          ext: ext,
                        ),
                    ],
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

class _CartReadinessBanner extends StatelessWidget {
  const _CartReadinessBanner({
    required this.cart,
    required this.ext,
  });

  final CartSummary cart;
  final EssyExtendedColors ext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final Color bg;
    final Color fg;
    final String message;

    if (cart.hasUnavailableItems) {
      bg = theme.colorScheme.errorContainer;
      fg = theme.colorScheme.onErrorContainer;
      message = l10n.cartCheckoutBlockedUnavailable;
    } else if (cart.hasInsufficientStockItems) {
      bg = theme.colorScheme.errorContainer;
      fg = theme.colorScheme.onErrorContainer;
      message = l10n.cartCheckoutBlockedInsufficientStock;
    } else if (cart.hasPendingPriceChanges) {
      bg = ext.warningContainer;
      fg = ext.onWarningContainer;
      message = l10n.cartCheckoutBlockedPriceChange;
    } else {
      bg = ext.successContainer;
      fg = ext.onSuccessContainer;
      message = l10n.cartReadyForNextPhase;
    }

    return Container(
      key: const Key('cart_readiness_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: EssyShapes.borderMedium,
      ),
      child: Text(
        message,
        style: theme.textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.onDecrease,
    required this.onIncrease,
    required this.onSetExactQty,
    required this.onRemove,
    required this.onConfirmNewPrice,
    required this.onUseAvailableStock,
  });

  final CartItemModel item;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onSetExactQty;
  final VoidCallback onRemove;
  final VoidCallback onConfirmNewPrice;
  final VoidCallback onUseAvailableStock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final ext = context.essyColors;

    final qtyLabel = LkrMoney.formatQuantity(item.quantityMilli);
    final stockLabel = LkrMoney.formatQuantity(item.availableStockMilli);
    final canApplyAvailableStock = item.availableStockMilli > 0 &&
        (item.unitType.allowsDecimal ||
            item.availableStockMilli % LkrMoney.milliUnitsPerWhole == 0);

    return Container(
      key: Key('cart_item_${item.productId}'),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (item.isUnavailable || item.hasInsufficientStock)
              ? colors.error.withOpacity(0.55)
              : colors.outlineVariant,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Real Product Photo (54x54)
              ProductVisualBadge(
                productName: item.productName,
                unitType: item.unitType,
                imageUrl: item.imageUrl,
                size: 54,
                iconSize: 24,
              ),
              const SizedBox(width: 12),

              // Product Name, Unit Price + In Stock, and Bold Line Total
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${LkrMoney.format(item.snapshotUnitPriceCents)} / '
                      '${item.unitType.displayLabel} • '
                      'Stock: $stockLabel',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      LkrMoney.format(item.lineTotalCents),
                      key: Key('cart_line_total_${item.productId}'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: item.isUnavailable
                            ? colors.error
                            : colors.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Compact Stepper + Delete Icon on Right
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StepperSquareButton(
                        buttonKey: Key('cart_dec_${item.productId}'),
                        icon: Icons.remove_rounded,
                        onPressed: item.isUnavailable ? null : onDecrease,
                      ),
                      InkWell(
                        key: Key('cart_qty_${item.productId}'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: item.isUnavailable ? null : onSetExactQty,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 48,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            qtyLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ),
                      ),
                      _StepperSquareButton(
                        buttonKey: Key('cart_inc_${item.productId}'),
                        icon: Icons.add_rounded,
                        isPrimary: true,
                        onPressed: item.isUnavailable ? null : onIncrease,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    key: Key('cart_remove_${item.productId}'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: onRemove,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: colors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Unavailable / Insufficient-stock / Price-change integrity banners
          if (item.isUnavailable) ...[
            SizedBox(height: spacing.sm),
            Container(
              key: Key('cart_unavailable_banner_${item.productId}'),
              padding: EdgeInsets.all(spacing.sm),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: EssyShapes.borderSmall,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cartUnavailableBadge,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    l10n.cartUnavailableExplanation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            if (item.hasInsufficientStock) ...[
              SizedBox(height: spacing.sm),
              Container(
                key: Key('cart_insufficient_stock_banner_${item.productId}'),
                padding: EdgeInsets.all(spacing.sm),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: colors.onErrorContainer,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n.cartInsufficientStockBadge,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onErrorContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      l10n.cartInsufficientStockExplanation(
                        item.productName,
                        stockLabel,
                        qtyLabel,
                        item.unitType.displayLabel,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onErrorContainer,
                      ),
                    ),
                    if (canApplyAvailableStock) ...[
                      SizedBox(height: spacing.xs),
                      FilledButton.tonal(
                        key: Key(
                          'cart_use_available_stock_${item.productId}',
                        ),
                        onPressed: onUseAvailableStock,
                        child: Text(
                          l10n.cartInsufficientStockUseAvailableCta(
                            stockLabel,
                            item.unitType.displayLabel,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (item.hasPriceChanged) ...[
              SizedBox(height: spacing.sm),
              Container(
                key: Key('cart_price_change_banner_${item.productId}'),
                padding: EdgeInsets.all(spacing.sm),
                decoration: BoxDecoration(
                  color: ext.warningContainer,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cartPriceChangedBanner(
                        LkrMoney.format(item.snapshotUnitPriceCents),
                        LkrMoney.format(item.currentUnitPriceCents),
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: ext.onWarningContainer,
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    FilledButton(
                      key: Key('cart_confirm_price_${item.productId}'),
                      onPressed: onConfirmNewPrice,
                      child: Text(l10n.cartConfirmNewPriceCta),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _StepperSquareButton extends StatelessWidget {
  const _StepperSquareButton({
    required this.buttonKey,
    required this.icon,
    required this.onPressed,
    this.isPrimary = false,
  });

  final Key buttonKey;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          key: buttonKey,
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: isPrimary
                      ? EssyColors.kadeEmeraldLight.withOpacity(0.5)
                      : colors.outlineVariant,
                ),
              ),
              child: Icon(
                icon,
                size: 18,
                color: onPressed == null
                    ? colors.onSurfaceVariant.withOpacity(0.4)
                    : isPrimary
                        ? EssyColors.kadeEmeraldLight
                        : colors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExactQuantityDialog extends StatefulWidget {
  const _ExactQuantityDialog({required this.item});

  final CartItemModel item;

  @override
  State<_ExactQuantityDialog> createState() => _ExactQuantityDialogState();
}

class _ExactQuantityDialogState extends State<_ExactQuantityDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: LkrMoney.formatQuantity(widget.item.quantityMilli),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final l10n = AppLocalizations.of(context);
    final parsed = LkrMoney.parseQuantityToMilliOrNull(_controller.text);
    if (parsed == null) {
      setState(() => _error = l10n.cartErrorQuantityPositive);
      return;
    }
    final validationError = CartValidator.validateQuantity(
      quantityMilli: parsed,
      unitType: widget.item.unitType,
      unitPriceCents: widget.item.snapshotUnitPriceCents,
    );
    if (validationError != null) {
      setState(
        () => _error = localizeCartError(l10n, validationError.name, ''),
      );
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hint = widget.item.unitType.allowsDecimal
        ? l10n.cartQuantityHintDecimal(widget.item.unitType.displayLabel)
        : l10n.cartQuantityHintWhole(widget.item.unitType.displayLabel);

    return AlertDialog(
      title: Text(l10n.cartSetQuantityTitle(widget.item.productName)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
          TextField(
            key: const Key('cart_exact_qty_field'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(
              decimal: widget.item.unitType.allowsDecimal,
            ),
            onSubmitted: (_) => _apply(),
            decoration: InputDecoration(
              hintText: hint,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('cart_exact_qty_apply'),
          onPressed: _apply,
          child: Text(l10n.actionApply),
        ),
      ],
    );
  }
}
