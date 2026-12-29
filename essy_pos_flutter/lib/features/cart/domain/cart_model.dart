import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:flutter/foundation.dart';

/// Identifies an isolated persistent cart owned by a specific shop, cashier, and device.
@immutable
class CartScope {
  const CartScope({
    required this.shopId,
    required this.cashierId,
    required this.deviceId,
  });

  final String shopId;
  final String cashierId;
  final String deviceId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CartScope &&
            shopId == other.shopId &&
            cashierId == other.cashierId &&
            deviceId == other.deviceId;
  }

  @override
  int get hashCode => Object.hash(shopId, cashierId, deviceId);
}

/// Live availability status of a product currently sitting in a persistent cart.
enum CartItemAvailability {
  /// Product is active and ready to be billed.
  available,

  /// Product was deactivated while already in the cart.
  /// The cart row is preserved (never silently deleted) and checkout is blocked until removed.
  productInactive,

  /// Product record is missing from the shop catalog while still referenced by a cart draft row.
  /// The cart row is preserved (never silently deleted) and checkout is blocked until removed.
  productMissing,
}

/// Immutable cart line item combining persisted draft fields with live SQLite product state.
@immutable
class CartItemModel {
  const CartItemModel({
    required this.shopId,
    required this.cashierId,
    required this.deviceId,
    required this.productId,
    required this.productName,
    required this.unitType,
    required this.quantityMilli,
    required this.snapshotUnitPriceCents,
    required this.currentUnitPriceCents,
    required this.currentStockMilli,
    required this.isProductActive,
    required this.addedOrder,
    required this.updatedAtEpochMs,
    this.isProductMissing = false,
    this.barcode,
    this.sku,
    this.imageUrl,
  });

  final String shopId;
  final String cashierId;
  final String deviceId;
  final String productId;
  final String productName;
  final UnitType unitType;
  final int quantityMilli;

  /// Exact integer-cent unit price captured when the item entered the cart
  /// (or when the cashier explicitly confirmed a price change).
  final int snapshotUnitPriceCents;

  /// Live `products.selling_price_cents` read fresh from SQLite.
  final int currentUnitPriceCents;

  final int currentStockMilli;
  final bool isProductActive;
  final bool isProductMissing;
  final int addedOrder;
  final int updatedAtEpochMs;
  final String? barcode;
  final String? sku;
  final String? imageUrl;

  CartItemAvailability get availability {
    if (isProductMissing) {
      return CartItemAvailability.productMissing;
    }
    if (!isProductActive) {
      return CartItemAvailability.productInactive;
    }
    return CartItemAvailability.available;
  }

  bool get isUnavailable => availability != CartItemAvailability.available;

  /// Effective live available stock in integer milli-units, floored at 0.
  int get availableStockMilli => currentStockMilli < 0 ? 0 : currentStockMilli;

  /// True when an active, existing product's requested cart quantity exceeds
  /// currently available stock. Never silently mutates the requested quantity.
  bool get hasInsufficientStock =>
      !isUnavailable && quantityMilli > availableStockMilli;

  /// Stock shortfall in integer milli-units (`0` when sufficient or unavailable).
  int get stockShortfallMilli =>
      hasInsufficientStock ? quantityMilli - availableStockMilli : 0;

  /// True when the live catalog price differs from the confirmed cart snapshot price.
  bool get hasPriceChanged => currentUnitPriceCents != snapshotUnitPriceCents;

  /// Deterministic line total using the confirmed snapshot price (never silently changes).
  int get lineTotalCents =>
      LkrMoney.lineTotalCents(snapshotUnitPriceCents, quantityMilli);

  /// Projected line total if the cashier confirms the updated catalog price.
  int get currentCatalogLineTotalCents =>
      LkrMoney.lineTotalCents(currentUnitPriceCents, quantityMilli);

  /// Default step increment/decrement in milli-units:
  /// `1000` (1 whole unit) for discrete items, `250` (0.25 kg / L) or `1000`?
  /// For rush-hour grocery billing, `+1` / `-1` whole unit (`1000` milli-units)
  /// is standard for tap buttons, while Set Exact Quantity accepts any fractional value
  /// (`0.25`, `0.5`, `0.75`, `1.25`) when `unitType.allowsDecimal` is true.
  int get defaultStepMilli => LkrMoney.milliUnitsPerWhole;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CartItemModel &&
            shopId == other.shopId &&
            cashierId == other.cashierId &&
            deviceId == other.deviceId &&
            productId == other.productId &&
            productName == other.productName &&
            unitType == other.unitType &&
            quantityMilli == other.quantityMilli &&
            snapshotUnitPriceCents == other.snapshotUnitPriceCents &&
            currentUnitPriceCents == other.currentUnitPriceCents &&
            currentStockMilli == other.currentStockMilli &&
            isProductActive == other.isProductActive &&
            isProductMissing == other.isProductMissing &&
            addedOrder == other.addedOrder &&
            updatedAtEpochMs == other.updatedAtEpochMs &&
            barcode == other.barcode &&
            sku == other.sku;
  }

  @override
  int get hashCode => Object.hash(
        shopId,
        cashierId,
        deviceId,
        productId,
        productName,
        unitType,
        quantityMilli,
        snapshotUnitPriceCents,
        currentUnitPriceCents,
        currentStockMilli,
        isProductActive,
        isProductMissing,
        addedOrder,
        updatedAtEpochMs,
        barcode,
        sku,
      );
}

/// Immutable aggregate summary of an active persistent shopping cart.
@immutable
class CartSummary {
  const CartSummary({
    required this.items,
    required this.subtotalCents,
    required this.totalQuantityMilli,
    required this.unavailableCount,
    required this.priceChangedCount,
    this.insufficientStockCount = 0,
    this.hasOverflowError = false,
  });

  static const CartSummary empty = CartSummary(
    items: <CartItemModel>[],
    subtotalCents: 0,
    totalQuantityMilli: 0,
    unavailableCount: 0,
    priceChangedCount: 0,
    insufficientStockCount: 0,
  );

  final List<CartItemModel> items;
  final int subtotalCents;
  final int totalQuantityMilli;
  final int unavailableCount;
  final int priceChangedCount;
  final int insufficientStockCount;
  final bool hasOverflowError;

  int get itemCount => items.length;

  bool get isEmpty => items.isEmpty;

  bool get isNotEmpty => items.isNotEmpty;

  bool get hasUnavailableItems => unavailableCount > 0;

  bool get hasInsufficientStockItems => insufficientStockCount > 0;

  bool get hasPendingPriceChanges => priceChangedCount > 0;

  List<CartItemModel> get insufficientStockItems =>
      items.where((item) => item.hasInsufficientStock).toList(growable: false);

  /// True only when the cart has items, zero unavailable items, zero
  /// insufficient-stock items, zero unconfirmed price changes, and zero
  /// numeric overflow errors.
  bool get isReadyForCheckout =>
      items.isNotEmpty &&
      !hasUnavailableItems &&
      !hasInsufficientStockItems &&
      !hasPendingPriceChanges &&
      !hasOverflowError;

  /// Computes deterministic totals strictly using exact 64-bit integer arithmetic.
  factory CartSummary.fromItems(List<CartItemModel> items) {
    if (items.isEmpty) {
      return empty;
    }
    var subtotal = 0;
    var totalQtyMilli = 0;
    var unavailable = 0;
    var insufficientStock = 0;
    var priceChanged = 0;
    var overflow = false;

    for (final item in items) {
      if (item.isUnavailable) {
        unavailable++;
      } else if (item.hasInsufficientStock) {
        insufficientStock++;
      }
      if (!item.isUnavailable && item.hasPriceChanged) {
        priceChanged++;
      }
      try {
        final lineTotal = item.lineTotalCents;
        subtotal = LkrMoney.safeAddCents(subtotal, lineTotal);
        totalQtyMilli =
            LkrMoney.safeAddCents(totalQtyMilli, item.quantityMilli);
      } on MoneyOverflowException {
        overflow = true;
      }
    }

    return CartSummary(
      items: List<CartItemModel>.unmodifiable(items),
      subtotalCents: subtotal,
      totalQuantityMilli: totalQtyMilli,
      unavailableCount: unavailable,
      priceChangedCount: priceChanged,
      insufficientStockCount: insufficientStock,
      hasOverflowError: overflow,
    );
  }
}

enum CartErrorCode {
  productNotFound,
  productInactive,
  itemNotInCart,
  quantityMustBePositive,
  quantityExceedsLimit,
  decimalNotAllowedForUnit,
  numericOverflow,
  storageError,
}

abstract final class CartValidator {
  /// Maximum single-line quantity: 999,999.000 units (`999,999,000` milli-units).
  static const int maxQuantityMilli = 999999000;

  /// Validates a cart quantity against positive bounds, max numeric limit,
  /// unit decimal policy, and 64-bit line-total overflow safety.
  static CartErrorCode? validateQuantity({
    required int quantityMilli,
    required UnitType unitType,
    required int unitPriceCents,
  }) {
    if (quantityMilli <= 0) {
      return CartErrorCode.quantityMustBePositive;
    }
    if (quantityMilli > maxQuantityMilli) {
      return CartErrorCode.quantityExceedsLimit;
    }
    if (!unitType.allowsDecimal && quantityMilli % 1000 != 0) {
      return CartErrorCode.decimalNotAllowedForUnit;
    }
    try {
      LkrMoney.lineTotalCents(unitPriceCents, quantityMilli);
    } on MoneyOverflowException {
      return CartErrorCode.numericOverflow;
    } on ArgumentError {
      return CartErrorCode.quantityMustBePositive;
    }
    return null;
  }
}
