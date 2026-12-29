import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/product_visual_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Primary offline inventory overview screen (`/stock`) matching the Essy POS
/// Stock & Inventory dashboard design (pastel KPI cards, side-by-side Receive /
/// Adjust actions, Critical Alerts carousel, and Items Needing Restock with
/// real product photos).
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
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final isDark = theme.brightness == Brightness.dark;

    final overviewAsync = ref.watch(inventoryOverviewProvider);
    final lowStockAsync = ref.watch(lowStockProductsProvider);
    final outOfStockAsync = ref.watch(outOfStockProductsProvider);
    final categoriesAsync = ref.watch(categoryStockTotalsProvider);
    final activeProductsAsync = ref.watch(activeInventoryProductsProvider);

    final imageByProductId = <String, String?>{
      for (final p in activeProductsAsync.valueOrNull ?? const [])
        p.id: p.imageUrl,
    };

    return Scaffold(
      key: screenKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: overviewAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
          data: (overview) {
            final lowItems =
                lowStockAsync.valueOrNull ?? const <ProductStockItem>[];
            final outItems =
                outOfStockAsync.valueOrNull ?? const <ProductStockItem>[];
            final criticalCount = lowItems.length;

            return ListView(
              padding: EdgeInsets.fromLTRB(
                spacing.md,
                spacing.sm,
                spacing.md,
                spacing.xl,
              ),
              children: [
                // Top Offline Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ext.success,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.statusOfflineReady,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: EssyColors.kadeEmeraldLight,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Header Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.inventoryOverviewTitle,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${overview.activeProductCount} ${l10n.inventoryActiveSkusLabel} • '
                            '${LkrMoney.format(overview.totalRetailValueCents)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: historyActionKey,
                      tooltip: l10n.inventoryMovementHistoryTitle,
                      onPressed: () => context.go(AppRoutes.stockHistory),
                      icon: const Icon(Icons.history_rounded),
                    ),
                    IconButton(
                      key: lowStockActionKey,
                      tooltip: l10n.inventoryLowStockTitle,
                      onPressed: () => context.go(AppRoutes.stockLowStock),
                      icon: Badge(
                        isLabelVisible: overview.lowStockCount > 0,
                        label: Text('${overview.lowStockCount}'),
                        child: const Icon(Icons.notifications_none_rounded),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 3 Pastel KPI Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _StockKpiCard(
                        title: l10n.inventoryActiveSkusLabel,
                        value: '${overview.activeProductCount}',
                        subtitle: 'Active',
                        bgColor: colors.surface,
                        borderColor: colors.outlineVariant,
                        valueColor: colors.onSurface,
                        subtitleColor: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StockKpiCard(
                        title: l10n.inventoryLowStockCountLabel,
                        value: '${overview.lowStockCount}',
                        subtitle: 'Low Stock',
                        icon: Icons.warning_amber_rounded,
                        bgColor: isDark
                            ? const Color(0xFF451A03)
                            : const Color(0xFFFEF3C7),
                        borderColor: isDark
                            ? const Color(0xFF92400E)
                            : const Color(0xFFFDE68A),
                        valueColor: isDark
                            ? const Color(0xFFFBBF24)
                            : const Color(0xFFD97706),
                        subtitleColor: isDark
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFF92400E),
                        onTap: () => context.go(AppRoutes.stockLowStock),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StockKpiCard(
                        title: l10n.inventoryOutOfStockCountLabel,
                        value: '${overview.outOfStockCount}',
                        subtitle: 'Out of Stock',
                        icon: Icons.error_outline_rounded,
                        bgColor: isDark
                            ? const Color(0xFF450A0A)
                            : const Color(0xFFFEE2E2),
                        borderColor: isDark
                            ? const Color(0xFF991B1B)
                            : const Color(0xFFFECACA),
                        valueColor: isDark
                            ? const Color(0xFFF87171)
                            : const Color(0xFFDC2626),
                        subtitleColor: isDark
                            ? const Color(0xFFFECACA)
                            : const Color(0xFF991B1B),
                        onTap: () => context.go(AppRoutes.stockLowStock),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Two Side-by-Side Primary Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          key: receiveStockActionKey,
                          style: FilledButton.styleFrom(
                            backgroundColor: EssyColors.kadeEmeraldLight,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: () => context.go(AppRoutes.stockReceive),
                          icon:
                              const Icon(Icons.inventory_2_outlined, size: 18),
                          label: Text(
                            l10n.inventoryReceiveStockTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          key: adjustStockActionKey,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: colors.surface,
                            foregroundColor: EssyColors.kadeEmeraldLight,
                            side: const BorderSide(
                              color: EssyColors.kadeEmeraldLight,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: () => context.go(AppRoutes.stockAdjust),
                          icon: const Icon(Icons.tune_rounded, size: 18),
                          label: Text(
                            l10n.inventoryAdjustStockTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // CRITICAL ALERTS Horizontal Cards
                if (outItems.isNotEmpty || lowItems.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'CRITICAL ALERTS ($criticalCount)',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (outItems.isNotEmpty)
                            _CriticalAlertCard(
                              title: '${outItems.length} Products Out of Stock',
                              previewNames: outItems
                                  .take(3)
                                  .map((e) => e.name)
                                  .join(', '),
                              actionLabel: 'Reorder Now',
                              bgColor: isDark
                                  ? const Color(0xFF450A0A)
                                  : const Color(0xFFFEF2F2),
                              borderColor: isDark
                                  ? const Color(0xFF991B1B)
                                  : const Color(0xFFFCA5A5),
                              titleColor: isDark
                                  ? const Color(0xFFF87171)
                                  : const Color(0xFFDC2626),
                              onTap: () => context.go(AppRoutes.stockReceive),
                            ),
                          if (outItems.isNotEmpty && lowItems.isNotEmpty)
                            const SizedBox(width: 10),
                          if (lowItems.isNotEmpty)
                            _CriticalAlertCard(
                              title:
                                  '${lowItems.length} Products Below Threshold',
                              previewNames: lowItems
                                  .take(3)
                                  .map((e) => e.name)
                                  .join(', '),
                              actionLabel: l10n.inventoryLowStockTitle,
                              bgColor: isDark
                                  ? const Color(0xFF451A03)
                                  : const Color(0xFFFFFBEB),
                              borderColor: isDark
                                  ? const Color(0xFF92400E)
                                  : const Color(0xFFFCD34D),
                              titleColor: isDark
                                  ? const Color(0xFFFBBF24)
                                  : const Color(0xFFB45309),
                              onTap: () => context.go(AppRoutes.stockLowStock),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],

                // ITEMS NEEDING RESTOCK List with Real Product Photos
                if (lowItems.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ITEMS NEEDING RESTOCK',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.stockLowStock),
                        child: Text('View All (${lowItems.length})'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < lowItems.length && i < 8; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              indent: 14,
                              endIndent: 14,
                              color: colors.outlineVariant,
                            ),
                          _RestockProductRow(
                            item: lowItems[i],
                            imageUrl: imageByProductId[lowItems[i].productId],
                            onQuickRestock: () =>
                                context.go(AppRoutes.stockReceive),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                // Category Stock Valuation Summary
                const SizedBox(height: 20),
                Text(
                  l10n.inventoryCategoryTotalsTitle.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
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
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: colors.outlineVariant),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat.categoryName,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${cat.activeProductCount} items • '
                                        '${l10n.inventoryLowStockCountLabel}: ${cat.lowStockCount}',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      LkrMoney.format(cat.retailValueCents),
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${LkrMoney.formatQuantity(cat.totalStockMilli)} units',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
      ),
    );
  }
}

class _StockKpiCard extends StatelessWidget {
  const _StockKpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.bgColor,
    required this.borderColor,
    required this.valueColor,
    required this.subtitleColor,
    this.icon,
    this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color bgColor;
  final Color borderColor;
  final Color valueColor;
  final Color subtitleColor;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: subtitleColor,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (icon != null) Icon(icon, size: 16, color: valueColor),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: subtitleColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CriticalAlertCard extends StatelessWidget {
  const _CriticalAlertCard({
    required this.title,
    required this.previewNames,
    required this.actionLabel,
    required this.bgColor,
    required this.borderColor,
    required this.titleColor,
    required this.onTap,
  });

  final String title;
  final String previewNames;
  final String actionLabel;
  final Color bgColor;
  final Color borderColor;
  final Color titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 235,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: titleColor,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                previewNames,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                actionLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: EssyColors.kadeEmeraldLight,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestockProductRow extends StatelessWidget {
  const _RestockProductRow({
    required this.item,
    required this.imageUrl,
    required this.onQuickRestock,
  });

  final ProductStockItem item;
  final String? imageUrl;
  final VoidCallback onQuickRestock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isOut = item.isOutOfStock;

    final badgeBg = isOut
        ? (isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2))
        : (isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7));
    final badgeFg = isOut
        ? (isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626))
        : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          ProductVisualBadge(
            productName: item.name,
            unitType: item.unitType,
            imageUrl: imageUrl,
            size: 46,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Stock: ${LkrMoney.formatQuantity(item.currentStockMilli)} '
                      '${item.unitType.displayLabel} / Min: '
                      '${LkrMoney.formatQuantity(item.minStockMilli)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isOut ? 'Out of Stock' : 'Low Stock',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: badgeFg,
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
                LkrMoney.format(item.sellingPriceCents),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onQuickRestock,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? EssyColors.darkGreen.withOpacity(0.5)
                        : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: EssyColors.kadeEmeraldLight.withOpacity(0.45),
                    ),
                  ),
                  child: Text(
                    '+ Stock',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? const Color(0xFF86EFAC)
                          : EssyColors.kadeEmeraldLight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
