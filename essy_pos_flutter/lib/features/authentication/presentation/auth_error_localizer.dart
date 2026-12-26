import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';

final RegExp _lockoutSecondsPattern = RegExp(r'(\d+)\s*s');

/// Extracts remaining lockout seconds from a repository `pinLockedOut` error
/// message, returning `null` if unavailable.
int? extractLockoutSeconds(String? rawMessage) {
  if (rawMessage == null) {
    return null;
  }
  final match = _lockoutSecondsPattern.firstMatch(rawMessage);
  if (match == null) {
    return null;
  }
  return int.tryParse(match.group(1)!);
}

/// Maps [UserRole] to a localized label with zero hardcoded UI strings.
String localizeUserRole(AppLocalizations l10n, UserRole role) {
  return switch (role) {
    UserRole.OWNER => l10n.authRoleOwner,
    UserRole.MANAGER => l10n.authRoleManager,
    UserRole.CASHIER => l10n.authRoleCashier,
  };
}

/// Maps authentication error codes to localized, non-sensitive messages.
String localizeAuthError(
  AppLocalizations l10n,
  String? code, {
  int? lockoutSeconds,
}) {
  return switch (code) {
    'invalidPin' => l10n.authErrorInvalidPin,
    'invalidPinFormat' => l10n.authValidationPinFormat,
    'pinLockedOut' => lockoutSeconds != null && lockoutSeconds > 0
        ? l10n.authErrorPinLockedOut(lockoutSeconds)
        : l10n.authErrorPinLockedGeneric,
    'userInactive' => l10n.authErrorUserInactive,
    'membershipNotFound' || 'unauthorized' => l10n.authErrorUnauthorized,
    'duplicateUsername' => l10n.cashiersErrorDuplicateUsername,
    'lastOwnerProtected' => l10n.cashiersErrorLastOwnerProtected,
    'sessionExpired' ||
    'sessionNotAuthenticated' =>
      l10n.authErrorSessionExpired,
    _ => l10n.authErrorGeneric,
  };
}
