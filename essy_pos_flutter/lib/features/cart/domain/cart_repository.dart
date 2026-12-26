import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';

/// Repository contract for the crash-resilient, offline-first persistent cart.
///
/// Scoped strictly by [CartScope] (`shopId`, `cashierId`, `deviceId`) and
/// backed by SQLite `cart_draft_items` joined live against `products`.
abstract interface class CartRepository {
  /// Reactively observes the live cart for [scope], always joining `products`
  /// so availability (`is_active`) and price changes are never stale.
  Stream<CartSummary> watchCart(CartScope scope);

  /// Loads and revalidates the cart directly against live SQLite `products`.
  Future<CartSummary> getCart(CartScope scope);

  /// Adds [quantityMilli] (default `1000` = `1` whole unit) of [productId] to the cart.
  /// If the product is already in the cart, increases its quantity safely without creating duplicates.
  Future<PosResult<CartSummary>> addProduct({
    required CartScope scope,
    required String productId,
    int quantityMilli = 1000,
  });

  /// Increases an existing cart item's quantity by [deltaMilli] (default `1000`).
  Future<PosResult<CartSummary>> increaseQuantity({
    required CartScope scope,
    required String productId,
    int deltaMilli = 1000,
  });

  /// Decreases an existing cart item's quantity by [deltaMilli] (default `1000`).
  /// Removes the item cleanly if the resulting quantity would be `<= 0`.
  Future<PosResult<CartSummary>> decreaseQuantity({
    required CartScope scope,
    required String productId,
    int deltaMilli = 1000,
  });

  /// Sets an exact positive quantity in milli-units for an existing cart item.
  Future<PosResult<CartSummary>> setExactQuantity({
    required CartScope scope,
    required String productId,
    required int quantityMilli,
  });

  /// Explicitly confirms a detected catalog price change for [productId],
  /// updating its stored snapshot price to the live catalog selling price.
  Future<PosResult<CartSummary>> confirmPriceChange({
    required CartScope scope,
    required String productId,
  });

  /// Removes a single item (available or unavailable) from the cart.
  Future<PosResult<CartSummary>> removeItem({
    required CartScope scope,
    required String productId,
  });

  /// Clears all items in [scope]'s cart inside a transaction.
  Future<PosResult<CartSummary>> clearCart(CartScope scope);
}
