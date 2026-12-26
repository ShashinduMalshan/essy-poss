import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';

/// Translates repository/validator error codes into localized English, Sinhala, or Tamil messages.
String localizeCatalogError(
  AppLocalizations l10n,
  String? code,
  String fallback,
) {
  return switch (code) {
    'nameRequired' => l10n.validationNameRequired,
    'nameTooShort' => l10n.validationNameTooShort,
    'invalidSkuFormat' => l10n.validationInvalidSku,
    'invalidBarcodeFormat' => l10n.validationInvalidBarcode,
    'sellingPriceInvalid' => l10n.validationSellingPriceInvalid,
    'costPriceNegative' => l10n.validationCostPriceInvalid,
    'openingStockNegative' => l10n.validationOpeningStockInvalid,
    'minStockNegative' => l10n.validationMinStockInvalid,
    'decimalNotAllowedForUnit' => l10n.validationDecimalNotAllowed,
    'duplicateBarcode' => l10n.validationDuplicateBarcode,
    'duplicateSku' => l10n.validationDuplicateSku,
    'categoryInactive' => l10n.validationCategoryInactive,
    'duplicateName' => l10n.validationDuplicateCategory,
    'hasProducts' => l10n.categoriesDeleteBlockedHasProducts,
    _ => fallback,
  };
}
