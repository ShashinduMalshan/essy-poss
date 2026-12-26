import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';

String localizeCartError(
  AppLocalizations l10n,
  String? code,
  String fallback,
) {
  return switch (code) {
    'quantityMustBePositive' => l10n.cartErrorQuantityPositive,
    'quantityExceedsLimit' => l10n.cartErrorQuantityLimit,
    'decimalNotAllowedForUnit' => l10n.validationDecimalNotAllowed,
    'numericOverflow' => l10n.cartErrorOverflow,
    'productInactive' => l10n.cartErrorInactiveProduct,
    _ => fallback,
  };
}
