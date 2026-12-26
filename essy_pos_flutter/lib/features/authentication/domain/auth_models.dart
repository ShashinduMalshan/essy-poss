import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:flutter/foundation.dart';

/// Granular permissions enforced centrally by [RolePermissionPolicy] inside
/// repository SQLite transactions (never UI-only).
enum PosPermission {
  createSale,
  viewOwnSales,
  viewAllShopSales,
  viewProducts,
  manageProducts,
  manageCategories,
  viewInventory,
  manageInventory,
  processRefund,
  viewBusinessReports,
  manageCashiers,
  manageShopSettings,
}

/// Centralized, immutable role-to-permission RBAC policy for Sri Lankan POS operations.
abstract final class RolePermissionPolicy {
  static const Set<PosPermission> ownerPermissions = <PosPermission>{
    PosPermission.createSale,
    PosPermission.viewOwnSales,
    PosPermission.viewAllShopSales,
    PosPermission.viewProducts,
    PosPermission.manageProducts,
    PosPermission.manageCategories,
    PosPermission.viewInventory,
    PosPermission.manageInventory,
    PosPermission.processRefund,
    PosPermission.viewBusinessReports,
    PosPermission.manageCashiers,
    PosPermission.manageShopSettings,
  };

  static const Set<PosPermission> managerPermissions = <PosPermission>{
    PosPermission.createSale,
    PosPermission.viewOwnSales,
    PosPermission.viewAllShopSales,
    PosPermission.viewProducts,
    PosPermission.manageProducts,
    PosPermission.manageCategories,
    PosPermission.viewInventory,
    PosPermission.manageInventory,
    PosPermission.processRefund,
    PosPermission.viewBusinessReports,
  };

  static const Set<PosPermission> cashierPermissions = <PosPermission>{
    PosPermission.createSale,
    PosPermission.viewOwnSales,
    PosPermission.viewProducts,
    PosPermission.viewInventory,
  };

  static Set<PosPermission> permissionsForRole(UserRole role) {
    return switch (role) {
      UserRole.OWNER => ownerPermissions,
      UserRole.MANAGER => managerPermissions,
      UserRole.CASHIER => cashierPermissions,
    };
  }

  static bool allows(UserRole role, PosPermission permission) {
    return permissionsForRole(role).contains(permission);
  }
}

/// Offline PIN brute-force throttling thresholds.
abstract final class PinLockoutPolicy {
  static const int firstLockThreshold = 5;
  static const int firstLockDurationMs = 30 * 1000; // 30 seconds
  static const int secondLockThreshold = 10;
  static const int secondLockDurationMs = 120 * 1000; // 120 seconds

  static int? lockoutDurationForFailures(int failedAttempts) {
    if (failedAttempts >= secondLockThreshold) {
      return secondLockDurationMs;
    }
    if (failedAttempts >= firstLockThreshold) {
      return firstLockDurationMs;
    }
    return null;
  }
}

/// PIN validation rules (4–6 numeric digits; never stored in plaintext).
abstract final class PinFormatValidator {
  static final RegExp _numericPinPattern = RegExp(r'^\d{4,6}$');

  static bool isValidPin(String rawPin) => _numericPinPattern.hasMatch(rawPin);
}

enum AuthErrorCode {
  invalidPinFormat,
  invalidInput,
  shopNotFound,
  shopAlreadyExists,
  deviceNotFound,
  userNotFound,
  userInactive,
  membershipNotFound,
  unauthorized,
  invalidPin,
  pinLockedOut,
  duplicateUsername,
  lastOwnerProtected,
  sessionNotAuthenticated,
  sessionExpired,
  storageError,
}

/// Lifecycle states exposed by `AuthSessionController`.
enum AuthSessionStatus {
  initializing,
  onboardingRequired,
  unauthenticated,
  authenticated,
  locked,
  error,
}

/// Validated, immutable application-level session context produced exclusively
/// from verified SQLite `auth_sessions`, `shops`, `devices`, `users`, and
/// `shop_members` records.
@immutable
class AuthenticatedSessionContext {
  const AuthenticatedSessionContext._({
    required this.shopId,
    required this.shopName,
    required this.userId,
    required this.userFullName,
    required this.phoneOrUsername,
    required this.deviceId,
    required this.role,
    required this.authenticatedAtEpochMs,
    required this.lastActivityEpochMs,
    required this.inactivityLockSeconds,
  });

  /// Constructs a trusted context strictly from an [AuthSessionModel] whose
  /// `sessionState` is `AuthSessionState.AUTHENTICATED`.
  factory AuthenticatedSessionContext.fromVerifiedSession(
    AuthSessionModel session,
  ) {
    if (!session.isAuthenticated) {
      throw StateError(
        'Cannot build AuthenticatedSessionContext from non-authenticated session state ${session.sessionState}.',
      );
    }
    return AuthenticatedSessionContext._(
      shopId: session.shopId,
      shopName: session.shopName,
      userId: session.userId,
      userFullName: session.userFullName,
      phoneOrUsername: session.phoneOrUsername,
      deviceId: session.deviceId,
      role: session.role,
      authenticatedAtEpochMs: session.authenticatedAtEpochMs,
      lastActivityEpochMs: session.lastActivityEpochMs,
      inactivityLockSeconds: session.inactivityLockSeconds,
    );
  }

  final String shopId;
  final String shopName;
  final String userId;
  final String userFullName;
  final String phoneOrUsername;
  final String deviceId;
  final UserRole role;
  final int authenticatedAtEpochMs;
  final int lastActivityEpochMs;
  final int inactivityLockSeconds;

  bool hasPermission(PosPermission permission) =>
      RolePermissionPolicy.allows(role, permission);

  AuthActorContext toActorContext() => AuthActorContext(
        shopId: shopId,
        deviceId: deviceId,
        userId: userId,
      );

  AuthenticatedSessionContext withLastActivity(int epochMs) {
    return AuthenticatedSessionContext._(
      shopId: shopId,
      shopName: shopName,
      userId: userId,
      userFullName: userFullName,
      phoneOrUsername: phoneOrUsername,
      deviceId: deviceId,
      role: role,
      authenticatedAtEpochMs: authenticatedAtEpochMs,
      lastActivityEpochMs: epochMs,
      inactivityLockSeconds: inactivityLockSeconds,
    );
  }

  /// Returns an updated context reflecting saved shop metadata (name &
  /// inactivity timeout) without altering actor identity or session validity.
  AuthenticatedSessionContext withShopMetadata({
    required String shopName,
    required int inactivityLockSeconds,
  }) {
    return AuthenticatedSessionContext._(
      shopId: shopId,
      shopName: shopName,
      userId: userId,
      userFullName: userFullName,
      phoneOrUsername: phoneOrUsername,
      deviceId: deviceId,
      role: role,
      authenticatedAtEpochMs: authenticatedAtEpochMs,
      lastActivityEpochMs: lastActivityEpochMs,
      inactivityLockSeconds: inactivityLockSeconds,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthenticatedSessionContext &&
            shopId == other.shopId &&
            shopName == other.shopName &&
            userId == other.userId &&
            userFullName == other.userFullName &&
            phoneOrUsername == other.phoneOrUsername &&
            deviceId == other.deviceId &&
            role == other.role &&
            authenticatedAtEpochMs == other.authenticatedAtEpochMs &&
            lastActivityEpochMs == other.lastActivityEpochMs &&
            inactivityLockSeconds == other.inactivityLockSeconds;
  }

  @override
  int get hashCode => Object.hash(
        shopId,
        shopName,
        userId,
        userFullName,
        phoneOrUsername,
        deviceId,
        role,
        authenticatedAtEpochMs,
        lastActivityEpochMs,
        inactivityLockSeconds,
      );
}

/// Authenticated actor identity verified against SQLite (`shops`, `devices`,
/// `users`, `shop_members`) before executing any protected operation.
@immutable
class AuthActorContext {
  const AuthActorContext({
    required this.shopId,
    required this.deviceId,
    required this.userId,
  });

  final String shopId;
  final String deviceId;
  final String userId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthActorContext &&
            shopId == other.shopId &&
            deviceId == other.deviceId &&
            userId == other.userId;
  }

  @override
  int get hashCode => Object.hash(shopId, deviceId, userId);
}

/// Persisted local device authentication session resolved from SQLite.
@immutable
class AuthSessionModel {
  const AuthSessionModel({
    required this.shopId,
    required this.shopName,
    required this.deviceId,
    required this.userId,
    required this.userFullName,
    required this.phoneOrUsername,
    required this.role,
    required this.sessionState,
    required this.lastActivityEpochMs,
    required this.authenticatedAtEpochMs,
    required this.inactivityLockSeconds,
  });

  final String shopId;
  final String shopName;
  final String deviceId;
  final String userId;
  final String userFullName;
  final String phoneOrUsername;
  final UserRole role;
  final AuthSessionState sessionState;
  final int lastActivityEpochMs;
  final int authenticatedAtEpochMs;
  final int inactivityLockSeconds;

  bool get isAuthenticated => sessionState == AuthSessionState.AUTHENTICATED;

  bool hasPermission(PosPermission permission) =>
      RolePermissionPolicy.allows(role, permission);

  AuthActorContext toActorContext() => AuthActorContext(
        shopId: shopId,
        deviceId: deviceId,
        userId: userId,
      );
}

/// Public staff profile for offline PIN lock / cashier switcher (never includes `pinHash`).
@immutable
class ActiveShopCashierProfile {
  const ActiveShopCashierProfile({
    required this.userId,
    required this.shopId,
    required this.fullName,
    required this.phoneOrUsername,
    required this.role,
  });

  final String userId;
  final String shopId;
  final String fullName;
  final String phoneOrUsername;
  final UserRole role;
}

/// Input for first-time offline shop + owner registration.
@immutable
class OwnerOnboardingInput {
  const OwnerOnboardingInput({
    required this.shopName,
    required this.ownerFullName,
    required this.ownerUsername,
    required this.ownerPin,
    this.address,
    this.phone,
    this.deviceName = 'Counter 1',
    this.deviceCode = 'C1',
    this.inactivityLockSeconds = 300,
  });

  final String shopName;
  final String ownerFullName;
  final String ownerUsername;
  final String ownerPin;
  final String? address;
  final String? phone;
  final String deviceName;
  final String deviceCode;
  final int inactivityLockSeconds;
}

/// Input for OWNER-only shop settings updates.
@immutable
class UpdateShopSettingsInput {
  const UpdateShopSettingsInput({
    this.shopName,
    this.address,
    this.phone,
    this.inactivityLockSeconds,
  });

  final String? shopName;
  final String? address;
  final String? phone;
  final int? inactivityLockSeconds;
}
