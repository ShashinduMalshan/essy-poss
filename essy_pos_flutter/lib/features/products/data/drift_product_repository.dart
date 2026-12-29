import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/data/drift_auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/domain/product_repository.dart';
import 'package:uuid/uuid.dart';

/// Drift/SQLite implementation of [ProductRepository].
///
/// Uses separate, single-purpose indexed SQLite queries (never broad `OR`
/// across barcode, SKU, and name) so `idx_products_shop_barcode`,
/// `idx_products_shop_sku`, `idx_products_shop_active_name`, and
/// `idx_products_shop_category` stay active across 5,000+ product catalogs.
class DriftProductRepository implements ProductRepository {
  DriftProductRepository({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Uuid? uuid,
  })  : _db = database,
        _timeProvider = timeProvider,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final Uuid _uuid;

  static const String _selectWithCategorySql = '''
    SELECT
      p.id,
      p.shop_id,
      p.category_id,
      c.name AS category_name,
      c.is_active AS category_is_active,
      p.name,
      p.name_search_key,
      p.sku,
      p.barcode,
      p.image_url,
      p.selling_price_cents,
      p.cost_price_cents,
      p.current_stock_milli,
      p.min_stock_milli,
      p.unit_type,
      p.sales_count,
      p.last_sold_at_epoch_ms,
      p.is_active,
      p.created_at_epoch_ms,
      p.updated_at_epoch_ms
    FROM products p
    LEFT JOIN categories c ON c.id = p.category_id AND c.shop_id = p.shop_id
  ''';

  ProductModel _mapRow(QueryRow row) {
    final categoryActiveInt = row.readNullable<int>('category_is_active');
    return ProductModel(
      id: row.read<String>('id'),
      shopId: row.read<String>('shop_id'),
      categoryId: row.readNullable<String>('category_id'),
      categoryName: row.readNullable<String>('category_name'),
      categoryIsActive:
          categoryActiveInt == null ? null : categoryActiveInt == 1,
      name: row.read<String>('name'),
      nameSearchKey: row.read<String>('name_search_key'),
      sku: row.readNullable<String>('sku'),
      barcode: row.readNullable<String>('barcode'),
      imageUrl: row.readNullable<String>('image_url'),
      sellingPriceCents: row.read<int>('selling_price_cents'),
      costPriceCents: row.readNullable<int>('cost_price_cents'),
      currentStockMilli: row.read<int>('current_stock_milli'),
      minStockMilli: row.read<int>('min_stock_milli'),
      unitType: UnitType.fromWire(row.read<String>('unit_type')),
      salesCount: row.read<int>('sales_count'),
      lastSoldAtEpochMs: row.readNullable<int>('last_sold_at_epoch_ms'),
      isActive: row.read<bool>('is_active'),
      createdAtEpochMs: row.read<int>('created_at_epoch_ms'),
      updatedAtEpochMs: row.read<int>('updated_at_epoch_ms'),
    );
  }

  /// Resolves the exact single indexed SQLite query path for [filter].
  Selectable<ProductModel> _buildFilteredSelectable({
    required String shopId,
    required ProductSearchFilter filter,
  }) {
    final trimmed = filter.query.trim();
    final safeLimit = filter.limit.clamp(1, 250);
    final safeOffset = filter.offset < 0 ? 0 : filter.offset;

    if (trimmed.isEmpty) {
      return _buildBrowseQuery(
        shopId: shopId,
        statusFilter: filter.statusFilter,
        categoryId: filter.categoryId,
        limit: safeLimit,
        offset: safeOffset,
      );
    }

    final resolvedMode = _resolveEffectiveMode(trimmed, filter.searchMode);
    return switch (resolvedMode) {
      ProductSearchMode.barcodeExact => _buildBarcodeExactQuery(
          shopId: shopId,
          barcode: trimmed,
          statusFilter: filter.statusFilter,
          categoryId: filter.categoryId,
        ),
      ProductSearchMode.barcodePrefix => _buildBarcodePrefixQuery(
          shopId: shopId,
          prefix: trimmed,
          statusFilter: filter.statusFilter,
          categoryId: filter.categoryId,
          limit: safeLimit,
          offset: safeOffset,
        ),
      ProductSearchMode.sku => _buildSkuPrefixQuery(
          shopId: shopId,
          skuPrefix: trimmed.toUpperCase(),
          statusFilter: filter.statusFilter,
          categoryId: filter.categoryId,
          limit: safeLimit,
          offset: safeOffset,
        ),
      ProductSearchMode.name || ProductSearchMode.auto => _buildNameSearchQuery(
          shopId: shopId,
          nameQuery: trimmed,
          statusFilter: filter.statusFilter,
          categoryId: filter.categoryId,
          limit: safeLimit,
          offset: safeOffset,
        ),
    };
  }

  static ProductSearchMode _resolveEffectiveMode(
    String trimmedQuery,
    ProductSearchMode requested,
  ) {
    if (requested != ProductSearchMode.auto) {
      return requested;
    }
    if (trimmedQuery.length >= 4 && _isAllAsciiDigits(trimmedQuery)) {
      return ProductSearchMode.barcodePrefix;
    }
    return ProductSearchMode.name;
  }

  static bool _isAllAsciiDigits(String value) {
    for (var i = 0; i < value.length; i++) {
      final code = value.codeUnitAt(i);
      if (code < 48 || code > 57) {
        return false;
      }
    }
    return value.isNotEmpty;
  }

  static String _statusClause(ProductStatusFilter statusFilter) {
    return switch (statusFilter) {
      ProductStatusFilter.activeOnly => 'AND p.is_active = 1',
      ProductStatusFilter.inactiveOnly => 'AND p.is_active = 0',
      ProductStatusFilter.all => '',
    };
  }

  static String _escapeLikeLiteral(String input) {
    return input
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }

  Selectable<ProductModel> _buildBrowseQuery({
    required String shopId,
    required ProductStatusFilter statusFilter,
    required String? categoryId,
    required int limit,
    required int offset,
  }) {
    final variables = <Variable<Object>>[Variable.withString(shopId)];
    final whereParts = <String>[
      'p.shop_id = ?1',
      _statusClause(statusFilter),
    ];

    if (categoryId != null) {
      variables.add(Variable.withString(categoryId));
      whereParts.add('AND p.category_id = ?${variables.length}');
    }

    variables.add(Variable.withInt(limit));
    final limitIdx = variables.length;
    variables.add(Variable.withInt(offset));
    final offsetIdx = variables.length;

    return _db
        .customSelect(
          '''
          $_selectWithCategorySql
          WHERE ${whereParts.where((s) => s.isNotEmpty).join(' ')}
          ORDER BY p.is_active DESC, p.name_search_key ASC
          LIMIT ?$limitIdx OFFSET ?$offsetIdx
          ''',
          variables: variables,
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapRow);
  }

  Selectable<ProductModel> _buildBarcodeExactQuery({
    required String shopId,
    required String barcode,
    required ProductStatusFilter statusFilter,
    required String? categoryId,
  }) {
    final variables = <Variable<Object>>[
      Variable.withString(shopId),
      Variable.withString(barcode),
    ];
    final whereParts = <String>[
      'p.shop_id = ?1',
      'AND p.barcode = ?2',
      _statusClause(statusFilter),
    ];

    if (categoryId != null) {
      variables.add(Variable.withString(categoryId));
      whereParts.add('AND p.category_id = ?${variables.length}');
    }

    return _db
        .customSelect(
          '''
          $_selectWithCategorySql
          WHERE ${whereParts.where((s) => s.isNotEmpty).join(' ')}
          LIMIT 1
          ''',
          variables: variables,
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapRow);
  }

  Selectable<ProductModel> _buildBarcodePrefixQuery({
    required String shopId,
    required String prefix,
    required ProductStatusFilter statusFilter,
    required String? categoryId,
    required int limit,
    required int offset,
  }) {
    final upperBound = '$prefix\uFFFF';
    final variables = <Variable<Object>>[
      Variable.withString(shopId),
      Variable.withString(prefix),
      Variable.withString(upperBound),
    ];
    final whereParts = <String>[
      'p.shop_id = ?1',
      'AND p.barcode >= ?2',
      'AND p.barcode < ?3',
      _statusClause(statusFilter),
    ];

    if (categoryId != null) {
      variables.add(Variable.withString(categoryId));
      whereParts.add('AND p.category_id = ?${variables.length}');
    }

    variables.add(Variable.withInt(limit));
    final limitIdx = variables.length;
    variables.add(Variable.withInt(offset));
    final offsetIdx = variables.length;

    return _db
        .customSelect(
          '''
          $_selectWithCategorySql
          WHERE ${whereParts.where((s) => s.isNotEmpty).join(' ')}
          ORDER BY
            CASE WHEN p.barcode = ?2 THEN 0 ELSE 1 END ASC,
            p.barcode ASC
          LIMIT ?$limitIdx OFFSET ?$offsetIdx
          ''',
          variables: variables,
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapRow);
  }

  Selectable<ProductModel> _buildSkuPrefixQuery({
    required String shopId,
    required String skuPrefix,
    required ProductStatusFilter statusFilter,
    required String? categoryId,
    required int limit,
    required int offset,
  }) {
    final upperBound = '$skuPrefix\uFFFF';
    final variables = <Variable<Object>>[
      Variable.withString(shopId),
      Variable.withString(skuPrefix),
      Variable.withString(upperBound),
    ];
    final whereParts = <String>[
      'p.shop_id = ?1',
      'AND p.sku >= ?2',
      'AND p.sku < ?3',
      _statusClause(statusFilter),
    ];

    if (categoryId != null) {
      variables.add(Variable.withString(categoryId));
      whereParts.add('AND p.category_id = ?${variables.length}');
    }

    variables.add(Variable.withInt(limit));
    final limitIdx = variables.length;
    variables.add(Variable.withInt(offset));
    final offsetIdx = variables.length;

    return _db
        .customSelect(
          '''
          $_selectWithCategorySql
          WHERE ${whereParts.where((s) => s.isNotEmpty).join(' ')}
          ORDER BY
            CASE WHEN p.sku = ?2 THEN 0 ELSE 1 END ASC,
            p.sku ASC
          LIMIT ?$limitIdx OFFSET ?$offsetIdx
          ''',
          variables: variables,
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapRow);
  }

  Selectable<ProductModel> _buildNameSearchQuery({
    required String shopId,
    required String nameQuery,
    required ProductStatusFilter statusFilter,
    required String? categoryId,
    required int limit,
    required int offset,
  }) {
    final lower = nameQuery.trim().toLowerCase();
    final escaped = _escapeLikeLiteral(lower);
    final substringPattern = '%$escaped%';
    final upperBound = '$lower\uFFFF';

    final variables = <Variable<Object>>[
      Variable.withString(shopId),
      Variable.withString(substringPattern),
      Variable.withString(lower),
      Variable.withString(upperBound),
    ];

    final whereParts = <String>[
      'p.shop_id = ?1',
      _statusClause(statusFilter),
      if (categoryId != null) '',
      r"AND p.name_search_key LIKE ?2 ESCAPE '\'",
    ];

    if (categoryId != null) {
      variables.add(Variable.withString(categoryId));
      whereParts[2] = 'AND p.category_id = ?${variables.length}';
    }

    variables.add(Variable.withInt(limit));
    final limitIdx = variables.length;
    variables.add(Variable.withInt(offset));
    final offsetIdx = variables.length;

    return _db
        .customSelect(
          '''
          $_selectWithCategorySql
          WHERE ${whereParts.where((s) => s.isNotEmpty).join(' ')}
          ORDER BY
            CASE WHEN p.name_search_key >= ?3 AND p.name_search_key < ?4 THEN 0 ELSE 1 END ASC,
            p.is_active DESC,
            p.name_search_key ASC
          LIMIT ?$limitIdx OFFSET ?$offsetIdx
          ''',
          variables: variables,
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapRow);
  }

  @override
  Stream<List<ProductModel>> watchProducts({
    required String shopId,
    required ProductSearchFilter filter,
  }) {
    return _buildFilteredSelectable(shopId: shopId, filter: filter).watch();
  }

  @override
  Future<List<ProductModel>> searchProducts({
    required String shopId,
    required ProductSearchFilter filter,
  }) {
    return _buildFilteredSelectable(shopId: shopId, filter: filter).get();
  }

  @override
  Future<ProductModel?> findByExactBarcode({
    required String shopId,
    required String barcode,
    bool includeInactive = false,
  }) {
    final normalized = ProductValidator.normalizeBarcode(barcode);
    if (normalized == null) {
      return Future<ProductModel?>.value(null);
    }
    return _buildBarcodeExactQuery(
      shopId: shopId,
      barcode: normalized,
      statusFilter: includeInactive
          ? ProductStatusFilter.all
          : ProductStatusFilter.activeOnly,
      categoryId: null,
    ).getSingleOrNull();
  }

  @override
  Future<List<ProductModel>> findByBarcodePrefix({
    required String shopId,
    required String prefix,
    ProductStatusFilter statusFilter = ProductStatusFilter.activeOnly,
    String? categoryId,
    int limit = ProductSearchFilter.defaultPageSize,
    int offset = 0,
  }) {
    final trimmed = prefix.trim();
    if (trimmed.isEmpty) {
      return Future<List<ProductModel>>.value(const <ProductModel>[]);
    }
    return _buildBarcodePrefixQuery(
      shopId: shopId,
      prefix: trimmed,
      statusFilter: statusFilter,
      categoryId: categoryId,
      limit: limit.clamp(1, 250),
      offset: offset < 0 ? 0 : offset,
    ).get();
  }

  @override
  Future<List<ProductModel>> findBySku({
    required String shopId,
    required String skuQuery,
    ProductStatusFilter statusFilter = ProductStatusFilter.activeOnly,
    String? categoryId,
    int limit = ProductSearchFilter.defaultPageSize,
    int offset = 0,
  }) {
    final normalized = ProductValidator.normalizeSku(skuQuery);
    if (normalized == null) {
      return Future<List<ProductModel>>.value(const <ProductModel>[]);
    }
    return _buildSkuPrefixQuery(
      shopId: shopId,
      skuPrefix: normalized,
      statusFilter: statusFilter,
      categoryId: categoryId,
      limit: limit.clamp(1, 250),
      offset: offset < 0 ? 0 : offset,
    ).get();
  }

  @override
  Future<List<ProductModel>> findByName({
    required String shopId,
    required String nameQuery,
    ProductStatusFilter statusFilter = ProductStatusFilter.activeOnly,
    String? categoryId,
    int limit = ProductSearchFilter.defaultPageSize,
    int offset = 0,
  }) {
    final trimmed = nameQuery.trim();
    if (trimmed.isEmpty) {
      return _buildBrowseQuery(
        shopId: shopId,
        statusFilter: statusFilter,
        categoryId: categoryId,
        limit: limit.clamp(1, 250),
        offset: offset < 0 ? 0 : offset,
      ).get();
    }
    return _buildNameSearchQuery(
      shopId: shopId,
      nameQuery: trimmed,
      statusFilter: statusFilter,
      categoryId: categoryId,
      limit: limit.clamp(1, 250),
      offset: offset < 0 ? 0 : offset,
    ).get();
  }

  Selectable<ProductModel> _buildByIdQuery({
    required String shopId,
    required String productId,
  }) {
    return _db.customSelect(
      '''
          $_selectWithCategorySql
          WHERE p.shop_id = ?1 AND p.id = ?2
          LIMIT 1
          ''',
      variables: [
        Variable.withString(shopId),
        Variable.withString(productId),
      ],
      readsFrom: {_db.products, _db.categories},
    ).map(_mapRow);
  }

  @override
  Future<ProductModel?> getProductById({
    required String shopId,
    required String productId,
  }) {
    return _buildByIdQuery(shopId: shopId, productId: productId)
        .getSingleOrNull();
  }

  @override
  Stream<ProductModel?> watchProductById({
    required String shopId,
    required String productId,
  }) {
    return _buildByIdQuery(shopId: shopId, productId: productId)
        .watchSingleOrNull();
  }

  @override
  Future<PosResult<ProductModel>> createProduct(
      CreateProductInput input) async {
    final validationError = ProductValidator.validateCreate(input);
    if (validationError != null) {
      return PosError(
        _errorMessage(validationError),
        code: validationError.name,
      );
    }

    final normalizedName = ProductValidator.normalizeName(input.name);
    final normalizedSku = ProductValidator.normalizeSku(input.sku);
    final normalizedBarcode = ProductValidator.normalizeBarcode(input.barcode);
    final now = _timeProvider.nowEpochMs();
    final productId = _uuid.v4();

    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: AuthActorContext(
            shopId: input.shopId,
            deviceId: input.deviceId,
            userId: input.userId,
          ),
          permission: PosPermission.manageProducts,
          nowEpochMs: _timeProvider.nowEpochMs(),
        );
        if (auth is PosError<UserRole>) {
          return PosError<ProductModel>(auth.message, code: auth.code);
        }

        if (input.categoryId != null) {
          final category = await (_db.select(_db.categories)
                ..where(
                  (t) =>
                      t.shopId.equals(input.shopId) &
                      t.id.equals(input.categoryId!),
                )
                ..limit(1))
              .getSingleOrNull();
          if (category == null) {
            return PosError(
              _errorMessage(ProductValidationErrorCode.categoryNotFound),
              code: ProductValidationErrorCode.categoryNotFound.name,
            );
          }
          if (!category.isActive) {
            return PosError(
              _errorMessage(ProductValidationErrorCode.categoryInactive),
              code: ProductValidationErrorCode.categoryInactive.name,
            );
          }
        }

        if (normalizedBarcode != null) {
          final dupBarcode = await _countByBarcode(
            shopId: input.shopId,
            barcode: normalizedBarcode,
          );
          if (dupBarcode > 0) {
            return PosError(
              'Barcode $normalizedBarcode is already assigned to another product.',
              code: ProductValidationErrorCode.duplicateBarcode.name,
            );
          }
        }

        if (normalizedSku != null) {
          final dupSku = await _countBySku(
            shopId: input.shopId,
            sku: normalizedSku,
          );
          if (dupSku > 0) {
            return PosError(
              'SKU $normalizedSku is already assigned to another product.',
              code: ProductValidationErrorCode.duplicateSku.name,
            );
          }
        }

        await _db.into(_db.products).insert(
              ProductsCompanion.insert(
                id: productId,
                shopId: input.shopId,
                categoryId: Value(input.categoryId),
                name: normalizedName,
                nameSearchKey: normalizedName.toLowerCase(),
                sku: Value(normalizedSku),
                barcode: Value(normalizedBarcode),
                imageUrl: Value(input.imageUrl?.trim().isEmpty == true
                    ? null
                    : input.imageUrl?.trim()),
                sellingPriceCents: input.sellingPriceCents,
                costPriceCents: Value(input.costPriceCents),
                currentStockMilli: input.openingStockMilli,
                minStockMilli: input.minStockMilli,
                unitType: Value(input.unitType),
                salesCount: const Value(0),
                lastSoldAtEpochMs: const Value(null),
                isActive: const Value(true),
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );

        if (input.openingStockMilli > 0) {
          await _db.into(_db.stockMovements).insert(
                StockMovementsCompanion.insert(
                  id: _uuid.v4(),
                  shopId: input.shopId,
                  productId: productId,
                  deviceId: input.deviceId,
                  userId: input.userId,
                  movementType: StockMovementType.OPENING_STOCK,
                  quantityDeltaMilli: input.openingStockMilli,
                  balanceAfterMilli: input.openingStockMilli,
                  referenceId: Value(productId),
                  note: const Value('Opening stock'),
                  businessTimestampEpochMs: Value(now),
                  syncStatus: const Value(SyncStatus.PENDING),
                  createdAtEpochMs: now,
                ),
              );
        }

        await _db.into(_db.syncEvents).insert(
              SyncEventsCompanion.insert(
                eventId: _uuid.v4(),
                shopId: input.shopId,
                deviceId: input.deviceId,
                entityType: SyncEntityType.PRODUCT,
                entityId: productId,
                operation: SyncOperation.CREATE,
                payloadJson: jsonEncode(<String, Object?>{
                  'productId': productId,
                  'name': normalizedName,
                  'sku': normalizedSku,
                  'barcode': normalizedBarcode,
                  'categoryId': input.categoryId,
                  'sellingPriceCents': input.sellingPriceCents,
                  'costPriceCents': input.costPriceCents,
                  'openingStockMilli': input.openingStockMilli,
                  'minStockMilli': input.minStockMilli,
                  'unitType': input.unitType.name,
                }),
                syncStatus: const Value(SyncStatus.PENDING),
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );

        final created = await getProductById(
          shopId: input.shopId,
          productId: productId,
        );
        return PosSuccess(created!);
      });
    } on Object {
      return const PosError(
        'Could not save product locally. Please check your inputs.',
        code: 'storage_error',
      );
    }
  }

  @override
  Future<PosResult<ProductModel>> updateProduct(
      UpdateProductInput input) async {
    final validationError = ProductValidator.validateUpdate(input);
    if (validationError != null) {
      return PosError(
        _errorMessage(validationError),
        code: validationError.name,
      );
    }

    final normalizedName = ProductValidator.normalizeName(input.name);
    final normalizedSku = ProductValidator.normalizeSku(input.sku);
    final normalizedBarcode = ProductValidator.normalizeBarcode(input.barcode);
    final now = _timeProvider.nowEpochMs();

    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: AuthActorContext(
            shopId: input.shopId,
            deviceId: input.deviceId,
            userId: input.userId,
          ),
          permission: PosPermission.manageProducts,
          nowEpochMs: _timeProvider.nowEpochMs(),
        );
        if (auth is PosError<UserRole>) {
          return PosError<ProductModel>(auth.message, code: auth.code);
        }

        final existing = await (_db.select(_db.products)
              ..where(
                (t) =>
                    t.shopId.equals(input.shopId) &
                    t.id.equals(input.productId),
              )
              ..limit(1))
            .getSingleOrNull();
        if (existing == null) {
          return PosError(
            _errorMessage(ProductValidationErrorCode.notFound),
            code: ProductValidationErrorCode.notFound.name,
          );
        }

        if (input.categoryId != null) {
          final category = await (_db.select(_db.categories)
                ..where(
                  (t) =>
                      t.shopId.equals(input.shopId) &
                      t.id.equals(input.categoryId!),
                )
                ..limit(1))
              .getSingleOrNull();
          if (category == null) {
            return PosError(
              _errorMessage(ProductValidationErrorCode.categoryNotFound),
              code: ProductValidationErrorCode.categoryNotFound.name,
            );
          }
          // Allow keeping an already-assigned inactive category on an existing product,
          // while preventing newly assigning a different inactive category.
          if (!category.isActive && existing.categoryId != input.categoryId) {
            return PosError(
              _errorMessage(ProductValidationErrorCode.categoryInactive),
              code: ProductValidationErrorCode.categoryInactive.name,
            );
          }
        }

        if (normalizedBarcode != null) {
          final dupBarcode = await _countByBarcode(
            shopId: input.shopId,
            barcode: normalizedBarcode,
            excludeId: input.productId,
          );
          if (dupBarcode > 0) {
            return PosError(
              'Barcode $normalizedBarcode is already assigned to another product.',
              code: ProductValidationErrorCode.duplicateBarcode.name,
            );
          }
        }

        if (normalizedSku != null) {
          final dupSku = await _countBySku(
            shopId: input.shopId,
            sku: normalizedSku,
            excludeId: input.productId,
          );
          if (dupSku > 0) {
            return PosError(
              'SKU $normalizedSku is already assigned to another product.',
              code: ProductValidationErrorCode.duplicateSku.name,
            );
          }
        }

        // Preserves current_stock_milli, sales_count, and historical sale_items snapshots.
        await (_db.update(_db.products)
              ..where(
                (t) =>
                    t.shopId.equals(input.shopId) &
                    t.id.equals(input.productId),
              ))
            .write(
          ProductsCompanion(
            categoryId: Value(input.categoryId),
            name: Value(normalizedName),
            nameSearchKey: Value(normalizedName.toLowerCase()),
            sku: Value(normalizedSku),
            barcode: Value(normalizedBarcode),
            sellingPriceCents: Value(input.sellingPriceCents),
            costPriceCents: Value(input.costPriceCents),
            minStockMilli: Value(input.minStockMilli),
            unitType: Value(input.unitType),
            updatedAtEpochMs: Value(now),
          ),
        );

        await _db.into(_db.syncEvents).insert(
              SyncEventsCompanion.insert(
                eventId: _uuid.v4(),
                shopId: input.shopId,
                deviceId: input.deviceId,
                entityType: SyncEntityType.PRODUCT,
                entityId: input.productId,
                operation: SyncOperation.UPDATE,
                payloadJson: jsonEncode(<String, Object?>{
                  'productId': input.productId,
                  'name': normalizedName,
                  'sku': normalizedSku,
                  'barcode': normalizedBarcode,
                  'categoryId': input.categoryId,
                  'sellingPriceCents': input.sellingPriceCents,
                  'costPriceCents': input.costPriceCents,
                  'minStockMilli': input.minStockMilli,
                  'unitType': input.unitType.name,
                }),
                syncStatus: const Value(SyncStatus.PENDING),
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );

        final updated = await getProductById(
          shopId: input.shopId,
          productId: input.productId,
        );
        return PosSuccess(updated!);
      });
    } on Object {
      return const PosError(
        'Could not update product locally.',
        code: 'storage_error',
      );
    }
  }

  @override
  Future<PosResult<ProductModel>> setProductActiveStatus({
    required String shopId,
    required String deviceId,
    required String userId,
    required String productId,
    required bool isActive,
  }) async {
    final now = _timeProvider.nowEpochMs();
    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: AuthActorContext(
            shopId: shopId,
            deviceId: deviceId,
            userId: userId,
          ),
          permission: PosPermission.manageProducts,
          nowEpochMs: _timeProvider.nowEpochMs(),
        );
        if (auth is PosError<UserRole>) {
          return PosError<ProductModel>(auth.message, code: auth.code);
        }

        final existing = await (_db.select(_db.products)
              ..where(
                (t) => t.shopId.equals(shopId) & t.id.equals(productId),
              )
              ..limit(1))
            .getSingleOrNull();
        if (existing == null) {
          return PosError(
            _errorMessage(ProductValidationErrorCode.notFound),
            code: ProductValidationErrorCode.notFound.name,
          );
        }

        // Never permanently delete products so historical sale_items and stock_movements stay intact.
        // Never silently delete cart_draft_items either: any active cart holding this product
        // preserves the row and flags it unavailable so the cashier is notified explicitly.
        await (_db.update(_db.products)
              ..where(
                (t) => t.shopId.equals(shopId) & t.id.equals(productId),
              ))
            .write(
          ProductsCompanion(
            isActive: Value(isActive),
            updatedAtEpochMs: Value(now),
          ),
        );

        await _db.into(_db.syncEvents).insert(
              SyncEventsCompanion.insert(
                eventId: _uuid.v4(),
                shopId: shopId,
                deviceId: deviceId,
                entityType: SyncEntityType.PRODUCT,
                entityId: productId,
                operation: SyncOperation.UPDATE,
                payloadJson: jsonEncode(<String, Object?>{
                  'productId': productId,
                  'isActive': isActive,
                }),
                syncStatus: const Value(SyncStatus.PENDING),
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );

        final updated = await getProductById(
          shopId: shopId,
          productId: productId,
        );
        return PosSuccess(updated!);
      });
    } on Object {
      return const PosError(
        'Could not update product status locally.',
        code: 'storage_error',
      );
    }
  }

  Future<int> _countByBarcode({
    required String shopId,
    required String barcode,
    String? excludeId,
  }) async {
    final excludeClause = excludeId == null ? '' : 'AND id != ?3';
    final variables = <Variable<Object>>[
      Variable.withString(shopId),
      Variable.withString(barcode),
      if (excludeId != null) Variable.withString(excludeId),
    ];
    final row = await _db.customSelect(
      'SELECT COUNT(*) AS cnt FROM products '
      'WHERE shop_id = ?1 AND barcode = ?2 $excludeClause',
      variables: variables,
      readsFrom: {_db.products},
    ).getSingle();
    return row.read<int>('cnt');
  }

  Future<int> _countBySku({
    required String shopId,
    required String sku,
    String? excludeId,
  }) async {
    final excludeClause = excludeId == null ? '' : 'AND id != ?3';
    final variables = <Variable<Object>>[
      Variable.withString(shopId),
      Variable.withString(sku),
      if (excludeId != null) Variable.withString(excludeId),
    ];
    final row = await _db.customSelect(
      'SELECT COUNT(*) AS cnt FROM products '
      'WHERE shop_id = ?1 AND sku = ?2 $excludeClause',
      variables: variables,
      readsFrom: {_db.products},
    ).getSingle();
    return row.read<int>('cnt');
  }

  static String _errorMessage(ProductValidationErrorCode code) {
    return switch (code) {
      ProductValidationErrorCode.nameRequired => 'Product name is required.',
      ProductValidationErrorCode.nameTooShort =>
        'Product name must be at least ${ProductValidator.minNameLength} characters.',
      ProductValidationErrorCode.nameTooLong =>
        'Product name must be at most ${ProductValidator.maxNameLength} characters.',
      ProductValidationErrorCode.invalidSkuFormat =>
        'SKU must be 2–32 characters using letters, numbers, hyphens, dots, or underscores.',
      ProductValidationErrorCode.invalidBarcodeFormat =>
        'Barcode must be 3–64 characters with no spaces.',
      ProductValidationErrorCode.sellingPriceInvalid =>
        'Selling price must be greater than Rs. 0.00.',
      ProductValidationErrorCode.costPriceNegative =>
        'Cost price cannot be negative.',
      ProductValidationErrorCode.openingStockNegative =>
        'Opening stock cannot be negative.',
      ProductValidationErrorCode.minStockNegative =>
        'Minimum stock alert level cannot be negative.',
      ProductValidationErrorCode.decimalNotAllowedForUnit =>
        'Whole numbers are required for this unit type.',
      ProductValidationErrorCode.duplicateBarcode =>
        'This barcode is already assigned to another product in this shop.',
      ProductValidationErrorCode.duplicateSku =>
        'This SKU is already assigned to another product in this shop.',
      ProductValidationErrorCode.categoryNotFound =>
        'Selected category does not exist in this shop.',
      ProductValidationErrorCode.categoryInactive =>
        'Selected category is inactive. Choose an active category or reactivate it first.',
      ProductValidationErrorCode.notFound => 'Product not found.',
    };
  }
}
