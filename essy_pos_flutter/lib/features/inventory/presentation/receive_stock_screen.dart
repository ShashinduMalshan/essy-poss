import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Offline stock receiving screen (`PURCHASE_RECEIVED`).
class ReceiveStockScreen extends ConsumerStatefulWidget {
  const ReceiveStockScreen({super.key, this.initialProductId});

  final String? initialProductId;

  static const Key screenKey = Key('receive_stock_screen');
  static const Key productDropdownKey = Key('receive_stock_product_dropdown');
  static const Key quantityFieldKey = Key('receive_stock_qty_field');
  static const Key referenceFieldKey = Key('receive_stock_ref_field');
  static const Key noteFieldKey = Key('receive_stock_note_field');
  static const Key saveButtonKey = Key('receive_stock_save_button');

  @override
  ConsumerState<ReceiveStockScreen> createState() => _ReceiveStockScreenState();
}

class _ReceiveStockScreenState extends ConsumerState<ReceiveStockScreen> {
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _refController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _selectedProductId;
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
    _refController.dispose();
    _noteController.dispose();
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
    setState(() => _localError = null);

    final result = await ref
        .read(inventoryActionControllerProvider.notifier)
        .submitReceiveStock(
          productId: selected.id,
          quantityMilli: parsedMilli,
          referenceId: _refController.text,
          note: _noteController.text,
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
      key: ReceiveStockScreen.screenKey,
      appBar: AppBar(title: Text(l10n.inventoryReceiveStockTitle)),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
        data: (products) {
          final selected =
              products.where((p) => p.id == _selectedProductId).firstOrNull;
          final parsedMilli =
              LkrMoney.parseQuantityToMilliOrNull(_qtyController.text);
          final projectedMilli = (selected != null && parsedMilli != null)
              ? selected.currentStockMilli + parsedMilli
              : null;

          return SingleChildScrollView(
            padding: EdgeInsets.all(spacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      key: ReceiveStockScreen.productDropdownKey,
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
                                    color: theme.colorScheme.primary,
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
                      key: ReceiveStockScreen.quantityFieldKey,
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
                      key: ReceiveStockScreen.referenceFieldKey,
                      controller: _refController,
                      decoration: InputDecoration(
                        labelText: l10n.inventoryReferenceLabel,
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    TextField(
                      key: ReceiveStockScreen.noteFieldKey,
                      controller: _noteController,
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
                        key: ReceiveStockScreen.saveButtonKey,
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
