import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/domain/product_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return DriftProductRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

class ProductFilterController extends Notifier<ProductSearchFilter> {
  @override
  ProductSearchFilter build() => const ProductSearchFilter();

  void setQuery(String query) {
    state = state.copyWith(
      query: query,
      limit: ProductSearchFilter.defaultPageSize,
      offset: 0,
    );
  }

  void setSearchMode(ProductSearchMode mode) {
    state = state.copyWith(
      searchMode: mode,
      limit: ProductSearchFilter.defaultPageSize,
      offset: 0,
    );
  }

  void setCategoryId(String? categoryId) {
    state = state.copyWith(
      categoryId: categoryId,
      clearCategoryId: categoryId == null,
      limit: ProductSearchFilter.defaultPageSize,
      offset: 0,
    );
  }

  void setStatusFilter(ProductStatusFilter statusFilter) {
    state = state.copyWith(
      statusFilter: statusFilter,
      limit: ProductSearchFilter.defaultPageSize,
      offset: 0,
    );
  }

  void loadNextPage() {
    final nextLimit = (state.limit + ProductSearchFilter.defaultPageSize)
        .clamp(ProductSearchFilter.defaultPageSize, 250);
    state = state.copyWith(limit: nextLimit);
  }

  void resetFilters() {
    state = const ProductSearchFilter();
  }
}

final productFilterControllerProvider =
    NotifierProvider<ProductFilterController, ProductSearchFilter>(
  ProductFilterController.new,
);

/// Watches the bounded, indexed list of products for the active shop & filter.
final filteredProductsProvider = StreamProvider<List<ProductModel>>((ref) {
  final bootstrap = ref.watch(shopFoundationBootstrapProvider);
  final shopId = bootstrap.valueOrNull?.shopId;
  if (shopId == null) {
    return const Stream<List<ProductModel>>.empty();
  }
  final filter = ref.watch(productFilterControllerProvider);
  return ref
      .watch(productRepositoryProvider)
      .watchProducts(shopId: shopId, filter: filter);
});

/// Watches a single product by ID scoped to the active local shop.
final productDetailProvider =
    StreamProvider.family<ProductModel?, String>((ref, productId) {
  final bootstrap = ref.watch(shopFoundationBootstrapProvider);
  final shopId = bootstrap.valueOrNull?.shopId;
  if (shopId == null) {
    return const Stream<ProductModel?>.empty();
  }
  return ref
      .watch(productRepositoryProvider)
      .watchProductById(shopId: shopId, productId: productId);
});
