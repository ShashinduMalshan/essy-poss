import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_validation_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  bool _isUpdatingStatus = false;

  Future<void> _toggleActiveStatus(ProductModel product) async {
    final l10n = AppLocalizations.of(context);
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return;
    }

    if (product.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.productsDeactivateConfirmTitle),
          content: Text(l10n.productsDeactivateConfirmMessage(product.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.productsDeactivate),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }

    setState(() => _isUpdatingStatus = true);
    try {
      final result =
          await ref.read(productRepositoryProvider).setProductActiveStatus(
                shopId: session.shopId,
                deviceId: session.deviceId,
                userId: session.userId,
                productId: product.id,
                isActive: !product.isActive,
              );
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      switch (result) {
        case PosSuccess<ProductModel>(data: final updated):
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                updated.isActive
                    ? l10n.productsActivateSuccess
                    : l10n.productsDeactivateSuccess,
              ),
            ),
          );
        case PosError<ProductModel>(message: final msg, code: final code):
          messenger.showSnackBar(
            SnackBar(content: Text(localizeCatalogError(l10n, code, msg))),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final clock = ref.watch(timeProvider);
    final productAsync = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productsDetailTitle),
      ),
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
        data: (product) {
          if (product == null) {
            return Center(child: Text(l10n.productsNotFoundMessage));
          }
          final profitCents = product.unitProfitCents;
          return SingleChildScrollView(
            padding: EdgeInsets.all(spacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(spacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: spacing.sm,
                              runSpacing: spacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  product.name,
                                  style: theme.textTheme.headlineSmall,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: product.isActive
                                        ? ext.successContainer
                                        : theme.colorScheme.errorContainer,
                                    borderRadius: EssyShapes.borderExtraSmall,
                                  ),
                                  child: Text(
                                    product.isActive
                                        ? l10n.productsFilterActive
                                        : l10n.productsStatusInactive,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: product.isActive
                                          ? ext.onSuccessContainer
                                          : theme.colorScheme.onErrorContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.md),
                            Text(
                              LkrMoney.format(product.sellingPriceCents),
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            SizedBox(height: spacing.md),
                            const Divider(),
                            SizedBox(height: spacing.md),
                            _DetailRow(
                              label: l10n.productsFieldCategory,
                              value: product.categoryName == null
                                  ? l10n.labelNone
                                  : product.hasInactiveCategory
                                      ? '${product.categoryName} (${l10n.productsInactiveCategoryBadge})'
                                      : product.categoryName!,
                            ),
                            _DetailRow(
                              label: l10n.productsFieldSku,
                              value: product.sku ?? l10n.labelNone,
                            ),
                            _DetailRow(
                              label: l10n.productsFieldBarcode,
                              value: product.barcode ?? l10n.labelNone,
                            ),
                            _DetailRow(
                              label: l10n.productsCostPriceLabel,
                              value: product.costPriceCents == null
                                  ? l10n.labelNone
                                  : LkrMoney.format(product.costPriceCents!),
                            ),
                            if (profitCents != null)
                              _DetailRow(
                                label: l10n.productsUnitProfitLabel,
                                value: LkrMoney.format(profitCents),
                              ),
                            _DetailRow(
                              label: l10n.productsCurrentStockLabel,
                              value:
                                  '${LkrMoney.formatQuantity(product.currentStockMilli)} ${product.unitType.displayLabel}',
                            ),
                            _DetailRow(
                              label: l10n.productsMinStockLabel,
                              value:
                                  '${LkrMoney.formatQuantity(product.minStockMilli)} ${product.unitType.displayLabel}',
                            ),
                            _DetailRow(
                              label: l10n.productsCreatedLabel,
                              value: clock
                                  .formatDateTime(product.createdAtEpochMs),
                            ),
                            _DetailRow(
                              label: l10n.productsUpdatedLabel,
                              value: clock
                                  .formatDateTime(product.updatedAtEpochMs),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: spacing.lg),
                    Wrap(
                      spacing: spacing.md,
                      runSpacing: spacing.sm,
                      children: [
                        FilledButton.icon(
                          key: const Key('product_detail_edit_button'),
                          onPressed: () =>
                              context.go(AppRoutes.productEdit(product.id)),
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(l10n.actionEdit),
                        ),
                        OutlinedButton.icon(
                          key: const Key('product_detail_toggle_active_button'),
                          onPressed: _isUpdatingStatus
                              ? null
                              : () => _toggleActiveStatus(product),
                          icon: Icon(
                            product.isActive
                                ? Icons.visibility_off_outlined
                                : Icons.check_circle_outline,
                          ),
                          label: Text(
                            product.isActive
                                ? l10n.productsDeactivate
                                : l10n.productsActivate,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.titleSmall,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
