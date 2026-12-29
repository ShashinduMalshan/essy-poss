import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:flutter/foundation.dart';

/// Immutable domain representation of a grocery product with resolved category metadata.
@immutable
class ProductModel {
  const ProductModel({
    required this.id,
    required this.shopId,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIsActive,
    required this.name,
    required this.nameSearchKey,
    required this.sku,
    required this.barcode,
    this.imageUrl,
    required this.sellingPriceCents,
    required this.costPriceCents,
    required this.currentStockMilli,
    required this.minStockMilli,
    required this.unitType,
    required this.salesCount,
    required this.lastSoldAtEpochMs,
    required this.isActive,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
  });

  final String id;
  final String shopId;
  final String? categoryId;
  final String? categoryName;
  final bool? categoryIsActive;
  final String name;
  final String nameSearchKey;
  final String? sku;
  final String? barcode;
  final String? imageUrl;
  final int sellingPriceCents;
  final int? costPriceCents;
  final int currentStockMilli;
  final int minStockMilli;
  final UnitType unitType;
  final int salesCount;
  final int? lastSoldAtEpochMs;
  final bool isActive;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  bool get isOutOfStock => currentStockMilli <= 0;

  bool get isLowStock => !isOutOfStock && currentStockMilli <= minStockMilli;

  bool get hasInactiveCategory =>
      categoryId != null && categoryIsActive == false;

  /// Exact integer-cent gross profit per whole unit if cost price is recorded.
  int? get unitProfitCents =>
      costPriceCents == null ? null : sellingPriceCents - costPriceCents!;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ProductModel &&
            id == other.id &&
            shopId == other.shopId &&
            categoryId == other.categoryId &&
            categoryName == other.categoryName &&
            categoryIsActive == other.categoryIsActive &&
            name == other.name &&
            nameSearchKey == other.nameSearchKey &&
            sku == other.sku &&
            barcode == other.barcode &&
            sellingPriceCents == other.sellingPriceCents &&
            costPriceCents == other.costPriceCents &&
            currentStockMilli == other.currentStockMilli &&
            minStockMilli == other.minStockMilli &&
            unitType == other.unitType &&
            salesCount == other.salesCount &&
            lastSoldAtEpochMs == other.lastSoldAtEpochMs &&
            isActive == other.isActive &&
            createdAtEpochMs == other.createdAtEpochMs &&
            updatedAtEpochMs == other.updatedAtEpochMs;
  }

  @override
  int get hashCode => Object.hash(
        id,
        shopId,
        categoryId,
        categoryName,
        categoryIsActive,
        name,
        sku,
        barcode,
        sellingPriceCents,
        costPriceCents,
        currentStockMilli,
        minStockMilli,
        unitType,
        salesCount,
        lastSoldAtEpochMs,
        isActive,
        createdAtEpochMs,
        updatedAtEpochMs,
      );
}

enum ProductStatusFilter {
  activeOnly,
  inactiveOnly,
  all,
}

enum ProductSearchMode {
  /// Automatically selects the optimal single indexed path:
  /// - Empty query -> category/active browse
  /// - Numeric >= 4 digits -> barcode prefix/exact B-Tree range scan
  /// - Otherwise -> name search (and exact SKU lookup when formatted as SKU)
  auto,
  name,
  barcodeExact,
  barcodePrefix,
  sku,
}

@immutable
class ProductSearchFilter {
  const ProductSearchFilter({
    this.query = '',
    this.searchMode = ProductSearchMode.auto,
    this.categoryId,
    this.statusFilter = ProductStatusFilter.activeOnly,
    this.limit = defaultPageSize,
    this.offset = 0,
  });

  static const int defaultPageSize = 80;

  final String query;
  final ProductSearchMode searchMode;
  final String? categoryId;
  final ProductStatusFilter statusFilter;
  final int limit;
  final int offset;

  ProductSearchFilter copyWith({
    String? query,
    ProductSearchMode? searchMode,
    String? categoryId,
    bool clearCategoryId = false,
    ProductStatusFilter? statusFilter,
    int? limit,
    int? offset,
  }) {
    return ProductSearchFilter(
      query: query ?? this.query,
      searchMode: searchMode ?? this.searchMode,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      statusFilter: statusFilter ?? this.statusFilter,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ProductSearchFilter &&
            query == other.query &&
            searchMode == other.searchMode &&
            categoryId == other.categoryId &&
            statusFilter == other.statusFilter &&
            limit == other.limit &&
            offset == other.offset;
  }

  @override
  int get hashCode => Object.hash(
        query,
        searchMode,
        categoryId,
        statusFilter,
        limit,
        offset,
      );
}

@immutable
class CreateProductInput {
  const CreateProductInput({
    required this.shopId,
    required this.deviceId,
    required this.userId,
    required this.name,
    this.sku,
    this.barcode,
    this.imageUrl,
    this.categoryId,
    required this.sellingPriceCents,
    this.costPriceCents,
    required this.openingStockMilli,
    required this.minStockMilli,
    required this.unitType,
  });

  final String shopId;
  final String deviceId;
  final String userId;
  final String name;
  final String? sku;
  final String? barcode;
  final String? imageUrl;
  final String? categoryId;
  final int sellingPriceCents;
  final int? costPriceCents;
  final int openingStockMilli;
  final int minStockMilli;
  final UnitType unitType;
}

@immutable
class UpdateProductInput {
  const UpdateProductInput({
    required this.shopId,
    required this.deviceId,
    required this.userId,
    required this.productId,
    required this.name,
    this.sku,
    this.barcode,
    this.imageUrl,
    this.categoryId,
    required this.sellingPriceCents,
    this.costPriceCents,
    required this.minStockMilli,
    required this.unitType,
  });

  final String shopId;
  final String deviceId;
  final String userId;
  final String productId;
  final String name;
  final String? sku;
  final String? barcode;
  final String? imageUrl;
  final String? categoryId;
  final int sellingPriceCents;
  final int? costPriceCents;
  final int minStockMilli;
  final UnitType unitType;
}

enum ProductValidationErrorCode {
  nameRequired,
  nameTooShort,
  nameTooLong,
  invalidSkuFormat,
  invalidBarcodeFormat,
  sellingPriceInvalid,
  costPriceNegative,
  openingStockNegative,
  minStockNegative,
  decimalNotAllowedForUnit,
  duplicateBarcode,
  duplicateSku,
  categoryNotFound,
  categoryInactive,
  notFound,
}

abstract final class ProductValidator {
  static const int minNameLength = 2;
  static const int maxNameLength = 120;
  static final RegExp _skuPattern = RegExp(r'^[A-Z0-9][A-Z0-9._-]{1,31}$');
  static final RegExp _barcodePattern = RegExp(r'^[^\s]{3,64}$');

  static String normalizeName(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String? normalizeSku(String? raw) {
    final trimmed = raw?.trim().toUpperCase();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static String? normalizeBarcode(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static ProductValidationErrorCode? validateCreate(CreateProductInput input) {
    final common = _validateCommon(
      name: input.name,
      sku: input.sku,
      barcode: input.barcode,
      sellingPriceCents: input.sellingPriceCents,
      costPriceCents: input.costPriceCents,
      minStockMilli: input.minStockMilli,
      unitType: input.unitType,
    );
    if (common != null) {
      return common;
    }
    if (input.openingStockMilli < 0) {
      return ProductValidationErrorCode.openingStockNegative;
    }
    if (!input.unitType.allowsDecimal && input.openingStockMilli % 1000 != 0) {
      return ProductValidationErrorCode.decimalNotAllowedForUnit;
    }
    return null;
  }

  static ProductValidationErrorCode? validateUpdate(UpdateProductInput input) {
    return _validateCommon(
      name: input.name,
      sku: input.sku,
      barcode: input.barcode,
      sellingPriceCents: input.sellingPriceCents,
      costPriceCents: input.costPriceCents,
      minStockMilli: input.minStockMilli,
      unitType: input.unitType,
    );
  }

  static ProductValidationErrorCode? _validateCommon({
    required String name,
    required String? sku,
    required String? barcode,
    required int sellingPriceCents,
    required int? costPriceCents,
    required int minStockMilli,
    required UnitType unitType,
  }) {
    final normalizedName = normalizeName(name);
    if (normalizedName.isEmpty) {
      return ProductValidationErrorCode.nameRequired;
    }
    if (normalizedName.length < minNameLength) {
      return ProductValidationErrorCode.nameTooShort;
    }
    if (normalizedName.length > maxNameLength) {
      return ProductValidationErrorCode.nameTooLong;
    }

    final normalizedSku = normalizeSku(sku);
    if (normalizedSku != null && !_skuPattern.hasMatch(normalizedSku)) {
      return ProductValidationErrorCode.invalidSkuFormat;
    }

    final normalizedBarcode = normalizeBarcode(barcode);
    if (normalizedBarcode != null &&
        !_barcodePattern.hasMatch(normalizedBarcode)) {
      return ProductValidationErrorCode.invalidBarcodeFormat;
    }

    if (sellingPriceCents <= 0) {
      return ProductValidationErrorCode.sellingPriceInvalid;
    }
    if (costPriceCents != null && costPriceCents < 0) {
      return ProductValidationErrorCode.costPriceNegative;
    }
    if (minStockMilli < 0) {
      return ProductValidationErrorCode.minStockNegative;
    }
    if (!unitType.allowsDecimal && minStockMilli % 1000 != 0) {
      return ProductValidationErrorCode.decimalNotAllowedForUnit;
    }

    return null;
  }
}
