import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';

abstract interface class CheckoutRepository {
  /// Returns the persisted active `client_transaction_id` for [context],
  /// creating and persisting a new UUID only if no valid session exists.
  Future<PosResult<String>> getOrCreateCheckoutSession({
    required AuthenticatedCheckoutContext context,
  });

  /// Inspects any persisted checkout session for [context] and recovers an
  /// already-committed [SaleReceipt] if the sale committed before an app crash
  /// or interruption. Never creates a new sale.
  ///
  /// Returns `null` when no committed sale exists for the persisted session
  /// (leaving an unfinished session intact for safe idempotent retry).
  Future<CheckoutResult?> recoverCommittedCheckout({
    required AuthenticatedCheckoutContext context,
  });

  /// Clears the persisted checkout session for [context] only after the
  /// checkout lifecycle has been safely resolved.
  Future<void> clearCheckoutSession({
    required AuthenticatedCheckoutContext context,
    String? expectedClientTransactionId,
  });

  /// Executes an atomic offline cash checkout inside one SQLite transaction with
  /// two-layer duplicate protection (in-memory serialization + `client_transaction_id`).
  Future<PosResult<CheckoutResult>> completeCashSale({
    required AuthenticatedCheckoutContext context,
    required CheckoutRequest request,
  });

  /// Loads an immutable [SaleReceipt] by [saleId] scoped strictly to [shopId].
  /// Always enforces `RolePermissionPolicy` for [requestingUserId]:
  /// `CASHIER` can only read their own sales; `MANAGER`/`OWNER` can read all shop sales.
  Future<SaleReceipt?> getReceiptBySaleId({
    required String shopId,
    required String saleId,
    required String requestingUserId,
  });

  /// Loads an immutable [SaleReceipt] by [clientTransactionId] scoped strictly to [shopId].
  /// Enforces the exact same `RolePermissionPolicy` visibility rules for [requestingUserId].
  Future<SaleReceipt?> getReceiptByClientTransactionId({
    required String shopId,
    required String clientTransactionId,
    required String requestingUserId,
  });

  /// Streams recent completed receipts for [shopId] (newest first, bounded by [limit]/[offset]).
  /// Enforces `RolePermissionPolicy` in SQL before `LIMIT`/`OFFSET` so `CASHIER`
  /// receives only their own sales without pagination truncation.
  Stream<List<SaleReceipt>> watchRecentReceipts({
    required String shopId,
    required String requestingUserId,
    int limit = 50,
    int offset = 0,
  });
}
