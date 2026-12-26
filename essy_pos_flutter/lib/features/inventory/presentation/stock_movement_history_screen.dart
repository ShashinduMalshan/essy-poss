import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_labels.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _HistoryDateRange { all, today, last7Days }

/// Bounded, indexed stock movement ledger history screen with Asia/Colombo date
/// and movement-type filters.
class StockMovementHistoryScreen extends ConsumerStatefulWidget {
  const StockMovementHistoryScreen({super.key, this.productId});

  final String? productId;

  static const Key screenKey = Key('stock_movement_history_screen');

  @override
  ConsumerState<StockMovementHistoryScreen> createState() =>
      _StockMovementHistoryScreenState();
}

class _StockMovementHistoryScreenState
    extends ConsumerState<StockMovementHistoryScreen> {
  _HistoryDateRange _dateRange = _HistoryDateRange.all;
  StockMovementType? _typeFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final clock = ref.watch(timeProvider);

    final int? fromEpochMs = switch (_dateRange) {
      _HistoryDateRange.all => null,
      _HistoryDateRange.today => clock.startOfTodayEpochMs(),
      _HistoryDateRange.last7Days =>
        clock.startOfTodayEpochMs() - const Duration(days: 6).inMilliseconds,
    };

    final filter = StockMovementFilter(
      productId: widget.productId,
      movementType: _typeFilter,
      fromEpochMs: fromEpochMs,
      limit: 100,
    );
    final historyAsync = ref.watch(stockMovementHistoryProvider(filter));

    return Scaffold(
      key: StockMovementHistoryScreen.screenKey,
      appBar: AppBar(title: Text(l10n.inventoryMovementHistoryTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: [
                FilterChip(
                  label: Text(l10n.inventoryFilterAll),
                  selected: _dateRange == _HistoryDateRange.all,
                  onSelected: (_) =>
                      setState(() => _dateRange = _HistoryDateRange.all),
                ),
                FilterChip(
                  label: Text(l10n.inventoryFilterToday),
                  selected: _dateRange == _HistoryDateRange.today,
                  onSelected: (_) =>
                      setState(() => _dateRange = _HistoryDateRange.today),
                ),
                FilterChip(
                  label: Text(l10n.inventoryFilterLast7Days),
                  selected: _dateRange == _HistoryDateRange.last7Days,
                  onSelected: (_) =>
                      setState(() => _dateRange = _HistoryDateRange.last7Days),
                ),
                for (final type in const [
                  StockMovementType.PURCHASE_RECEIVED,
                  StockMovementType.SALE,
                  StockMovementType.DAMAGED,
                  StockMovementType.EXPIRED,
                ])
                  FilterChip(
                    label: Text(localizedMovementTypeLabel(l10n, type)),
                    selected: _typeFilter == type,
                    onSelected: (selected) => setState(
                      () => _typeFilter = selected ? type : null,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  Center(child: Text(l10n.statusStartupErrorTitle)),
              data: (movements) {
                if (movements.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.xl),
                      child: Text(l10n.inventoryEmptyMovements),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.all(spacing.md),
                  itemCount: movements.length,
                  separatorBuilder: (_, __) => SizedBox(height: spacing.sm),
                  itemBuilder: (context, index) {
                    final mv = movements[index];
                    final sign = mv.quantityDeltaMilli >= 0 ? '+' : '';
                    final deltaText =
                        '$sign${LkrMoney.formatQuantity(mv.quantityDeltaMilli)} ${mv.unitType.displayLabel}';
                    final balText = l10n.stockBalanceShort(
                      '${LkrMoney.formatQuantity(mv.balanceAfterMilli)} ${mv.unitType.displayLabel}',
                    );
                    return Card(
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
                                    mv.productName,
                                    style: theme.textTheme.titleSmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    '${localizedMovementTypeLabel(l10n, mv.movementType)} • '
                                    '${clock.formatDateTime(mv.businessTimestampEpochMs)} • '
                                    '${mv.userName}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (mv.note != null &&
                                      mv.note!.isNotEmpty) ...[
                                    SizedBox(height: spacing.xs),
                                    Text(
                                      mv.note!,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(width: spacing.sm),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  deltaText,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: mv.isIncrease
                                        ? ext.success
                                        : theme.colorScheme.error,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  balText,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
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
