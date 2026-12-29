import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/categories/data/drift_category_repository.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return DriftCategoryRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

/// Watches all categories (active & inactive) strictly for the live verified session shop.
final allShopCategoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  final shopId = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.shopId),
  );
  if (shopId == null) {
    return const Stream<List<CategoryModel>>.empty();
  }
  return ref
      .watch(categoryRepositoryProvider)
      .watchCategories(shopId: shopId, includeInactive: true);
});

/// Watches only active categories strictly for the live verified session shop.
final activeShopCategoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  final shopId = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.shopId),
  );
  if (shopId == null) {
    return const Stream<List<CategoryModel>>.empty();
  }
  return ref
      .watch(categoryRepositoryProvider)
      .watchCategories(shopId: shopId, includeInactive: false);
});
