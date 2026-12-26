import 'package:flutter/foundation.dart';

/// Immutable domain model for a shop product category.
@immutable
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.sortOrder,
    required this.isActive,
    required this.productCount,
    required this.activeProductCount,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
  });

  final String id;
  final String shopId;
  final String name;
  final int sortOrder;
  final bool isActive;
  final int productCount;
  final int activeProductCount;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  bool get hasProducts => productCount > 0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CategoryModel &&
            id == other.id &&
            shopId == other.shopId &&
            name == other.name &&
            sortOrder == other.sortOrder &&
            isActive == other.isActive &&
            productCount == other.productCount &&
            activeProductCount == other.activeProductCount &&
            createdAtEpochMs == other.createdAtEpochMs &&
            updatedAtEpochMs == other.updatedAtEpochMs;
  }

  @override
  int get hashCode => Object.hash(
        id,
        shopId,
        name,
        sortOrder,
        isActive,
        productCount,
        activeProductCount,
        createdAtEpochMs,
        updatedAtEpochMs,
      );
}

enum CategoryValidationErrorCode {
  nameRequired,
  nameTooShort,
  nameTooLong,
  sortOrderNegative,
  duplicateName,
  notFound,
  hasProducts,
}

abstract final class CategoryValidator {
  static const int minNameLength = 2;
  static const int maxNameLength = 80;

  static String normalizeName(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  static CategoryValidationErrorCode? validate({
    required String name,
    int? sortOrder,
  }) {
    final normalized = normalizeName(name);
    if (normalized.isEmpty) {
      return CategoryValidationErrorCode.nameRequired;
    }
    if (normalized.length < minNameLength) {
      return CategoryValidationErrorCode.nameTooShort;
    }
    if (normalized.length > maxNameLength) {
      return CategoryValidationErrorCode.nameTooLong;
    }
    if (sortOrder != null && sortOrder < 0) {
      return CategoryValidationErrorCode.sortOrderNegative;
    }
    return null;
  }
}
