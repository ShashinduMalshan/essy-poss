import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';

/// Offline-first authentication, session recovery, and RBAC verification contract.
abstract interface class AuthRepository {
  /// Registers a brand-new shop, counter device, and salted-PBKDF2 `OWNER`
  /// account inside one atomic SQLite transaction and establishes an active session.
  Future<PosResult<AuthSessionModel>> registerOwnerAndShop(
    OwnerOnboardingInput input,
  );

  /// Authenticates a shop member offline using `CredentialHasher` PBKDF2-HMAC-SHA256
  /// with brute-force lockout protection and active membership validation.
  Future<PosResult<AuthSessionModel>> authenticateByPin({
    required String shopId,
    required String deviceId,
    required String userId,
    required String pin,
  });

  /// Switches the active cashier on [deviceId] after verifying [targetUserId]'s
  /// PIN and active membership in [shopId], preserving every cashier's cart & checkout session.
  Future<PosResult<AuthSessionModel>> switchCashier({
    required String shopId,
    required String deviceId,
    required String targetUserId,
    required String pin,
  });

  /// Transitions the local device session to `LOCKED` without clearing carts.
  Future<PosResult<void>> lockSession({
    required String shopId,
    required String deviceId,
  });

  /// Transitions the local device session to `LOGGED_OUT` and clears the
  /// secure-storage active-cashier marker without deleting unfinished carts.
  Future<PosResult<void>> logoutSession({
    required String shopId,
    required String deviceId,
  });

  /// Restores an existing local device session, enforcing inactivity timeout
  /// and live active membership status.
  Future<AuthSessionModel?> restoreSession({
    required String shopId,
    required String deviceId,
  });

  /// Updates `last_activity_epoch_ms` on an active `AUTHENTICATED` session.
  Future<void> touchSessionActivity({
    required String shopId,
    required String deviceId,
  });

  /// Lists active staff members of [shopId] for PIN lock / cashier switching
  /// (never exposes `pinHash`).
  Future<List<ActiveShopCashierProfile>> listActiveShopCashiers({
    required String shopId,
  });

  /// Verifies inside SQLite that [actor] is an active user & member of [actor.shopId]
  /// whose persisted [UserRole] grants [permission].
  Future<PosResult<UserRole>> verifyPermissionInDb({
    required AuthActorContext actor,
    required PosPermission permission,
  });

  /// Updates shop settings (`OWNER` permission `manageShopSettings` enforced in SQLite).
  Future<PosResult<void>> updateShopSettings({
    required AuthActorContext actor,
    required UpdateShopSettingsInput input,
  });
}
