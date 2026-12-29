import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_empty_error_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Displays an immutable completed sale receipt rendered strictly from persisted
/// `sales` and `sale_items` snapshots (never from live mutable product prices),
/// matching the Essy POS Sale Complete paper-receipt design.
class ReceiptDetailScreen extends ConsumerWidget {
  const ReceiptDetailScreen({
    super.key,
    required this.saleId,
  });

  final String saleId;

  static const Key screenKey = Key('receipt_detail_screen');
  static const Key newSaleButtonKey = Key('receipt_new_sale_button');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final isDark = theme.brightness == Brightness.dark;
    final clock = ref.watch(timeProvider);
    final receiptAsync = ref.watch(saleReceiptDetailProvider(saleId));

    return Scaffold(
      key: ReceiptDetailScreen.screenKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        centerTitle: true,
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.sell);
            }
          },
        ),
        title: Text(
          l10n.receiptDetailTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: receiptAsync.when(
        loading: () => EssyEmptyErrorState.loading(
          title: l10n.statusInitializingDb,
        ),
        error: (_, __) => EssyEmptyErrorState(
          icon: Icons.error_outline_rounded,
          title: l10n.statusStartupErrorTitle,
          isError: true,
        ),
        data: (receipt) {
          if (receipt == null) {
            return EssyEmptyErrorState(
              icon: Icons.receipt_long_outlined,
              title: l10n.receiptNotFoundMessage,
            );
          }
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              spacing.md,
              spacing.md,
              spacing.md,
              spacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Centered Green Checkmark Ring & Status Header
                    Center(
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? EssyColors.darkGreen.withOpacity(0.55)
                              : const Color(0xFFDCFCE7),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ext.success,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.checkoutSuccessTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: isDark
                            ? const Color(0xFF86EFAC)
                            : EssyColors.darkGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.statusOfflineReady} • ${l10n.checkoutSyncOutboxLabel}: ${receipt.syncStatus.name}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? EssyColors.darkGreen.withOpacity(0.5)
                              : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.checkoutReceiptNumber(receipt.saleNumber),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : EssyColors.darkGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Classic White Paper Receipt Card
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            receipt.shopName,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${clock.formatDateTime(receipt.createdAtEpochMs)} • '
                            '${l10n.receiptCashierLabel}: ${receipt.cashierName}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _DottedReceiptDivider(color: colors.outlineVariant),
                          const SizedBox(height: 12),

                          // Purchased Items Table
                          for (final item in receipt.items)
                            _ReceiptLineRow(item: item),

                          const SizedBox(height: 10),
                          _DottedReceiptDivider(color: colors.outlineVariant),
                          const SizedBox(height: 12),

                          // Totals Breakdown
                          _ReceiptSummaryRow(
                            label: l10n.sellSubtotal,
                            value: LkrMoney.format(receipt.subtotalCents),
                          ),
                          _ReceiptSummaryRow(
                            label: l10n.sellDiscount,
                            value: receipt.discountCents > 0
                                ? '-${LkrMoney.format(receipt.discountCents)}'
                                : LkrMoney.format(0),
                          ),
                          _ReceiptSummaryRow(
                            label: l10n.sellTotal,
                            value: LkrMoney.format(receipt.totalCents),
                            bold: true,
                          ),
                          _ReceiptSummaryRow(
                            label: l10n.checkoutCashReceived,
                            value: LkrMoney.format(receipt.cashReceivedCents),
                            valueColor: EssyColors.kadeEmeraldLight,
                            bold: true,
                          ),

                          const SizedBox(height: 12),

                          // Warm Amber CHANGE DUE Strip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF451A03)
                                  : const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.checkoutChangeToReturn.toUpperCase(),
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: isDark
                                          ? const Color(0xFFFDBA74)
                                          : const Color(0xFF9A3412),
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                                Text(
                                  LkrMoney.format(receipt.changeGivenCents),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: isDark
                                        ? const Color(0xFFFDBA74)
                                        : ext.accentOrange,
                                    fontWeight: FontWeight.w900,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Payment Mode & Status Footer
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${l10n.checkoutCashReceived}: Cash',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                'Paid',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: ext.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Bottom Full-Width Emerald + New Sale Button
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        key: ReceiptDetailScreen.newSaleButtonKey,
                        style: FilledButton.styleFrom(
                          backgroundColor: EssyColors.kadeEmeraldLight,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          // DEF-PILOT-01: Guarantee mobile Sell returns to the
                          // product catalog rather than an empty cart overlay.
                          ref
                              .read(mobileCartOverlayVisibleProvider.notifier)
                              .state = false;
                          context.go(AppRoutes.sell);
                        },
                        icon: const Icon(Icons.add_box_outlined, size: 20),
                        label: Text(
                          l10n.checkoutNextCustomer,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

class _DottedReceiptDivider extends StatelessWidget {
  const _DottedReceiptDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dashCount = (constraints.maxWidth / 8).floor().clamp(8, 80);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            dashCount,
            (_) => Container(
              width: 4,
              height: 1,
              color: color,
            ),
          ),
        );
      },
    );
  }
}

class _ReceiptLineRow extends StatelessWidget {
  const _ReceiptLineRow({required this.item});

  final ReceiptLineItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final qty = LkrMoney.formatQuantity(item.quantityMilli);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productNameSnapshot,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$qty ${item.unitTypeSnapshot.displayLabel} × '
                  '${LkrMoney.format(item.unitPriceCentsSnapshot)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            LkrMoney.format(item.lineTotalCents),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptSummaryRow extends StatelessWidget {
  const _ReceiptSummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: bold ? colors.onSurface : colors.onSurfaceVariant,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: valueColor ?? colors.onSurface,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
