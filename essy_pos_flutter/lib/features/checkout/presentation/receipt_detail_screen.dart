import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Displays an immutable completed sale receipt rendered strictly from persisted
/// `sales` and `sale_items` snapshots (never from live mutable product prices).
class ReceiptDetailScreen extends ConsumerWidget {
  const ReceiptDetailScreen({
    super.key,
    required this.saleId,
  });

  final String saleId;

  static const Key screenKey = Key('receipt_detail_screen');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final clock = ref.watch(timeProvider);
    final receiptAsync = ref.watch(saleReceiptDetailProvider(saleId));

    return Scaffold(
      key: ReceiptDetailScreen.screenKey,
      appBar: AppBar(
        title: Text(l10n.receiptDetailTitle),
      ),
      body: receiptAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
        data: (receipt) {
          if (receipt == null) {
            return Center(child: Text(l10n.receiptNotFoundMessage));
          }
          return SingleChildScrollView(
            padding: EdgeInsets.all(spacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: EdgeInsets.all(spacing.md),
                          decoration: BoxDecoration(
                            color: ext.successContainer,
                            borderRadius: EssyShapes.borderMedium,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 36,
                                color: ext.success,
                              ),
                              SizedBox(height: spacing.xs),
                              Text(
                                l10n.checkoutSuccessTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: ext.onSuccessContainer,
                                ),
                              ),
                              SizedBox(height: spacing.xs),
                              Text(
                                l10n.checkoutReceiptNumber(receipt.saleNumber),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: ext.onSuccessContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: spacing.md),
                        Text(
                          receipt.shopName,
                          style: theme.textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing.sm),
                        _ReceiptMetaRow(
                          label: l10n.receiptDateLabel,
                          value: clock.formatDateTime(receipt.createdAtEpochMs),
                        ),
                        _ReceiptMetaRow(
                          label: l10n.receiptCashierLabel,
                          value: receipt.cashierName,
                        ),
                        _ReceiptMetaRow(
                          label: l10n.checkoutSyncOutboxLabel,
                          value: receipt.syncStatus.name,
                        ),
                        SizedBox(height: spacing.md),
                        const Divider(),
                        SizedBox(height: spacing.sm),
                        Text(
                          l10n.receiptItemsHeading,
                          style: theme.textTheme.titleSmall,
                        ),
                        SizedBox(height: spacing.sm),
                        for (final item in receipt.items)
                          _ReceiptLineWidget(item: item),
                        SizedBox(height: spacing.sm),
                        const Divider(),
                        SizedBox(height: spacing.sm),
                        _ReceiptMetaRow(
                          label: l10n.sellSubtotal,
                          value: LkrMoney.format(receipt.subtotalCents),
                        ),
                        if (receipt.discountCents > 0)
                          _ReceiptMetaRow(
                            label: l10n.sellDiscount,
                            value: '-${LkrMoney.format(receipt.discountCents)}',
                          ),
                        _ReceiptMetaRow(
                          label: l10n.sellTotal,
                          value: LkrMoney.format(receipt.totalCents),
                          emphasized: true,
                        ),
                        _ReceiptMetaRow(
                          label: l10n.checkoutCashReceived,
                          value: LkrMoney.format(receipt.cashReceivedCents),
                        ),
                        _ReceiptMetaRow(
                          label: l10n.checkoutChangeToReturn,
                          value: LkrMoney.format(receipt.changeGivenCents),
                          emphasized: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReceiptLineWidget extends StatelessWidget {
  const _ReceiptLineWidget({required this.item});

  final ReceiptLineItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qty =
        '${LkrMoney.formatQuantity(item.quantityMilli)} ${item.unitTypeSnapshot.displayLabel}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productNameSnapshot,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  '$qty × ${LkrMoney.format(item.unitPriceCentsSnapshot)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            LkrMoney.format(item.lineTotalCents),
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _ReceiptMetaRow extends StatelessWidget {
  const _ReceiptMetaRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasized
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: emphasized
                ? theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
