import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_error_messages.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/cash_checkout_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Persistent offline shopping cart panel optimized for low-end Android phones
/// and desktop counters (`>= 48dp` controls, zero wasteful animations).
class CartPanel extends ConsumerWidget {
  const CartPanel({super.key});

  static const Key panelKey = Key('cart_panel');
  static const Key clearCartButtonKey = Key('cart_clear_button');
  static const Key subtotalTextKey = Key('cart_subtotal_text');
  static const Key checkoutButtonKey = Key('cart_checkout_button');

  Future<void> _openCashCheckout(
    BuildContext context,
    CartSummary cart,
  ) async {
    final receipt = await showDialog<SaleReceipt>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CashCheckoutDialog(
        totalDueCents: cart.subtotalCents,
        itemCount: cart.itemCount,
      ),
    );
    if (receipt != null && context.mounted) {
      context.go(AppRoutes.saleReceipt(receipt.saleId));
    }
  }

  Future<void> _handleResult(
    BuildContext context,
    PosResult<CartSummary> result,
  ) async {
    if (result case PosError<CartSummary>(message: final msg, code: final code)) {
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
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final cartAsync = ref.watch(activeCartProvider);

    return Container(
      key: CartPanel.panelKey,
      color: theme.colorScheme.surface,
      child: cartAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Padding(
            padding: EdgeInsets.all(spacing.lg),
            child: Text(l10n.statusStartupErrorTitle),
          ),
        ),
        data: (cart) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cart header
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.md,
                  spacing.sm,
                  spacing.md,
                  spacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.sellCartTitle,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            '${l10n.cartItemCountLabel(cart.itemCount)} • '
                            '${l10n.cartTotalQuantityLabel(LkrMoney.formatQuantity(cart.totalQuantityMilli))}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    if (cart.isNotEmpty)
                      OutlinedButton.icon(
                        key: CartPanel.clearCartButtonKey,
                        onPressed: () =>
                            _confirmClearCart(context, ref, cart.itemCount),
                        icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                        label: Text(l10n.sellClearCart),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Cart items or empty state
              Expanded(
                child: cart.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(spacing.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 48,
                                color: theme.colorScheme.outline,
                              ),
                              SizedBox(height: spacing.md),
                              Text(
                                l10n.sellCartEmpty,
                                style: theme.textTheme.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.all(spacing.md),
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
                          );
                        },
                      ),
              ),
              // Sticky subtotal & readiness footer
              const Divider(height: 1),
              Padding(
                padding: EdgeInsets.all(spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.sellSubtotal,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Text(
                          LkrMoney.format(cart.subtotalCents),
                          key: CartPanel.subtotalTextKey,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    if (cart.isNotEmpty) ...[
                      SizedBox(height: spacing.sm),
                      if (cart.isReadyForCheckout)
                        SizedBox(
                          height: spacing.primaryButtonHeight,
                          child: FilledButton(
                            key: CartPanel.checkoutButtonKey,
                            onPressed: () => _openCashCheckout(context, cart),
                            child: Text(
                              l10n.sellCheckoutCta(
                                LkrMoney.format(cart.subtotalCents),
                              ),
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
        borderRadius: EssyShapes.borderSmall,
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
  });

  final CartItemModel item;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onSetExactQty;
  final VoidCallback onRemove;
  final VoidCallback onConfirmNewPrice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final ext = context.essyColors;

    final qtyLabel =
        '${LkrMoney.formatQuantity(item.quantityMilli)} ${item.unitType.displayLabel}';

    return Card(
      key: Key('cart_item_${item.productId}'),
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: spacing.xs),
                      Text(
                        '${LkrMoney.format(item.snapshotUnitPriceCents)} '
                        '${l10n.sellPricePerUnit(item.unitType.displayLabel)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: spacing.sm),
                Text(
                  LkrMoney.format(item.lineTotalCents),
                  key: Key('cart_line_total_${item.productId}'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: item.isUnavailable
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            if (item.isUnavailable) ...[
              SizedBox(height: spacing.sm),
              Container(
                key: Key('cart_unavailable_banner_${item.productId}'),
                padding: EdgeInsets.all(spacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cartUnavailableBadge,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      l10n.cartUnavailableExplanation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (item.hasPriceChanged) ...[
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
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(
                  key: Key('cart_dec_${item.productId}'),
                  onPressed: item.isUnavailable ? null : onDecrease,
                  child: const Icon(Icons.remove, size: 20),
                ),
                OutlinedButton(
                  key: Key('cart_qty_${item.productId}'),
                  onPressed: item.isUnavailable ? null : onSetExactQty,
                  child: Text(qtyLabel),
                ),
                OutlinedButton(
                  key: Key('cart_inc_${item.productId}'),
                  onPressed: item.isUnavailable ? null : onIncrease,
                  child: const Icon(Icons.add, size: 20),
                ),
                TextButton.icon(
                  key: Key('cart_remove_${item.productId}'),
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.cartRemoveItemCta),
                ),
              ],
            ),
          ],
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
