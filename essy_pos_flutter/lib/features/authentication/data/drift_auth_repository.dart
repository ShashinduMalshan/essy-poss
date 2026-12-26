import 'dart:async';

import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/credential_hasher.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_repository.dart';
import 'package:uuid/uuid.dart';

/// Offline-first Drift/SQLite implementation of [AuthRepository].
///
/// Reuses [CredentialHasher] (PBKDF2-HMAC-SHA256, 32,000 iterations) and
/// [SecureCredentialStore] without storing plaintext PINs anywhere.
class DriftAuthRepository implements AuthRepository {
  DriftAuthRepository({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    required SecureCredentialStore credentialStore,
    Uuid? uuid,
  })  : _db = database,
        _timeProvider = timeProvider,
        _credentialStore = credentialStore,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final SecureCredentialStore _credentialStore;
  final Uuid _uuid;

  final Map<String, Future<void>> _userLocks = <String, Future<void>>{};

  Future<T> _serializedUser<T>(
    String userId,
    Future<T> Function() action,
  ) {
    final previous = _userLocks[userId] ?? Future<void>.value();
    final completer = Completer<void>();
    final nextLock = previous.whenComplete(() => completer.future);
    _userLocks[userId] = nextLock;

    return previous.then((_) async {
      try {
        return await action();
      } finally {
        completer.complete();
        if (identical(_userLocks[userId], nextLock)) {
          _userLocks.remove(userId);
        }
      }
    });
  }

  @override
  Future<PosResult<AuthSessionModel>> registerOwnerAndShop(
    OwnerOnboardingInput input,
  ) async {
    final shopName = input.shopName.trim();
    final ownerFullName = input.ownerFullName.trim();
    final ownerUsername = input.ownerUsername.trim().toLowerCase();
    final deviceName = input.deviceName.trim();
    final deviceCode = input.deviceCode.trim().toUpperCase();

    if (shopName.isEmpty ||
        ownerFullName.isEmpty ||
        ownerUsername.isEmpty ||
        deviceName.isEmpty ||
        deviceCode.isEmpty) {
      return const PosError<AuthSessionModel>(
        'Shop name, owner name, username, and device details are required.',
        code: 'invalidInput',
      );
    }
    if (!PinFormatValidator.isValidPin(input.ownerPin)) {
      return const PosError<AuthSessionModel>(
        'PIN must be 4 to 6 numeric digits.',
        code: 'invalidPinFormat',
      );
    }
    if (input.inactivityLockSeconds < 0) {
      return const PosError<AuthSessionModel>(
        'Inactivity lock timeout cannot be negative.',
        code: 'invalidInput',
      );
    }

    // Hash PIN off the UI isolate prior to entering the SQLite write transaction.
    final pinHash = await CredentialHasher.hashSecretAsync(input.ownerPin);
    final now = _timeProvider.nowEpochMs();
    final shopId = _uuid.v4();
    final deviceId = _uuid.v4();
    final ownerId = _uuid.v4();
    final membershipId = _uuid.v4();

    try {
      final result =
          await _db.transaction<PosResult<AuthSessionModel>>(() async {
        final existingUser = await (_db.select(_db.users)
              ..where((t) => t.phoneOrUsername.equals(ownerUsername))
              ..limit(1))
            .getSingleOrNull();
        if (existingUser != null) {
          return const PosError<AuthSessionModel>(
            'Username or phone number is already registered.',
            code: 'duplicateUsername',
          );
        }

        await _db.into(_db.shops).insert(
              ShopsCompanion.insert(
                id: shopId,
                name: shopName,
                address: Value(_trimOrNull(input.address)),
                phone: Value(_trimOrNull(input.phone)),
                currencyCode: const Value('LKR'),
                timezoneId: const Value('Asia/Colombo'),
                nextSaleSequence: const Value(1),
                inactivityLockSeconds: Value(input.inactivityLockSeconds),
                setupCompleted: const Value(true),
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );

        await _db.into(_db.devices).insert(
              DevicesCompanion.insert(
                id: deviceId,
                shopId: shopId,
                deviceName: deviceName,
                deviceCode: deviceCode,
                registeredAtEpochMs: now,
              ),
            );

        await _db.into(_db.users).insert(
              UsersCompanion.insert(
                id: ownerId,
                fullName: ownerFullName,
                phoneOrUsername: ownerUsername,
                pinHash: pinHash,
                isActive: const Value(true),
                failedPinAttempts: const Value(0),
                pinUpdatedAtEpochMs: Value(now),
                createdAtEpochMs: now,
              ),
            );

        await _db.into(_db.shopMembers).insert(
              ShopMembersCompanion.insert(
                id: membershipId,
                shopId: shopId,
                userId: ownerId,
                role: UserRole.OWNER,
                isActive: const Value(true),
                createdAtEpochMs: now,
              ),
            );

        await _db.into(_db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: deviceId,
                shopId: shopId,
                userId: ownerId,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: now,
                authenticatedAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
              mode: InsertMode.insertOrReplace,
            );

        return PosSuccess<AuthSessionModel>(
          AuthSessionModel(
            shopId: shopId,
            shopName: shopName,
            deviceId: deviceId,
            userId: ownerId,
            userFullName: ownerFullName,
            phoneOrUsername: ownerUsername,
            role: UserRole.OWNER,
            sessionState: AuthSessionState.AUTHENTICATED,
            lastActivityEpochMs: now,
            authenticatedAtEpochMs: now,
            inactivityLockSeconds: input.inactivityLockSeconds,
          ),
        );
      });

      if (result is PosSuccess<AuthSessionModel>) {
        await _credentialStore.writeSecret(
          key: PlatformSecureCredentialStore.activeCashierUserIdKey,
          value: ownerId,
        );
      }
      return result;
    } on Object {
      return const PosError<AuthSessionModel>(
        'Could not complete shop registration locally.',
        code: 'storageError',
      );
    }
  }

  @override
  Future<PosResult<AuthSessionModel>> authenticateByPin({
    required String shopId,
    required String deviceId,
    required String userId,
    required String pin,
  }) {
    return _serializedUser(userId, () async {
      if (!PinFormatValidator.isValidPin(pin)) {
        return const PosError<AuthSessionModel>(
          'Enter a valid 4 to 6 digit PIN.',
          code: 'invalidPinFormat',
        );
      }

      final now = _timeProvider.nowEpochMs();

      try {
        // Read user & membership prior to PBKDF2 verification.
        final preCheck = await _db.transaction(() async {
          final shop = await (_db.select(_db.shops)
                ..where((t) => t.id.equals(shopId))
                ..limit(1))
              .getSingleOrNull();
          if (shop == null) {
            return (
              error: const PosError<AuthSessionModel>(
                'Shop not found.',
                code: 'shopNotFound',
              ),
              shop: null,
              user: null,
              membership: null,
            );
          }

          final device = await (_db.select(_db.devices)
                ..where(
                  (t) => t.id.equals(deviceId) & t.shopId.equals(shopId),
                )
                ..limit(1))
              .getSingleOrNull();
          if (device == null) {
            return (
              error: const PosError<AuthSessionModel>(
                'Device is not registered for this shop.',
                code: 'deviceNotFound',
              ),
              shop: null,
              user: null,
              membership: null,
            );
          }

          final user = await (_db.select(_db.users)
                ..where((t) => t.id.equals(userId))
                ..limit(1))
              .getSingleOrNull();
          if (user == null) {
            return (
              error: const PosError<AuthSessionModel>(
                'Cashier account not found.',
                code: 'userNotFound',
              ),
              shop: null,
              user: null,
              membership: null,
            );
          }
          if (!user.isActive) {
            return (
              error: const PosError<AuthSessionModel>(
                'This cashier account is inactive.',
                code: 'userInactive',
              ),
              shop: null,
              user: null,
              membership: null,
            );
          }

          final membership = await (_db.select(_db.shopMembers)
                ..where(
                  (t) =>
                      t.shopId.equals(shopId) &
                      t.userId.equals(userId) &
                      t.isActive.equals(true),
                )
                ..limit(1))
              .getSingleOrNull();
          if (membership == null) {
            return (
              error: const PosError<AuthSessionModel>(
                'Cashier is not authorized for this shop.',
                code: 'membershipNotFound',
              ),
              shop: null,
              user: null,
              membership: null,
            );
          }

          final lockedUntil = user.pinLockedUntilEpochMs;
          if (lockedUntil != null && now < lockedUntil) {
            final remainingSec = ((lockedUntil - now) / 1000).ceil();
            return (
              error: PosError<AuthSessionModel>(
                'Too many incorrect PIN attempts. Try again in ${remainingSec}s.',
                code: 'pinLockedOut',
              ),
              shop: null,
              user: null,
              membership: null,
            );
          }

          return (
            error: null,
            shop: shop,
            user: user,
            membership: membership,
          );
        });

        if (preCheck.error != null) {
          return preCheck.error!;
        }

        final shop = preCheck.shop!;
        final user = preCheck.user!;
        final membership = preCheck.membership!;

        // Constant-time PBKDF2-HMAC-SHA256 verification on a worker isolate so
        // 32,000 iterations never block the UI isolate on low-end Android phones.
        final pinValid = await CredentialHasher.verifySecretAsync(
          pin,
          user.pinHash,
        );

        if (!pinValid) {
          return await _db.transaction(() async {
            // Atomic SQL increment prevents concurrent failed attempts from overwriting each other.
            await _db.customUpdate(
              'UPDATE users SET failed_pin_attempts = failed_pin_attempts + 1 WHERE id = ?1',
              variables: [Variable.withString(userId)],
              updates: {_db.users},
              updateKind: UpdateKind.update,
            );
            final latestUser = await (_db.select(_db.users)
                  ..where((t) => t.id.equals(userId))
                  ..limit(1))
                .getSingle();
            final nextFailures = latestUser.failedPinAttempts;
            final lockDuration =
                PinLockoutPolicy.lockoutDurationForFailures(nextFailures);
            final lockedUntil =
                lockDuration != null ? now + lockDuration : null;

            if (lockedUntil != null) {
              await (_db.update(_db.users)..where((t) => t.id.equals(userId)))
                  .write(
                UsersCompanion(
                  pinLockedUntilEpochMs: Value(lockedUntil),
                ),
              );
              return PosError<AuthSessionModel>(
                'Too many incorrect PIN attempts. Account locked for ${lockDuration! ~/ 1000}s.',
                code: 'pinLockedOut',
              );
            }
            return const PosError<AuthSessionModel>(
              'Incorrect PIN. Please try again.',
              code: 'invalidPin',
            );
          });
        }

        // PIN valid: reset failure counter and persist authenticated device session atomically.
        final session = await _db.transaction(() async {
          await (_db.update(_db.users)..where((t) => t.id.equals(userId)))
              .write(
            const UsersCompanion(
              failedPinAttempts: Value(0),
              pinLockedUntilEpochMs: Value(null),
            ),
          );

          await _db.into(_db.authSessions).insert(
                AuthSessionsCompanion.insert(
                  deviceId: deviceId,
                  shopId: shopId,
                  userId: userId,
                  sessionState: AuthSessionState.AUTHENTICATED,
                  lastActivityEpochMs: now,
                  authenticatedAtEpochMs: now,
                  updatedAtEpochMs: now,
                ),
                mode: InsertMode.insertOrReplace,
              );

          return AuthSessionModel(
            shopId: shopId,
            shopName: shop.name,
            deviceId: deviceId,
            userId: userId,
            userFullName: user.fullName,
            phoneOrUsername: user.phoneOrUsername,
            role: membership.role,
            sessionState: AuthSessionState.AUTHENTICATED,
            lastActivityEpochMs: now,
            authenticatedAtEpochMs: now,
            inactivityLockSeconds: shop.inactivityLockSeconds,
          );
        });

        await _credentialStore.writeSecret(
          key: PlatformSecureCredentialStore.activeCashierUserIdKey,
          value: userId,
        );

        return PosSuccess<AuthSessionModel>(session);
      } on Object {
        return const PosError<AuthSessionModel>(
          'Authentication could not be completed locally.',
          code: 'storageError',
        );
      }
    });
  }

  @override
  Future<PosResult<AuthSessionModel>> switchCashier({
    required String shopId,
    required String deviceId,
    required String targetUserId,
    required String pin,
  }) {
    // Switching verifies target cashier's PIN & shop membership and updates only
    // `auth_sessions(device_id)` without ever touching any cashier's `cart_draft_items`
    // or `checkout_sessions`.
    return authenticateByPin(
      shopId: shopId,
      deviceId: deviceId,
      userId: targetUserId,
      pin: pin,
    );
  }

  @override
  Future<PosResult<void>> lockSession({
    required String shopId,
    required String deviceId,
  }) async {
    final now = _timeProvider.nowEpochMs();
    try {
      await (_db.update(_db.authSessions)
            ..where(
              (t) => t.deviceId.equals(deviceId) & t.shopId.equals(shopId),
            ))
          .write(
        AuthSessionsCompanion(
          sessionState: const Value(AuthSessionState.LOCKED),
          updatedAtEpochMs: Value(now),
        ),
      );
      return const PosSuccess<void>(null);
    } on Object {
      return const PosError<void>(
        'Could not lock local session.',
        code: 'storageError',
      );
    }
  }

  @override
  Future<PosResult<void>> logoutSession({
    required String shopId,
    required String deviceId,
  }) async {
    final now = _timeProvider.nowEpochMs();
    try {
      await (_db.update(_db.authSessions)
            ..where(
              (t) => t.deviceId.equals(deviceId) & t.shopId.equals(shopId),
            ))
          .write(
        AuthSessionsCompanion(
          sessionState: const Value(AuthSessionState.LOGGED_OUT),
          updatedAtEpochMs: Value(now),
        ),
      );
      await _credentialStore.deleteSecret(
        key: PlatformSecureCredentialStore.activeCashierUserIdKey,
      );
      return const PosSuccess<void>(null);
    } on Object {
      return const PosError<void>(
        'Could not log out local session.',
        code: 'storageError',
      );
    }
  }

  @override
  Future<AuthSessionModel?> restoreSession({
    required String shopId,
    required String deviceId,
  }) async {
    final now = _timeProvider.nowEpochMs();
    return _db.transaction(() async {
      final sessionRow = await (_db.select(_db.authSessions)
            ..where(
              (t) => t.deviceId.equals(deviceId) & t.shopId.equals(shopId),
            )
            ..limit(1))
          .getSingleOrNull();
      if (sessionRow == null) {
        return null;
      }

      final shop = await (_db.select(_db.shops)
            ..where((t) => t.id.equals(shopId))
            ..limit(1))
          .getSingleOrNull();
      final device = await (_db.select(_db.devices)
            ..where(
              (t) => t.id.equals(deviceId) & t.shopId.equals(shopId),
            )
            ..limit(1))
          .getSingleOrNull();
      final user = await (_db.select(_db.users)
            ..where((t) => t.id.equals(sessionRow.userId))
            ..limit(1))
          .getSingleOrNull();
      final membership = await (_db.select(_db.shopMembers)
            ..where(
              (t) =>
                  t.shopId.equals(shopId) &
                  t.userId.equals(sessionRow.userId) &
                  t.isActive.equals(true),
            )
            ..limit(1))
          .getSingleOrNull();

      if (shop == null ||
          !shop.setupCompleted ||
          device == null ||
          user == null ||
          !user.isActive ||
          membership == null) {
        return null;
      }

      var effectiveState = sessionRow.sessionState;
      if (effectiveState == AuthSessionState.AUTHENTICATED &&
          shop.inactivityLockSeconds > 0) {
        final idleMs = now - sessionRow.lastActivityEpochMs;
        if (idleMs >= shop.inactivityLockSeconds * 1000) {
          effectiveState = AuthSessionState.LOCKED;
          await (_db.update(_db.authSessions)
                ..where((t) => t.deviceId.equals(deviceId)))
              .write(
            AuthSessionsCompanion(
              sessionState: const Value(AuthSessionState.LOCKED),
              updatedAtEpochMs: Value(now),
            ),
          );
        }
      }

      return AuthSessionModel(
        shopId: shop.id,
        shopName: shop.name,
        deviceId: deviceId,
        userId: user.id,
        userFullName: user.fullName,
        phoneOrUsername: user.phoneOrUsername,
        role: membership.role,
        sessionState: effectiveState,
        lastActivityEpochMs: sessionRow.lastActivityEpochMs,
        authenticatedAtEpochMs: sessionRow.authenticatedAtEpochMs,
        inactivityLockSeconds: shop.inactivityLockSeconds,
      );
    });
  }

  @override
  Future<void> touchSessionActivity({
    required String shopId,
    required String deviceId,
  }) async {
    final now = _timeProvider.nowEpochMs();
    await (_db.update(_db.authSessions)
          ..where(
            (t) =>
                t.deviceId.equals(deviceId) &
                t.shopId.equals(shopId) &
                t.sessionState.equals(AuthSessionState.AUTHENTICATED.name),
          ))
        .write(
      AuthSessionsCompanion(
        lastActivityEpochMs: Value(now),
        updatedAtEpochMs: Value(now),
      ),
    );
  }

  @override
  Future<List<ActiveShopCashierProfile>> listActiveShopCashiers({
    required String shopId,
  }) async {
    final rows = await _db.customSelect(
      '''
      SELECT
        u.id AS user_id,
        sm.shop_id,
        u.full_name,
        u.phone_or_username,
        sm.role
      FROM shop_members sm
      INNER JOIN users u ON u.id = sm.user_id
      WHERE sm.shop_id = ?1 AND sm.is_active = 1 AND u.is_active = 1
      ORDER BY CASE sm.role WHEN 'OWNER' THEN 0 WHEN 'MANAGER' THEN 1 ELSE 2 END, u.full_name ASC
      ''',
      variables: [Variable.withString(shopId)],
      readsFrom: {_db.shopMembers, _db.users},
    ).get();

    return rows
        .map(
          (r) => ActiveShopCashierProfile(
            userId: r.read<String>('user_id'),
            shopId: r.read<String>('shop_id'),
            fullName: r.read<String>('full_name'),
            phoneOrUsername: r.read<String>('phone_or_username'),
            role: UserRole.fromWire(r.read<String>('role')),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<PosResult<UserRole>> verifyPermissionInDb({
    required AuthActorContext actor,
    required PosPermission permission,
  }) async {
    return _db.transaction(
      () => authorizeActorInTx(
        db: _db,
        actor: actor,
        permission: permission,
        nowEpochMs: _timeProvider.nowEpochMs(),
      ),
    );
  }

  @override
  Future<PosResult<void>> updateShopSettings({
    required AuthActorContext actor,
    required UpdateShopSettingsInput input,
  }) async {
    if (input.shopName != null && input.shopName!.trim().isEmpty) {
      return const PosError<void>(
        'Shop name cannot be empty.',
        code: 'invalidInput',
      );
    }
    if (input.inactivityLockSeconds != null &&
        input.inactivityLockSeconds! < 0) {
      return const PosError<void>(
        'Inactivity lock timeout cannot be negative.',
        code: 'invalidInput',
      );
    }

    final now = _timeProvider.nowEpochMs();
    try {
      return await _db.transaction(() async {
        final auth = await authorizeActorInTx(
          db: _db,
          actor: actor,
          permission: PosPermission.manageShopSettings,
          nowEpochMs: now,
        );
        if (auth is PosError<UserRole>) {
          return PosError<void>(auth.message, code: auth.code);
        }

        await (_db.update(_db.shops)..where((t) => t.id.equals(actor.shopId)))
            .write(
          ShopsCompanion(
            name: input.shopName != null
                ? Value(input.shopName!.trim())
                : const Value.absent(),
            address: input.address != null
                ? Value(_trimOrNull(input.address))
                : const Value.absent(),
            phone: input.phone != null
                ? Value(_trimOrNull(input.phone))
                : const Value.absent(),
            inactivityLockSeconds: input.inactivityLockSeconds != null
                ? Value(input.inactivityLockSeconds!)
                : const Value.absent(),
            updatedAtEpochMs: Value(now),
          ),
        );
        return const PosSuccess<void>(null);
      });
    } on Object {
      return const PosError<void>(
        'Could not update shop settings.',
        code: 'storageError',
      );
    }
  }

  /// Shared SQLite transaction helper used across repositories to validate
  /// active shop, device ownership, user, membership, active `auth_sessions`
  /// state (SEC-04), inactivity timeout, and [RolePermissionPolicy] in one path.
  static Future<PosResult<UserRole>> authorizeActorInTx({
    required EssyPosDatabase db,
    required AuthActorContext actor,
    required PosPermission permission,
    int? nowEpochMs,
  }) async {
    final shop = await (db.select(db.shops)
          ..where((t) => t.id.equals(actor.shopId))
          ..limit(1))
        .getSingleOrNull();
    if (shop == null) {
      return const PosError<UserRole>(
        'Active shop record not found.',
        code: 'shopNotFound',
      );
    }

    final device = await (db.select(db.devices)
          ..where(
            (t) => t.id.equals(actor.deviceId) & t.shopId.equals(actor.shopId),
          )
          ..limit(1))
        .getSingleOrNull();
    if (device == null) {
      return const PosError<UserRole>(
        'Counter device is not registered for this shop.',
        code: 'deviceNotFound',
      );
    }

    if (actor.userId.trim().isEmpty) {
      return const PosError<UserRole>(
        'Authenticated user is required.',
        code: 'userNotAuthenticated',
      );
    }

    final user = await (db.select(db.users)
          ..where((t) => t.id.equals(actor.userId) & t.isActive.equals(true))
          ..limit(1))
        .getSingleOrNull();
    if (user == null) {
      return const PosError<UserRole>(
        'User account is inactive or not found.',
        code: 'userInactive',
      );
    }

    final membership = await (db.select(db.shopMembers)
          ..where(
            (t) =>
                t.shopId.equals(actor.shopId) &
                t.userId.equals(actor.userId) &
                t.isActive.equals(true),
          )
          ..limit(1))
        .getSingleOrNull();
    if (membership == null) {
      return const PosError<UserRole>(
        'User is not authorized for this shop.',
        code: 'unauthorized',
      );
    }

    // SEC-04: Verify a live, non-expired AUTHENTICATED session on this device
    // bound to the exact (shopId, userId) actor inside the same transaction.
    final session = await (db.select(db.authSessions)
          ..where((t) => t.deviceId.equals(actor.deviceId))
          ..limit(1))
        .getSingleOrNull();
    if (session == null ||
        session.shopId != actor.shopId ||
        session.userId != actor.userId ||
        session.sessionState != AuthSessionState.AUTHENTICATED) {
      return const PosError<UserRole>(
        'An active authenticated session is required on this device.',
        code: 'sessionNotAuthenticated',
      );
    }

    if (nowEpochMs != null && shop.inactivityLockSeconds > 0) {
      final idleMs = nowEpochMs - session.lastActivityEpochMs;
      if (idleMs >= shop.inactivityLockSeconds * 1000) {
        return const PosError<UserRole>(
          'Session locked due to inactivity. Please unlock with your PIN.',
          code: 'sessionExpired',
        );
      }
    }

    if (!RolePermissionPolicy.allows(membership.role, permission)) {
      return const PosError<UserRole>(
        'You do not have permission to perform this action.',
        code: 'unauthorized',
      );
    }

    return PosSuccess<UserRole>(membership.role);
  }

  static String? _trimOrNull(String? value) {
    if (value == null) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
