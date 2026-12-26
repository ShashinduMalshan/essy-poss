import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';

abstract interface class ProductRepository {
  /// Reactive bounded list of products matching [filter] for [shopId].
  Stream<List<ProductModel>> watchProducts({
    required String shopId,
    required ProductSearchFilter filter,
  });

  /// One-shot bounded search using dedicated indexed SQLite query paths.
  Future<List<ProductModel>> searchProducts({
    required String shopId,
    required ProductSearchFilter filter,
  });

  /// Exact B-Tree lookup on `idx_products_shop_barcode (shop_id, barcode)`.
  Future<ProductModel?> findByExactBarcode({
    required String shopId,
    required String barcode,
    bool includeInactive = false,
  });

  /// Prefix B-Tree range scan on `idx_products_shop_barcode`.
  Future<List<ProductModel>> findByBarcodePrefix({
    required String shopId,
    required String prefix,
    ProductStatusFilter statusFilter = ProductStatusFilter.activeOnly,
    String? categoryId,
    int limit = ProductSearchFilter.defaultPageSize,
    int offset = 0,
  });

  /// Prefix/exact B-Tree range scan on `idx_products_shop_sku (shop_id, sku)`.
  Future<List<ProductModel>> findBySku({
    required String shopId,
    required String skuQuery,
    ProductStatusFilter statusFilter = ProductStatusFilter.activeOnly,
    String? categoryId,
    int limit = ProductSearchFilter.defaultPageSize,
    int offset = 0,
  });

  /// Indexed name search scoped by `shop_id` (and `is_active` / `category_id`).
  Future<List<ProductModel>> findByName({
    required String shopId,
    required String nameQuery,
    ProductStatusFilter statusFilter = ProductStatusFilter.activeOnly,
    String? categoryId,
    int limit = ProductSearchFilter.defaultPageSize,
    int offset = 0,
  });

  Future<ProductModel?> getProductById({
    required String shopId,
    required String productId,
  });

  Stream<ProductModel?> watchProductById({
    required String shopId,
    required String productId,
  });

  Future<PosResult<ProductModel>> createProduct(CreateProductInput input);

  Future<PosResult<ProductModel>> updateProduct(UpdateProductInput input);

  Future<PosResult<ProductModel>> setProductActiveStatus({
    required String shopId,
    required String deviceId,
    required String userId,
    required String productId,
    required bool isActive,
  });
}
