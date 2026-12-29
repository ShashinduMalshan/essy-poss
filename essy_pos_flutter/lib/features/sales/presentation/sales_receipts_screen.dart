import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _SalesReportPeriod { daily, weekly, monthly }

/// Completed offline sales report & receipts screen matching the Essy POS
/// Sales Report design: Daily/Weekly/Monthly segmented pills, Net Sales KPI
/// card, pure-Flutter Hourly Sales Trend bar chart, and Recent Transactions.
class SalesReceiptsScreen extends ConsumerStatefulWidget {
  const SalesReceiptsScreen({super.key});

  static const Key screenKey = Key('sales_receipts_screen');

  @override
  ConsumerState<SalesReceiptsScreen> createState() =>
      _SalesReceiptsScreenState();
}

class _SalesReceiptsScreenState extends ConsumerState<SalesReceiptsScreen> {
  _SalesReportPeriod _period = _SalesReportPeriod.daily;
  bool _showAllTransactions = false;

  /// Asia/Colombo UTC+5:30 fixed offset in milliseconds.
  static const int _colomboOffsetMs = 19800000;
  static const int _msPerDay = 86400000;

  List<SaleReceipt> _filterByPeriod(
    List<SaleReceipt> receipts,
    int nowEpochMs,
  ) {
    final colomboNow = nowEpochMs + _colomboOffsetMs;
    final startOfTodayColombo = colomboNow - (colomboNow % _msPerDay);
    final int cutoffEpochMs;
    switch (_period) {
      case _SalesReportPeriod.daily:
        cutoffEpochMs = startOfTodayColombo - _colomboOffsetMs;
      case _SalesReportPeriod.weekly:
        cutoffEpochMs =
            (startOfTodayColombo - (6 * _msPerDay)) - _colomboOffsetMs;
      case _SalesReportPeriod.monthly:
        cutoffEpochMs =
            (startOfTodayColombo - (29 * _msPerDay)) - _colomboOffsetMs;
    }
    return receipts
        .where((r) => r.createdAtEpochMs >= cutoffEpochMs)
        .toList(growable: false);
  }

  /// Buckets sales into 8 two-hour Asia/Colombo slots (08:00..22:00) using
  /// pure 64-bit integer LKR cents.
  List<int> _computeHourlyBucketsCents(List<SaleReceipt> receipts) {
    final buckets = List<int>.filled(8, 0);
    for (final r in receipts) {
      final colomboMs = r.createdAtEpochMs + _colomboOffsetMs;
      final hour = ((colomboMs % _msPerDay) ~/ 3600000).clamp(0, 23);
      final idx = ((hour - 8) ~/ 2).clamp(0, 7);
      buckets[idx] += r.totalCents;
    }
    return buckets;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final isDark = theme.brightness == Brightness.dark;
    final clock = ref.watch(timeProvider);
    final session = ref.watch(authenticatedSessionContextProvider);
    final receiptsAsync = ref.watch(recentReceiptsProvider);

    return Scaffold(
      key: SalesReceiptsScreen.screenKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: receiptsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
          data: (allReceipts) {
            final nowMs = clock.nowEpochMs();
            final periodReceipts = _filterByPeriod(allReceipts, nowMs);
            // If Daily has 0 sales but there are historical receipts, still show
            // real period metrics (0) while keeping Recent Transactions visible.
            final netSalesCents = periodReceipts.fold<int>(
              0,
              (sum, r) => sum + r.totalCents,
            );
            final txCount = periodReceipts.length;
            final avgSaleCents = txCount > 0 ? netSalesCents ~/ txCount : 0;
            final hourlyBuckets = _computeHourlyBucketsCents(periodReceipts);

            final periodTitle = switch (_period) {
              _SalesReportPeriod.daily => "TODAY'S NET SALES",
              _SalesReportPeriod.weekly => 'LAST 7 DAYS NET SALES',
              _SalesReportPeriod.monthly => 'LAST 30 DAYS NET SALES',
            };

            final displayList = _showAllTransactions
                ? allReceipts
                : allReceipts.take(10).toList(growable: false);

            return ListView(
              padding: EdgeInsets.fromLTRB(
                spacing.md,
                spacing.sm,
                spacing.md,
                spacing.xl,
              ),
              children: [
                // Top Shop • Role Badge
                if (session != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${session.shopName} • ${session.role.name.toUpperCase()}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),

                // Header Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.salesHeaderTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            clock.formatDateTime(nowMs).split(' ').first,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Segmented Daily / Weekly / Monthly Selector
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? colors.surfaceContainerHighest
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _PeriodSegment(
                        label: 'Daily',
                        selected: _period == _SalesReportPeriod.daily,
                        onTap: () =>
                            setState(() => _period = _SalesReportPeriod.daily),
                      ),
                      _PeriodSegment(
                        label: 'Weekly',
                        selected: _period == _SalesReportPeriod.weekly,
                        onTap: () =>
                            setState(() => _period = _SalesReportPeriod.weekly),
                      ),
                      _PeriodSegment(
                        label: 'Monthly',
                        selected: _period == _SalesReportPeriod.monthly,
                        onTap: () => setState(
                            () => _period = _SalesReportPeriod.monthly),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Clean White NET SALES KPI Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        periodTitle,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        LkrMoney.format(netSalesCents),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: colors.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Divider(height: 1, color: colors.outlineVariant),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _SalesMetricMini(
                              label: 'Transactions',
                              value: '$txCount',
                            ),
                          ),
                          Expanded(
                            child: _SalesMetricMini(
                              label: 'Avg. Sale',
                              value: LkrMoney.format(avgSaleCents),
                            ),
                          ),
                          Expanded(
                            child: _SalesMetricMini(
                              label: 'Cash',
                              value: LkrMoney.format(netSalesCents),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Pure-Flutter Hourly Sales Trend Bar Chart
                Text(
                  'Hourly Sales Trend',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  txCount > 0
                      ? 'Recorded offline in Asia/Colombo time'
                      : 'No sales recorded in this period yet',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                _HourlySalesBarChart(bucketsCents: hourlyBuckets),

                const SizedBox(height: 20),

                // Recent Transactions Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Transactions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (allReceipts.length > 10)
                      TextButton(
                        onPressed: () => setState(
                          () => _showAllTransactions = !_showAllTransactions,
                        ),
                        child: Text(
                          _showAllTransactions
                              ? 'Show Less'
                              : 'View All (${allReceipts.length})',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                if (allReceipts.isEmpty)
                  Container(
                    padding: EdgeInsets.all(spacing.xl),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Center(
                      child: Text(
                        l10n.salesEmptyMessage,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < displayList.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              indent: 14,
                              endIndent: 14,
                              color: colors.outlineVariant,
                            ),
                          _TransactionRow(
                            receipt: displayList[i],
                            formattedTime: clock.formatDateTime(
                              displayList[i].createdAtEpochMs,
                            ),
                            onTap: () => context.go(
                              AppRoutes.saleReceipt(displayList[i].saleId),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PeriodSegment extends StatelessWidget {
  const _PeriodSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Expanded(
      child: Material(
        color: selected ? EssyColors.kadeEmeraldLight : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected ? Colors.white : colors.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SalesMetricMini extends StatelessWidget {
  const _SalesMetricMini({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _HourlySalesBarChart extends StatelessWidget {
  const _HourlySalesBarChart({required this.bucketsCents});

  final List<int> bucketsCents;

  static const List<String> _labels = <String>[
    '08:00',
    '10:00',
    '12:00',
    '14:00',
    '16:00',
    '18:00',
    '20:00',
    '22:00',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxVal = bucketsCents.fold<int>(0, (m, v) => v > m ? v : m);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: SizedBox(
        height: 150,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < bucketsCents.length; i++)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: maxVal > 0
                              ? (bucketsCents[i] / maxVal).clamp(0.06, 1.0)
                              : 0.08,
                          child: Container(
                            width: 16,
                            decoration: BoxDecoration(
                              color: maxVal > 0 && bucketsCents[i] > 0
                                  ? EssyColors.kadeEmeraldLight
                                  : colors.outlineVariant.withOpacity(0.6),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _labels[i],
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9.5,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.receipt,
    required this.formattedTime,
    required this.onTap,
  });

  final SaleReceipt receipt;
  final String formattedTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      key: Key('receipt_tile_${receipt.saleId}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withOpacity(0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receipt.saleNumber,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formattedTime,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? EssyColors.darkGreen.withOpacity(0.45)
                              : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          receipt.cashierName,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : EssyColors.darkGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LkrMoney.format(receipt.totalCents),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Cash',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
