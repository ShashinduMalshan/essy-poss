import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Completed offline sales receipts list allowing cashiers to reopen any saved receipt.
/// (Refunds and daily report analytics land in Phase 3.)
class SalesReceiptsScreen extends ConsumerWidget {
  const SalesReceiptsScreen({super.key});

  static const Key screenKey = Key('sales_receipts_screen');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final clock = ref.watch(timeProvider);
    final receiptsAsync = ref.watch(recentReceiptsProvider);

    return Scaffold(
      key: SalesReceiptsScreen.screenKey,
      appBar: AppBar(
        title: Text(
          l10n.salesHeaderTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: receiptsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
        data: (receipts) {
          if (receipts.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.xl),
                child: Text(l10n.salesEmptyMessage),
              ),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.all(spacing.md),
            itemCount: receipts.length,
            separatorBuilder: (_, __) => SizedBox(height: spacing.sm),
            itemBuilder: (context, index) {
              final receipt = receipts[index];
              return Card(
                child: InkWell(
                  key: Key('receipt_tile_${receipt.saleId}'),
                  borderRadius: EssyShapes.borderMedium,
                  onTap: () =>
                      context.go(AppRoutes.saleReceipt(receipt.saleId)),
                  child: Padding(
                    padding: EdgeInsets.all(spacing.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                receipt.saleNumber,
                                style: theme.textTheme.titleMedium,
                              ),
                              SizedBox(height: spacing.xs),
                              Text(
                                '${clock.formatDateTime(receipt.createdAtEpochMs)} • ${receipt.cashierName}',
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
                              LkrMoney.format(receipt.totalCents),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              receipt.syncStatus.name,
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
