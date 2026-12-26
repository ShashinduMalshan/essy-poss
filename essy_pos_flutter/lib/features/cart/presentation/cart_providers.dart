import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return DriftCartRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

/// Resolves the active shop + cashier + device cart scope strictly from the
/// live verified [authenticatedSessionContextProvider].
final activeCartScopeProvider = Provider<CartScope?>((ref) {
  final session = ref.watch(authenticatedSessionContextProvider);
  if (session == null) {
    return null;
  }
  return CartScope(
    shopId: session.shopId,
    cashierId: session.userId,
    deviceId: session.deviceId,
  );
});

/// Reactively streams the persistent cart for the active shop, cashier, and device.
final activeCartProvider = StreamProvider<CartSummary>((ref) {
  final scope = ref.watch(activeCartScopeProvider);
  if (scope == null) {
    return const Stream<CartSummary>.empty();
  }
  return ref.watch(cartRepositoryProvider).watchCart(scope);
});

/// Stateless Riverpod controller dispatching validated persistent cart mutations.
class CartController {
  const CartController({
    required CartRepository repository,
    required CartScope? scope,
  })  : _repository = repository,
        _scope = scope;

  final CartRepository _repository;
  final CartScope? _scope;

  Future<PosResult<CartSummary>> addProduct(
    String productId, {
    int quantityMilli = 1000,
  }) {
    final scope = _scope;
    if (scope == null) {
      return Future<PosResult<CartSummary>>.value(
        const PosError('Local shop database is still initializing.'),
      );
    }
    return _repository.addProduct(
      scope: scope,
      productId: productId,
      quantityMilli: quantityMilli,
    );
  }

  Future<PosResult<CartSummary>> increaseQuantity(
    String productId, {
    int deltaMilli = 1000,
  }) {
    final scope = _scope;
    if (scope == null) {
      return Future<PosResult<CartSummary>>.value(
        const PosError('Local shop database is still initializing.'),
      );
    }
    return _repository.increaseQuantity(
      scope: scope,
      productId: productId,
      deltaMilli: deltaMilli,
    );
  }

  Future<PosResult<CartSummary>> decreaseQuantity(
    String productId, {
    int deltaMilli = 1000,
  }) {
    final scope = _scope;
    if (scope == null) {
      return Future<PosResult<CartSummary>>.value(
        const PosError('Local shop database is still initializing.'),
      );
    }
    return _repository.decreaseQuantity(
      scope: scope,
      productId: productId,
      deltaMilli: deltaMilli,
    );
  }

  Future<PosResult<CartSummary>> setExactQuantity(
    String productId, {
    required int quantityMilli,
  }) {
    final scope = _scope;
    if (scope == null) {
      return Future<PosResult<CartSummary>>.value(
        const PosError('Local shop database is still initializing.'),
      );
    }
    return _repository.setExactQuantity(
      scope: scope,
      productId: productId,
      quantityMilli: quantityMilli,
    );
  }

  Future<PosResult<CartSummary>> confirmPriceChange(String productId) {
    final scope = _scope;
    if (scope == null) {
      return Future<PosResult<CartSummary>>.value(
        const PosError('Local shop database is still initializing.'),
      );
    }
    return _repository.confirmPriceChange(
      scope: scope,
      productId: productId,
    );
  }

  Future<PosResult<CartSummary>> removeItem(String productId) {
    final scope = _scope;
    if (scope == null) {
      return Future<PosResult<CartSummary>>.value(
        const PosError('Local shop database is still initializing.'),
      );
    }
    return _repository.removeItem(
      scope: scope,
      productId: productId,
    );
  }

  Future<PosResult<CartSummary>> clearCart() {
    final scope = _scope;
    if (scope == null) {
      return Future<PosResult<CartSummary>>.value(
        const PosError('Local shop database is still initializing.'),
      );
    }
    return _repository.clearCart(scope);
  }
}

final cartControllerProvider = Provider<CartController>((ref) {
  return CartController(
    repository: ref.watch(cartRepositoryProvider),
    scope: ref.watch(activeCartScopeProvider),
  );
});
