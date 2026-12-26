import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_validation_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({
    super.key,
    this.productId,
  });

  final String? productId;

  bool get isEditing => productId != null;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _openingStockController = TextEditingController(text: '0');
  final _minStockController = TextEditingController(text: '0');

  UnitType _unitType = UnitType.PCS;
  String? _selectedCategoryId;
  bool _hydrated = false;
  bool _isSaving = false;
  String? _errorBanner;

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _sellingPriceController.dispose();
    _costPriceController.dispose();
    _openingStockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  void _hydrateFromProduct(ProductModel product) {
    if (_hydrated) {
      return;
    }
    _hydrated = true;
    _nameController.text = product.name;
    _skuController.text = product.sku ?? '';
    _barcodeController.text = product.barcode ?? '';
    _sellingPriceController.text =
        LkrMoney.format(product.sellingPriceCents, includePrefix: false);
    _costPriceController.text = product.costPriceCents == null
        ? ''
        : LkrMoney.format(product.costPriceCents!, includePrefix: false);
    _minStockController.text = LkrMoney.formatQuantity(product.minStockMilli);
    _unitType = product.unitType;
    _selectedCategoryId = product.categoryId;
  }

  int? _parseNonNegativeQuantityMilli(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed == '0' ||
        trimmed == '0.0' ||
        trimmed == '0.00') {
      return 0;
    }
    return LkrMoney.parseQuantityToMilliOrNull(trimmed);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return;
    }

    final sellingPriceCents =
        LkrMoney.parseToCentsOrNull(_sellingPriceController.text);
    if (sellingPriceCents == null || sellingPriceCents <= 0) {
      setState(() => _errorBanner = l10n.validationSellingPriceInvalid);
      return;
    }

    final rawCost = _costPriceController.text.trim();
    int? costPriceCents;
    if (rawCost.isNotEmpty) {
      costPriceCents = LkrMoney.parseToCentsOrNull(rawCost);
      if (costPriceCents == null || costPriceCents < 0) {
        setState(() => _errorBanner = l10n.validationCostPriceInvalid);
        return;
      }
    }

    final minStockMilli =
        _parseNonNegativeQuantityMilli(_minStockController.text);
    if (minStockMilli == null) {
      setState(() => _errorBanner = l10n.validationMinStockInvalid);
      return;
    }

    int openingStockMilli = 0;
    if (!widget.isEditing) {
      final parsedOpening =
          _parseNonNegativeQuantityMilli(_openingStockController.text);
      if (parsedOpening == null) {
        setState(() => _errorBanner = l10n.validationOpeningStockInvalid);
        return;
      }
      openingStockMilli = parsedOpening;
    }

    setState(() {
      _errorBanner = null;
      _isSaving = true;
    });

    try {
      final repo = ref.read(productRepositoryProvider);
      final PosResult<ProductModel> result;
      if (widget.isEditing) {
        result = await repo.updateProduct(
          UpdateProductInput(
            shopId: session.shopId,
            deviceId: session.deviceId,
            userId: session.userId,
            productId: widget.productId!,
            name: _nameController.text,
            sku: _skuController.text,
            barcode: _barcodeController.text,
            categoryId: _selectedCategoryId,
            sellingPriceCents: sellingPriceCents,
            costPriceCents: costPriceCents,
            minStockMilli: minStockMilli,
            unitType: _unitType,
          ),
        );
      } else {
        result = await repo.createProduct(
          CreateProductInput(
            shopId: session.shopId,
            deviceId: session.deviceId,
            userId: session.userId,
            name: _nameController.text,
            sku: _skuController.text,
            barcode: _barcodeController.text,
            categoryId: _selectedCategoryId,
            sellingPriceCents: sellingPriceCents,
            costPriceCents: costPriceCents,
            openingStockMilli: openingStockMilli,
            minStockMilli: minStockMilli,
            unitType: _unitType,
          ),
        );
      }

      if (!mounted) {
        return;
      }

      switch (result) {
        case PosSuccess<ProductModel>():
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.isEditing
                    ? l10n.productsUpdatedSuccess
                    : l10n.productsSavedSuccess,
              ),
            ),
          );
          context.pop();
        case PosError<ProductModel>(message: final msg, code: final code):
          setState(
            () => _errorBanner = localizeCatalogError(l10n, code, msg),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final categories = ref.watch(allShopCategoriesProvider).valueOrNull ??
        const <CategoryModel>[];

    if (widget.isEditing) {
      final existingAsync = ref.watch(productDetailProvider(widget.productId!));
      if (existingAsync.isLoading && !_hydrated) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.productsEditTitle)),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      final existing = existingAsync.valueOrNull;
      if (existing == null && !_hydrated) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.productsEditTitle)),
          body: Center(child: Text(l10n.productsNotFoundMessage)),
        );
      }
      if (existing != null) {
        _hydrateFromProduct(existing);
      }
    }

    // Show all active categories plus the product's currently assigned category even if inactive.
    final selectableCategories = categories
        .where((c) => c.isActive || c.id == _selectedCategoryId)
        .toList(growable: false);
    final effectiveCategoryId =
        selectableCategories.any((c) => c.id == _selectedCategoryId)
            ? _selectedCategoryId
            : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.productsEditTitle : l10n.productsCreateTitle,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorBanner != null) ...[
                  Container(
                    key: const Key('product_form_error_banner'),
                    padding: EdgeInsets.all(spacing.md),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: EssyShapes.borderMedium,
                    ),
                    child: Text(
                      _errorBanner!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.md),
                ],
                TextField(
                  key: const Key('product_form_name'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration:
                      InputDecoration(labelText: l10n.productsFieldName),
                ),
                SizedBox(height: spacing.md),
                DropdownButtonFormField<String?>(
                  key: const Key('product_form_category'),
                  value: effectiveCategoryId,
                  decoration: InputDecoration(
                    labelText: l10n.productsFieldCategory,
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.labelNone),
                    ),
                    for (final category in selectableCategories)
                      DropdownMenuItem<String?>(
                        value: category.id,
                        child: Text(
                          category.isActive
                              ? category.name
                              : '${category.name} (${l10n.categoriesStatusInactive})',
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _selectedCategoryId = value),
                ),
                SizedBox(height: spacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('product_form_sku'),
                        controller: _skuController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: l10n.productsFieldSku,
                        ),
                      ),
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: TextField(
                        key: const Key('product_form_barcode'),
                        controller: _barcodeController,
                        decoration: InputDecoration(
                          labelText: l10n.productsFieldBarcode,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.md),
                DropdownButtonFormField<UnitType>(
                  key: const Key('product_form_unit'),
                  value: _unitType,
                  decoration: InputDecoration(
                    labelText: l10n.productsFieldUnit,
                  ),
                  items: [
                    for (final unit in UnitType.values)
                      DropdownMenuItem<UnitType>(
                        value: unit,
                        child: Text('${unit.name} (${unit.displayLabel})'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _unitType = value);
                    }
                  },
                ),
                SizedBox(height: spacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('product_form_selling_price'),
                        controller: _sellingPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.productsFieldSellingPrice,
                        ),
                      ),
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: TextField(
                        key: const Key('product_form_cost_price'),
                        controller: _costPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.productsFieldCostPrice,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.md),
                Row(
                  children: [
                    if (!widget.isEditing) ...[
                      Expanded(
                        child: TextField(
                          key: const Key('product_form_opening_stock'),
                          controller: _openingStockController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: _unitType.allowsDecimal,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.productsFieldOpeningStock,
                          ),
                        ),
                      ),
                      SizedBox(width: spacing.md),
                    ],
                    Expanded(
                      child: TextField(
                        key: const Key('product_form_min_stock'),
                        controller: _minStockController,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: _unitType.allowsDecimal,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.productsFieldMinStock,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.xl),
                SizedBox(
                  height: spacing.primaryButtonHeight,
                  child: FilledButton(
                    key: const Key('product_form_save_button'),
                    onPressed: _isSaving ? null : _submit,
                    child: Text(l10n.actionSave),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
