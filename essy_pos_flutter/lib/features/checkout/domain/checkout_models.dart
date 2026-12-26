import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:flutter/foundation.dart';

/// Authenticated application session context used to scope and authorize checkout.
///
/// Resolved from authenticated application state and revalidated inside the
/// SQLite checkout transaction against `shops`, `devices`, `users`, and `shop_members`.
@immutable
class AuthenticatedCheckoutContext {
  const AuthenticatedCheckoutContext({
    required this.shopId,
    required this.deviceId,
    required this.cashierId,
  });

  final String shopId;
  final String deviceId;
  final String cashierId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthenticatedCheckoutContext &&
            shopId == other.shopId &&
            deviceId == other.deviceId &&
            cashierId == other.cashierId;
  }

  @override
  int get hashCode => Object.hash(shopId, deviceId, cashierId);
}

/// Immutable request to complete an offline cash sale.
///
/// [clientTransactionId] MUST remain stable across retries of the same checkout attempt
/// so the database `UNIQUE(client_transaction_id)` constraint guarantees idempotency.
@immutable
class CheckoutRequest {
  const CheckoutRequest({
    required this.clientTransactionId,
    required this.cashReceivedCents,
    this.discountCents = 0,
  });

  final String clientTransactionId;
  final int cashReceivedCents;
  final int discountCents;
}

enum CheckoutValidationErrorCode {
  invalidClientTransactionId,
  shopNotFound,
  deviceNotFound,
  cashierNotAuthenticated,
  cashierUnauthorized,
  emptyCart,
  missingProduct,
  inactiveProduct,
  priceChanged,
  invalidQuantity,
  insufficientStock,
  invalidDiscount,
  cashReceivedMustBePositive,
  insufficientCash,
  numericOverflow,
  storageError,
}

@immutable
class CheckoutValidationResult {
  const CheckoutValidationResult.valid()
      : isValid = true,
        errorCode = null,
        message = null;

  const CheckoutValidationResult.invalid({
    required this.errorCode,
    required this.message,
  }) : isValid = false;

  final bool isValid;
  final CheckoutValidationErrorCode? errorCode;
  final String? message;
}

/// Immutable receipt line item backed strictly by saved `sale_items` snapshots.
@immutable
class ReceiptLineItem {
  const ReceiptLineItem({
    required this.saleItemId,
    required this.productId,
    required this.productNameSnapshot,
    required this.unitTypeSnapshot,
    required this.unitPriceCentsSnapshot,
    required this.unitCostCentsSnapshot,
    required this.quantityMilli,
    required this.lineDiscountCents,
    required this.lineTotalCents,
  });

  final String saleItemId;
  final String productId;
  final String productNameSnapshot;
  final UnitType unitTypeSnapshot;
  final int unitPriceCentsSnapshot;
  final int? unitCostCentsSnapshot;
  final int quantityMilli;
  final int lineDiscountCents;
  final int lineTotalCents;
}

/// Immutable completed sale receipt built solely from persisted `sales` and `sale_items` snapshots.
@immutable
class SaleReceipt {
  const SaleReceipt({
    required this.saleId,
    required this.shopId,
    required this.shopName,
    required this.saleNumber,
    required this.clientTransactionId,
    required this.cashierId,
    required this.cashierName,
    required this.createdAtEpochMs,
    required this.subtotalCents,
    required this.discountCents,
    required this.totalCents,
    required this.cashReceivedCents,
    required this.changeGivenCents,
    required this.paymentMethod,
    required this.syncStatus,
    required this.items,
  });

  final String saleId;
  final String shopId;
  final String shopName;
  final String saleNumber;
  final String clientTransactionId;
  final String cashierId;
  final String cashierName;
  final int createdAtEpochMs;
  final int subtotalCents;
  final int discountCents;
  final int totalCents;
  final int cashReceivedCents;
  final int changeGivenCents;
  final PaymentMethod paymentMethod;
  final SyncStatus syncStatus;
  final List<ReceiptLineItem> items;

  int get itemCount => items.length;
}

@immutable
class CheckoutResult {
  const CheckoutResult({
    required this.receipt,
    this.wasIdempotentReplay = false,
  });

  final SaleReceipt receipt;
  final bool wasIdempotentReplay;
}
