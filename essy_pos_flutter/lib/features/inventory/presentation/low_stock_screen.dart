import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Displays active low-stock and out-of-stock products with direct restock action.
class LowStockScreen extends ConsumerStatefulWidget {
  const LowStockScreen({super.key});

  static const Key screenKey = Key('low_stock_screen');

  @override
  ConsumerState<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends ConsumerState<LowStockScreen> {
  bool _outOfStockOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final itemsAsync = _outOfStockOnly
        ? ref.watch(outOfStockProductsProvider)
        : ref.watch(lowStockProductsProvider);

    return Scaffold(
      key: LowStockScreen.screenKey,
      appBar: AppBar(title: Text(l10n.inventoryLowStockTitle)),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.xs,
              children: [
                FilterChip(
                  label: Text(l10n.inventoryLowStockCountLabel),
                  selected: !_outOfStockOnly,
                  onSelected: (_) => setState(() => _outOfStockOnly = false),
                ),
                FilterChip(
                  label: Text(l10n.inventoryOutOfStockCountLabel),
                  selected: _outOfStockOnly,
                  onSelected: (_) => setState(() => _outOfStockOnly = true),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  Center(child: Text(l10n.statusStartupErrorTitle)),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.xl),
                      child: Text(
                        _outOfStockOnly
                            ? l10n.inventoryEmptyOutOfStock
                            : l10n.inventoryEmptyLowStock,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.all(spacing.md),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => SizedBox(height: spacing.sm),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      child: Padding(
                        padding: EdgeInsets.all(spacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: theme.textTheme.titleMedium,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    l10n.stockRemainingLabel(
                                      LkrMoney.formatQuantity(
                                        item.currentStockMilli,
                                      ),
                                      item.unitType.displayLabel,
                                    ),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: item.isOutOfStock
                                          ? theme.colorScheme.error
                                          : ext.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: spacing.sm),
                            FilledButton.tonal(
                              onPressed: () => context.go(
                                '${AppRoutes.stockReceive}?productId=${item.productId}',
                              ),
                              child: Text(l10n.stockPurchaseCta),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
