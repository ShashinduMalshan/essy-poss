import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_labels.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Offline stock adjustment screen supporting Increase, Reduce, Damaged, and Expired.
class StockAdjustmentScreen extends ConsumerStatefulWidget {
  const StockAdjustmentScreen({super.key, this.initialProductId});

  final String? initialProductId;

  static const Key screenKey = Key('stock_adjustment_screen');
  static const Key productDropdownKey = Key('adjust_stock_product_dropdown');
  static const Key typeDropdownKey = Key('adjust_stock_type_dropdown');
  static const Key quantityFieldKey = Key('adjust_stock_qty_field');
  static const Key reasonFieldKey = Key('adjust_stock_reason_field');
  static const Key saveButtonKey = Key('adjust_stock_save_button');

  static const List<StockMovementType> selectableTypes = <StockMovementType>[
    StockMovementType.MANUAL_ADJUSTMENT_IN,
    StockMovementType.MANUAL_ADJUSTMENT_OUT,
    StockMovementType.DAMAGED,
    StockMovementType.EXPIRED,
  ];

  @override
  ConsumerState<StockAdjustmentScreen> createState() =>
      _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends ConsumerState<StockAdjustmentScreen> {
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  String? _selectedProductId;
  StockMovementType _selectedType = StockMovementType.DAMAGED;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.initialProductId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(inventoryActionControllerProvider.notifier).resetFormSession();
      }
    });
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit(List<ProductModel> products) async {
    final l10n = AppLocalizations.of(context);
    final selected =
        products.where((p) => p.id == _selectedProductId).firstOrNull;
    if (selected == null) {
      setState(() => _localError = l10n.inventoryErrorSelectProduct);
      return;
    }
    final parsedMilli =
        LkrMoney.parseQuantityToMilliOrNull(_qtyController.text);
    if (parsedMilli == null) {
      setState(() => _localError = l10n.cartErrorQuantityPositive);
      return;
    }
    final unitErr = InventoryValidator.validateQuantityForUnit(
      quantityMilli: parsedMilli,
      unitType: selected.unitType,
    );
    if (unitErr != null) {
      setState(() => _localError = l10n.cartErrorQuantityPositive);
      return;
    }
    if (!_selectedType.isInflow && parsedMilli > selected.currentStockMilli) {
      setState(() => _localError = l10n.inventoryErrorInsufficientStock);
      return;
    }
    setState(() => _localError = null);

    final result = await ref
        .read(inventoryActionControllerProvider.notifier)
        .submitAdjustment(
          productId: selected.id,
          movementType: _selectedType,
          quantityMilli: parsedMilli,
          reason: _reasonController.text,
        );

    if (!mounted || result == null) {
      return;
    }

    switch (result) {
      case PosSuccess<StockAdjustmentResult>():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.inventorySavedMessage)),
        );
        Navigator.of(context).pop();
      case PosError<StockAdjustmentResult>(message: final msg):
        setState(() => _localError = msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final actionState = ref.watch(inventoryActionControllerProvider);
    final productsAsync = ref.watch(activeInventoryProductsProvider);

    return Scaffold(
      key: StockAdjustmentScreen.screenKey,
      appBar: AppBar(title: Text(l10n.inventoryAdjustStockTitle)),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
        data: (products) {
          final selected =
              products.where((p) => p.id == _selectedProductId).firstOrNull;
          final parsedMilli =
              LkrMoney.parseQuantityToMilliOrNull(_qtyController.text);
          final int? projectedMilli;
          if (selected != null && parsedMilli != null) {
            projectedMilli = _selectedType.isInflow
                ? selected.currentStockMilli + parsedMilli
                : selected.currentStockMilli - parsedMilli;
          } else {
            projectedMilli = null;
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(spacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      key: StockAdjustmentScreen.productDropdownKey,
                      value: selected?.id,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.inventorySelectProductLabel,
                      ),
                      items: [
                        for (final p in products)
                          DropdownMenuItem<String>(
                            value: p.id,
                            child: Text(
                              '${p.name} (${LkrMoney.formatQuantity(p.currentStockMilli)} ${p.unitType.displayLabel})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: actionState.isSubmitting
                          ? null
                          : (val) => setState(() {
                                _selectedProductId = val;
                                _localError = null;
                              }),
                    ),
                    SizedBox(height: spacing.md),
                    DropdownButtonFormField<StockMovementType>(
                      key: StockAdjustmentScreen.typeDropdownKey,
                      value: _selectedType,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.inventoryAdjustmentTypeLabel,
                      ),
                      items: [
                        for (final type
                            in StockAdjustmentScreen.selectableTypes)
                          DropdownMenuItem<StockMovementType>(
                            value: type,
                            child: Text(localizedMovementTypeLabel(l10n, type)),
                          ),
                      ],
                      onChanged: actionState.isSubmitting
                          ? null
                          : (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedType = val;
                                  _localError = null;
                                });
                              }
                            },
                    ),
                    SizedBox(height: spacing.md),
                    if (selected != null) ...[
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(spacing.md),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${l10n.inventoryCurrentStockLabel}: '
                                  '${LkrMoney.formatQuantity(selected.currentStockMilli)} ${selected.unitType.displayLabel}',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              if (projectedMilli != null)
                                Text(
                                  '→ ${LkrMoney.formatQuantity(projectedMilli)} ${selected.unitType.displayLabel}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: projectedMilli < 0
                                        ? theme.colorScheme.error
                                        : theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: spacing.md),
                    ],
                    TextField(
                      key: StockAdjustmentScreen.quantityFieldKey,
                      controller: _qtyController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: selected?.unitType.allowsDecimal ?? true,
                      ),
                      onChanged: (_) => setState(() => _localError = null),
                      decoration: InputDecoration(
                        labelText: l10n.stockQuantityUnitLabel(
                          selected?.unitType.displayLabel ?? 'units',
                        ),
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    TextField(
                      key: StockAdjustmentScreen.reasonFieldKey,
                      controller: _reasonController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.inventoryReasonLabel,
                      ),
                    ),
                    if (_localError != null) ...[
                      SizedBox(height: spacing.sm),
                      Text(
                        _localError!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    SizedBox(height: spacing.lg),
                    SizedBox(
                      height: spacing.primaryButtonHeight,
                      child: FilledButton(
                        key: StockAdjustmentScreen.saveButtonKey,
                        onPressed: actionState.isSubmitting
                            ? null
                            : () => _submit(products),
                        child: Text(l10n.stockSaveLedgerCta),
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
