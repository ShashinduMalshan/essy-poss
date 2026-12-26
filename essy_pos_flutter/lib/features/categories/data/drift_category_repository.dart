import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/data/drift_auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_repository.dart';
import 'package:uuid/uuid.dart';

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Uuid? uuid,
  })  : _db = database,
        _timeProvider = timeProvider,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final Uuid _uuid;

  static const String _categorySelectSql = '''
    SELECT
      c.id,
      c.shop_id,
      c.name,
      c.sort_order,
      c.is_active,
      c.created_at_epoch_ms,
      c.updated_at_epoch_ms,
      (SELECT COUNT(*) FROM products p WHERE p.shop_id = c.shop_id AND p.category_id = c.id) AS product_count,
      (SELECT COUNT(*) FROM products p WHERE p.shop_id = c.shop_id AND p.category_id = c.id AND p.is_active = 1) AS active_product_count
    FROM categories c
  ''';

  CategoryModel _mapRow(QueryRow row) {
    return CategoryModel(
      id: row.read<String>('id'),
      shopId: row.read<String>('shop_id'),
      name: row.read<String>('name'),
      sortOrder: row.read<int>('sort_order'),
      isActive: row.read<bool>('is_active'),
      productCount: row.read<int>('product_count'),
      activeProductCount: row.read<int>('active_product_count'),
      createdAtEpochMs: row.read<int>('created_at_epoch_ms'),
      updatedAtEpochMs: row.read<int>('updated_at_epoch_ms'),
    );
  }

  Selectable<CategoryModel> _buildListQuery({
    required String shopId,
    required bool includeInactive,
  }) {
    final activeClause = includeInactive ? '' : 'AND c.is_active = 1';
    return _db
        .customSelect(
          '''
          $_categorySelectSql
          WHERE c.shop_id = ?1
            $activeClause
          ORDER BY c.is_active DESC, c.sort_order ASC, c.name ASC
          ''',
          variables: [Variable.withString(shopId)],
          readsFrom: {_db.categories, _db.products},
        )
        .map(_mapRow);
  }

  @override
  Stream<List<CategoryModel>> watchCategories({
    required String shopId,
    bool includeInactive = true,
  }) {
    return _buildListQuery(
      shopId: shopId,
      includeInactive: includeInactive,
    ).watch();
  }

  @override
  Future<List<CategoryModel>> listCategories({
    required String shopId,
    bool includeInactive = true,
  }) {
    return _buildListQuery(
      shopId: shopId,
      includeInactive: includeInactive,
    ).get();
  }

  @override
  Future<CategoryModel?> getCategoryById({
    required String shopId,
    required String categoryId,
  }) {
    return _db
        .customSelect(
          '''
          $_categorySelectSql
          WHERE c.shop_id = ?1 AND c.id = ?2
          LIMIT 1
          ''',
          variables: [
            Variable.withString(shopId),
            Variable.withString(categoryId),
          ],
          readsFrom: {_db.categories, _db.products},
        )
        .map(_mapRow)
        .getSingleOrNull();
  }

  @override
  Future<PosResult<CategoryModel>> createCategory({
    required String shopId,
    required String name,
    int? sortOrder,
    String? userId,
  }) async {
    final validationError = CategoryValidator.validate(
      name: name,
      sortOrder: sortOrder,
    );
    if (validationError != null) {
      return PosError(
        _errorMessage(validationError),
        code: validationError.name,
      );
    }

    final normalizedName = CategoryValidator.normalizeName(name);
    final now = _timeProvider.nowEpochMs();
    final categoryId = _uuid.v4();

    try {
      return await _db.transaction(() async {
        if (userId != null) {
          final auth = await DriftAuthRepository.authorizeActorInTx(
            db: _db,
            actor: AuthActorContext(
              shopId: shopId,
              deviceId: '',
              userId: userId,
            ),
            permission: PosPermission.manageCategories,
            requireDevice: false,
          );
          if (auth is PosError<UserRole>) {
            return PosError<CategoryModel>(auth.message, code: auth.code);
          }
        }

        final duplicate = await _countByNormalizedName(
          shopId: shopId,
          normalizedName: normalizedName,
        );
        if (duplicate > 0) {
          return PosError(
            _errorMessage(CategoryValidationErrorCode.duplicateName),
            code: CategoryValidationErrorCode.duplicateName.name,
          );
        }

        final resolvedSortOrder = sortOrder ?? await _nextSortOrder(shopId);

        await _db.into(_db.categories).insert(
              CategoriesCompanion.insert(
                id: categoryId,
                shopId: shopId,
                name: normalizedName,
                sortOrder: Value(resolvedSortOrder),
                isActive: const Value(true),
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );

        final created = await getCategoryById(
          shopId: shopId,
          categoryId: categoryId,
        );
        return PosSuccess(created!);
      });
    } on Object {
      return const PosError(
        'Could not save category locally.',
        code: 'storage_error',
      );
    }
  }

  @override
  Future<PosResult<CategoryModel>> updateCategory({
    required String shopId,
    required String categoryId,
    required String name,
    int? sortOrder,
    String? userId,
  }) async {
    final validationError = CategoryValidator.validate(
      name: name,
      sortOrder: sortOrder,
    );
    if (validationError != null) {
      return PosError(
        _errorMessage(validationError),
        code: validationError.name,
      );
    }

    final normalizedName = CategoryValidator.normalizeName(name);
    final now = _timeProvider.nowEpochMs();

    try {
      return await _db.transaction(() async {
        if (userId != null) {
          final auth = await DriftAuthRepository.authorizeActorInTx(
            db: _db,
            actor: AuthActorContext(
              shopId: shopId,
              deviceId: '',
              userId: userId,
            ),
            permission: PosPermission.manageCategories,
            requireDevice: false,
          );
          if (auth is PosError<UserRole>) {
            return PosError<CategoryModel>(auth.message, code: auth.code);
          }
        }

        final existing = await (_db.select(_db.categories)
              ..where((t) => t.shopId.equals(shopId) & t.id.equals(categoryId))
              ..limit(1))
            .getSingleOrNull();
        if (existing == null) {
          return PosError(
            _errorMessage(CategoryValidationErrorCode.notFound),
            code: CategoryValidationErrorCode.notFound.name,
          );
        }

        final duplicate = await _countByNormalizedName(
          shopId: shopId,
          normalizedName: normalizedName,
          excludeId: categoryId,
        );
        if (duplicate > 0) {
          return PosError(
            _errorMessage(CategoryValidationErrorCode.duplicateName),
            code: CategoryValidationErrorCode.duplicateName.name,
          );
        }

        await (_db.update(_db.categories)
              ..where((t) => t.shopId.equals(shopId) & t.id.equals(categoryId)))
            .write(
          CategoriesCompanion(
            name: Value(normalizedName),
            sortOrder: Value(sortOrder ?? existing.sortOrder),
            updatedAtEpochMs: Value(now),
          ),
        );

        final updated = await getCategoryById(
          shopId: shopId,
          categoryId: categoryId,
        );
        return PosSuccess(updated!);
      });
    } on Object {
      return const PosError(
        'Could not update category locally.',
        code: 'storage_error',
      );
    }
  }

  @override
  Future<PosResult<CategoryModel>> setCategoryActiveStatus({
    required String shopId,
    required String categoryId,
    required bool isActive,
    String? userId,
  }) async {
    final now = _timeProvider.nowEpochMs();
    try {
      return await _db.transaction(() async {
        if (userId != null) {
          final auth = await DriftAuthRepository.authorizeActorInTx(
            db: _db,
            actor: AuthActorContext(
              shopId: shopId,
              deviceId: '',
              userId: userId,
            ),
            permission: PosPermission.manageCategories,
            requireDevice: false,
          );
          if (auth is PosError<UserRole>) {
            return PosError<CategoryModel>(auth.message, code: auth.code);
          }
        }

        final existing = await (_db.select(_db.categories)
              ..where((t) => t.shopId.equals(shopId) & t.id.equals(categoryId))
              ..limit(1))
            .getSingleOrNull();
        if (existing == null) {
          return PosError(
            _errorMessage(CategoryValidationErrorCode.notFound),
            code: CategoryValidationErrorCode.notFound.name,
          );
        }

        // Deactivating a category preserves all product associations cleanly so
        // historical and active products never lose their category reference.
        await (_db.update(_db.categories)
              ..where((t) => t.shopId.equals(shopId) & t.id.equals(categoryId)))
            .write(
          CategoriesCompanion(
            isActive: Value(isActive),
            updatedAtEpochMs: Value(now),
          ),
        );

        final updated = await getCategoryById(
          shopId: shopId,
          categoryId: categoryId,
        );
        return PosSuccess(updated!);
      });
    } on Object {
      return const PosError(
        'Could not update category status locally.',
        code: 'storage_error',
      );
    }
  }

  @override
  Future<PosResult<void>> deleteCategoryIfEmpty({
    required String shopId,
    required String categoryId,
    String? userId,
  }) async {
    try {
      return await _db.transaction(() async {
        if (userId != null) {
          final auth = await DriftAuthRepository.authorizeActorInTx(
            db: _db,
            actor: AuthActorContext(
              shopId: shopId,
              deviceId: '',
              userId: userId,
            ),
            permission: PosPermission.manageCategories,
            requireDevice: false,
          );
          if (auth is PosError<UserRole>) {
            return PosError<void>(auth.message, code: auth.code);
          }
        }

        final existing = await (_db.select(_db.categories)
              ..where((t) => t.shopId.equals(shopId) & t.id.equals(categoryId))
              ..limit(1))
            .getSingleOrNull();
        if (existing == null) {
          return PosError(
            _errorMessage(CategoryValidationErrorCode.notFound),
            code: CategoryValidationErrorCode.notFound.name,
          );
        }

        final countRow = await _db.customSelect(
          'SELECT COUNT(*) AS cnt FROM products WHERE shop_id = ?1 AND category_id = ?2',
          variables: [
            Variable.withString(shopId),
            Variable.withString(categoryId),
          ],
          readsFrom: {_db.products},
        ).getSingle();

        if (countRow.read<int>('cnt') > 0) {
          return PosError(
            _errorMessage(CategoryValidationErrorCode.hasProducts),
            code: CategoryValidationErrorCode.hasProducts.name,
          );
        }

        await (_db.delete(_db.categories)
              ..where((t) => t.shopId.equals(shopId) & t.id.equals(categoryId)))
            .go();
        return const PosSuccess<void>(null);
      });
    } on Object {
      return const PosError(
        'Could not delete category locally.',
        code: 'storage_error',
      );
    }
  }

  Future<int> _countByNormalizedName({
    required String shopId,
    required String normalizedName,
    String? excludeId,
  }) async {
    final excludeClause = excludeId == null ? '' : 'AND id != ?3';
    final variables = <Variable<Object>>[
      Variable.withString(shopId),
      Variable.withString(normalizedName.toLowerCase()),
      if (excludeId != null) Variable.withString(excludeId),
    ];
    final row = await _db.customSelect(
      'SELECT COUNT(*) AS cnt FROM categories '
      'WHERE shop_id = ?1 AND LOWER(name) = ?2 $excludeClause',
      variables: variables,
      readsFrom: {_db.categories},
    ).getSingle();
    return row.read<int>('cnt');
  }

  Future<int> _nextSortOrder(String shopId) async {
    final row = await _db.customSelect(
      'SELECT COALESCE(MAX(sort_order), 0) + 1 AS next_order '
      'FROM categories WHERE shop_id = ?1',
      variables: [Variable.withString(shopId)],
      readsFrom: {_db.categories},
    ).getSingle();
    return row.read<int>('next_order');
  }

  static String _errorMessage(CategoryValidationErrorCode code) {
    return switch (code) {
      CategoryValidationErrorCode.nameRequired => 'Category name is required.',
      CategoryValidationErrorCode.nameTooShort =>
        'Category name must be at least ${CategoryValidator.minNameLength} characters.',
      CategoryValidationErrorCode.nameTooLong =>
        'Category name must be at most ${CategoryValidator.maxNameLength} characters.',
      CategoryValidationErrorCode.sortOrderNegative =>
        'Sort order cannot be negative.',
      CategoryValidationErrorCode.duplicateName =>
        'A category with this name already exists in this shop.',
      CategoryValidationErrorCode.notFound => 'Category not found.',
      CategoryValidationErrorCode.hasProducts =>
        'Cannot delete a category that still has products. Deactivate it or move products first.',
    };
  }
}
