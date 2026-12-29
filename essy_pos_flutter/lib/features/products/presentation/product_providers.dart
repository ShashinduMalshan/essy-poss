import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/data/sample_catalog_seeder.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/domain/product_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return DriftProductRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

final sampleCatalogSeederProvider = Provider<SampleCatalogSeeder>((ref) {
  return SampleCatalogSeeder(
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

/// Watches the bounded, indexed list of products strictly for the live
/// verified [authenticatedSessionContextProvider] shop.
final filteredProductsProvider = StreamProvider<List<ProductModel>>((ref) {
  final shopId = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.shopId),
  );
  if (shopId == null) {
    return const Stream<List<ProductModel>>.empty();
  }
  final filter = ref.watch(productFilterControllerProvider);
  return ref
      .watch(productRepositoryProvider)
      .watchProducts(shopId: shopId, filter: filter);
});

/// Watches a single product by ID strictly scoped to the verified session shop.
final productDetailProvider =
    StreamProvider.family<ProductModel?, String>((ref, productId) {
  final shopId = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.shopId),
  );
  if (shopId == null) {
    return const Stream<ProductModel?>.empty();
  }
  return ref
      .watch(productRepositoryProvider)
      .watchProductById(shopId: shopId, productId: productId);
});

/// Immutable family key for [sellCatalogProductsProvider] so widget rebuilds
/// (cart updates, pointer activity) reuse the exact same Drift SQLite stream
/// whenever `(shopId, query, categoryId)` has not changed.
@immutable
class SellCatalogQuery {
  const SellCatalogQuery({
    required this.shopId,
    this.query = '',
    this.categoryId,
  });

  final String shopId;
  final String query;
  final String? categoryId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SellCatalogQuery &&
            shopId == other.shopId &&
            query == other.query &&
            categoryId == other.categoryId;
  }

  @override
  int get hashCode => Object.hash(shopId, query, categoryId);
}

/// Auto-disposing, keyed Sell catalog stream strictly isolated to the live
/// authenticated session's shop ID.
///
/// Reuses the underlying Drift stream when `(shopId, query, categoryId)` is
/// unchanged (preventing mid-tap unmounts and loading flashes during cart
/// updates) and automatically disposes obsolete streams when search, category,
/// or shop changes.
final sellCatalogProductsProvider = StreamProvider.autoDispose
    .family<List<ProductModel>, SellCatalogQuery>((ref, params) {
  final authenticatedShopId = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.shopId),
  );
  if (authenticatedShopId == null || authenticatedShopId != params.shopId) {
    return const Stream<List<ProductModel>>.empty();
  }
  return ref.watch(productRepositoryProvider).watchProducts(
        shopId: authenticatedShopId,
        filter: ProductSearchFilter(
          query: params.query,
          categoryId: params.categoryId,
          statusFilter: ProductStatusFilter.activeOnly,
          limit: 80,
        ),
      );
});
