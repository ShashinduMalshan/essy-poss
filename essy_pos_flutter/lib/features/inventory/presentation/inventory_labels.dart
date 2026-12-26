import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';

String localizedMovementTypeLabel(
  AppLocalizations l10n,
  StockMovementType type,
) {
  return switch (type) {
    StockMovementType.OPENING_STOCK => l10n.inventoryTypeOpening,
    StockMovementType.PURCHASE ||
    StockMovementType.PURCHASE_RECEIVED =>
      l10n.inventoryTypePurchaseReceived,
    StockMovementType.MANUAL_ADJUSTMENT_IN ||
    StockMovementType.MANUAL_ADJUSTMENT =>
      l10n.inventoryTypeManualIn,
    StockMovementType.MANUAL_ADJUSTMENT_OUT => l10n.inventoryTypeManualOut,
    StockMovementType.DAMAGED => l10n.inventoryTypeDamaged,
    StockMovementType.EXPIRED => l10n.inventoryTypeExpired,
    StockMovementType.SALE => l10n.inventoryTypeSale,
    StockMovementType.CUSTOMER_RETURN ||
    StockMovementType.SALE_RETURN =>
      l10n.inventoryTypeReturn,
  };
}
