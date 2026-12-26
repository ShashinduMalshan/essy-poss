import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';

abstract interface class CategoryRepository {
  Stream<List<CategoryModel>> watchCategories({
    required String shopId,
    bool includeInactive = true,
  });

  Future<List<CategoryModel>> listCategories({
    required String shopId,
    bool includeInactive = true,
  });

  Future<CategoryModel?> getCategoryById({
    required String shopId,
    required String categoryId,
  });

  Future<PosResult<CategoryModel>> createCategory({
    required String shopId,
    required String name,
    int? sortOrder,
    String? userId,
  });

  Future<PosResult<CategoryModel>> updateCategory({
    required String shopId,
    required String categoryId,
    required String name,
    int? sortOrder,
    String? userId,
  });

  Future<PosResult<CategoryModel>> setCategoryActiveStatus({
    required String shopId,
    required String categoryId,
    required bool isActive,
    String? userId,
  });

  /// Deletes a category ONLY if zero products (active or inactive) reference it.
  /// Prevents accidental deletion of categories containing products.
  Future<PosResult<void>> deleteCategoryIfEmpty({
    required String shopId,
    required String categoryId,
    String? userId,
  });
}
