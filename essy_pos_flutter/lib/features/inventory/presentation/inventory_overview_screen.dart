import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Primary offline inventory overview screen (`/stock`).
class InventoryOverviewScreen extends ConsumerWidget {
  const InventoryOverviewScreen({super.key});

  static const Key screenKey = Key('inventory_overview_screen');
  static const Key receiveStockActionKey = Key('inventory_action_receive');
  static const Key adjustStockActionKey = Key('inventory_action_adjust');
  static const Key lowStockActionKey = Key('inventory_action_low_stock');
  static const Key historyActionKey = Key('inventory_action_history');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final overviewAsync = ref.watch(inventoryOverviewProvider);
    final categoriesAsync = ref.watch(categoryStockTotalsProvider);

    return Scaffold(
      key: screenKey,
      appBar: AppBar(
        title: Text(
          l10n.inventoryOverviewTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: overviewAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
        data: (overview) {
          return ListView(
            padding: EdgeInsets.all(spacing.md),
            children: [
              // Summary metrics grid (responsive Wrap avoids overflow at 1.3x scale)
              Wrap(
                spacing: spacing.sm,
                runSpacing: spacing.sm,
                children: [
                  _MetricCard(
                    label: l10n.inventoryActiveSkusLabel,
                    value: '${overview.activeProductCount}',
                    accentColor: theme.colorScheme.primary,
                  ),
                  _MetricCard(
                    label: l10n.inventoryLowStockCountLabel,
                    value: '${overview.lowStockCount}',
                    accentColor: ext.warning,
                  ),
                  _MetricCard(
                    label: l10n.inventoryOutOfStockCountLabel,
                    value: '${overview.outOfStockCount}',
                    accentColor: theme.colorScheme.error,
                  ),
                  _MetricCard(
                    label: l10n.inventoryTotalValueLabel,
                    value: LkrMoney.format(overview.totalRetailValueCents),
                    accentColor: theme.colorScheme.secondary,
                  ),
                ],
              ),
              SizedBox(height: spacing.md),
              // Primary inventory actions (>= 48dp touch targets)
              Wrap(
                spacing: spacing.sm,
                runSpacing: spacing.sm,
                children: [
                  FilledButton.icon(
                    key: receiveStockActionKey,
                    onPressed: () => context.go(AppRoutes.stockReceive),
                    icon: const Icon(Icons.add_box_outlined),
                    label: Text(l10n.inventoryReceiveStockTitle),
                  ),
                  FilledButton.tonalIcon(
                    key: adjustStockActionKey,
                    onPressed: () => context.go(AppRoutes.stockAdjust),
                    icon: const Icon(Icons.tune),
                    label: Text(l10n.inventoryAdjustStockTitle),
                  ),
                  OutlinedButton.icon(
                    key: lowStockActionKey,
                    onPressed: () => context.go(AppRoutes.stockLowStock),
                    icon: const Icon(Icons.warning_amber_outlined),
                    label: Text(
                      '${l10n.inventoryLowStockTitle} (${overview.lowStockCount})',
                    ),
                  ),
                  OutlinedButton.icon(
                    key: historyActionKey,
                    onPressed: () => context.go(AppRoutes.stockHistory),
                    icon: const Icon(Icons.history),
                    label: Text(l10n.inventoryMovementHistoryTitle),
                  ),
                ],
              ),
              SizedBox(height: spacing.lg),
              Text(
                l10n.inventoryCategoryTotalsTitle,
                style: theme.textTheme.titleMedium,
              ),
              SizedBox(height: spacing.sm),
              categoriesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => Text(l10n.statusStartupErrorTitle),
                data: (totals) {
                  if (totals.isEmpty) {
                    return Text(l10n.inventoryEmptyLowStock);
                  }
                  return Column(
                    children: [
                      for (final cat in totals)
                        Padding(
                          padding: EdgeInsets.only(bottom: spacing.sm),
                          child: Card(
                            child: Padding(
                              padding: EdgeInsets.all(spacing.md),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cat.categoryName,
                                          style: theme.textTheme.titleMedium,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: spacing.xs),
                                        Text(
                                          '${cat.activeProductCount} • '
                                          '${l10n.inventoryLowStockCountLabel}: ${cat.lowStockCount}',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: spacing.sm),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        LkrMoney.format(cat.retailValueCents),
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        LkrMoney.formatQuantity(
                                          cat.totalStockMilli,
                                        ),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150, maxWidth: 260),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
