import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/credential_hasher.dart';
import 'package:essy_pos_flutter/features/authentication/data/drift_auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_models.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_repository.dart';
import 'package:uuid/uuid.dart';

/// OWNER-authorized Drift/SQLite implementation of [CashierRepository].
///
/// Enforces `PosPermission.manageCashiers`, strict shop isolation, salted
/// PBKDF2 PIN hashing, and last-active-OWNER protection inside SQLite transactions.
class DriftCashierRepository implements CashierRepository {
  DriftCashierRepository({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Uuid? uuid,
  })  : _db = database,
        _timeProvider = timeProvider,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final Uuid _uuid;

  @override
  Future<PosResult<List<CashierAccountModel>>> listShopCashiers({
    required AuthActorContext actor,
  }) async {
    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: actor,
          permission: PosPermission.manageCashiers,
          nowEpochMs: _timeProvider.nowEpochMs(),
        );
        if (auth is PosError<UserRole>) {
          return PosError<List<CashierAccountModel>>(
            auth.message,
            code: auth.code,
          );
        }

        final rows = await _db.customSelect(
          '''
          SELECT
            sm.id AS membership_id,
            sm.shop_id,
            sm.user_id,
            u.full_name,
            u.phone_or_username,
            sm.role,
            u.is_active AS user_is_active,
            sm.is_active AS member_is_active,
            u.failed_pin_attempts,
            u.pin_locked_until_epoch_ms,
            u.pin_updated_at_epoch_ms,
            sm.created_at_epoch_ms
          FROM shop_members sm
          INNER JOIN users u ON u.id = sm.user_id
          WHERE sm.shop_id = ?1
          ORDER BY CASE sm.role WHEN 'OWNER' THEN 0 WHEN 'MANAGER' THEN 1 ELSE 2 END, u.full_name ASC
          ''',
          variables: [Variable.withString(actor.shopId)],
          readsFrom: {_db.shopMembers, _db.users},
        ).get();

        return PosSuccess<List<CashierAccountModel>>(
          rows.map(_mapRow).toList(growable: false),
        );
      });
    } on Object {
      return const PosError<List<CashierAccountModel>>(
        'Could not load shop staff accounts.',
        code: 'storageError',
      );
    }
  }

  @override
  Future<PosResult<CashierAccountModel>> createCashier({
    required AuthActorContext actor,
    required CreateCashierInput input,
  }) async {
    final fullName = input.fullName.trim();
    final username = input.phoneOrUsername.trim().toLowerCase();
    if (fullName.isEmpty || username.isEmpty) {
      return const PosError<CashierAccountModel>(
        'Full name and username/phone are required.',
        code: 'invalidInput',
      );
    }
    if (!PinFormatValidator.isValidPin(input.pin)) {
      return const PosError<CashierAccountModel>(
        'PIN must be 4 to 6 numeric digits.',
        code: 'invalidPinFormat',
      );
    }

    // Hash PIN off the UI isolate outside the SQLite write transaction.
    final pinHash = await CredentialHasher.hashSecretAsync(input.pin);
    final now = _timeProvider.nowEpochMs();
    final userId = _uuid.v4();
    final membershipId = _uuid.v4();

    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: actor,
          permission: PosPermission.manageCashiers,
          nowEpochMs: _timeProvider.nowEpochMs(),
        );
        if (auth is PosError<UserRole>) {
          return PosError<CashierAccountModel>(auth.message, code: auth.code);
        }

        final dup = await (_db.select(_db.users)
              ..where((t) => t.phoneOrUsername.equals(username))
              ..limit(1))
            .getSingleOrNull();
        if (dup != null) {
          return const PosError<CashierAccountModel>(
            'Username or phone number is already in use.',
            code: 'duplicateUsername',
          );
        }

        await _db.into(_db.users).insert(
              UsersCompanion.insert(
                id: userId,
                fullName: fullName,
                phoneOrUsername: username,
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
                shopId: actor.shopId,
                userId: userId,
                role: input.role,
                isActive: const Value(true),
                createdAtEpochMs: now,
              ),
            );

        return PosSuccess<CashierAccountModel>(
          CashierAccountModel(
            membershipId: membershipId,
            shopId: actor.shopId,
            userId: userId,
            fullName: fullName,
            phoneOrUsername: username,
            role: input.role,
            isUserActive: true,
            isMembershipActive: true,
            failedPinAttempts: 0,
            pinUpdatedAtEpochMs: now,
            createdAtEpochMs: now,
          ),
        );
      });
    } on Object {
      return const PosError<CashierAccountModel>(
        'Could not create cashier account.',
        code: 'storageError',
      );
    }
  }

  @override
  Future<PosResult<CashierAccountModel>> updateCashier({
    required AuthActorContext actor,
    required UpdateCashierInput input,
  }) async {
    if (input.fullName != null && input.fullName!.trim().isEmpty) {
      return const PosError<CashierAccountModel>(
        'Full name cannot be empty.',
        code: 'invalidInput',
      );
    }

    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: actor,
          permission: PosPermission.manageCashiers,
          nowEpochMs: _timeProvider.nowEpochMs(),
        );
        if (auth is PosError<UserRole>) {
          return PosError<CashierAccountModel>(auth.message, code: auth.code);
        }

        final targetMember = await (_db.select(_db.shopMembers)
              ..where(
                (t) =>
                    t.shopId.equals(actor.shopId) &
                    t.userId.equals(input.targetUserId),
              )
              ..limit(1))
            .getSingleOrNull();
        if (targetMember == null) {
          return const PosError<CashierAccountModel>(
            'Cashier membership not found in this shop.',
            code: 'membershipNotFound',
          );
        }

        final targetUser = await (_db.select(_db.users)
              ..where((t) => t.id.equals(input.targetUserId))
              ..limit(1))
            .getSingleOrNull();
        if (targetUser == null) {
          return const PosError<CashierAccountModel>(
            'Cashier user record not found.',
            code: 'userNotFound',
          );
        }

        final nextRole = input.role ?? targetMember.role;
        final nextActive = input.isActive ?? targetMember.isActive;

        // Last-owner protection: never allow demoting or deactivating the last active OWNER.
        final wasActiveOwner = targetMember.role == UserRole.OWNER &&
            targetMember.isActive &&
            targetUser.isActive;
        final willStillBeActiveOwner = nextRole == UserRole.OWNER && nextActive;

        if (wasActiveOwner && !willStillBeActiveOwner) {
          final activeOwners = await _db.customSelect(
            '''
            SELECT COUNT(*) AS cnt
            FROM shop_members sm
            INNER JOIN users u ON u.id = sm.user_id
            WHERE sm.shop_id = ?1
              AND sm.role = 'OWNER'
              AND sm.is_active = 1
              AND u.is_active = 1
            ''',
            variables: [Variable.withString(actor.shopId)],
            readsFrom: {_db.shopMembers, _db.users},
          ).getSingle();
          if (activeOwners.read<int>('cnt') <= 1) {
            return const PosError<CashierAccountModel>(
              'Cannot deactivate or demote the last active shop owner.',
              code: 'lastOwnerProtected',
            );
          }
        }

        // Update profile name on `users` if requested, but scope activation/deactivation
        // strictly to `shop_members` so deactivating a cashier in one shop never
        // revokes their active membership in another shop.
        if (input.fullName != null) {
          await (_db.update(_db.users)
                ..where((t) => t.id.equals(input.targetUserId)))
              .write(
            UsersCompanion(
              fullName: Value(input.fullName!.trim()),
            ),
          );
        }

        if (input.role != null || input.isActive != null) {
          await (_db.update(_db.shopMembers)
                ..where(
                  (t) =>
                      t.id.equals(targetMember.id) &
                      t.shopId.equals(actor.shopId),
                ))
              .write(
            ShopMembersCompanion(
              role: Value(nextRole),
              isActive: Value(nextActive),
            ),
          );
        }

        final updated = await _db.customSelect(
          '''
          SELECT
            sm.id AS membership_id,
            sm.shop_id,
            sm.user_id,
            u.full_name,
            u.phone_or_username,
            sm.role,
            u.is_active AS user_is_active,
            sm.is_active AS member_is_active,
            u.failed_pin_attempts,
            u.pin_locked_until_epoch_ms,
            u.pin_updated_at_epoch_ms,
            sm.created_at_epoch_ms
          FROM shop_members sm
          INNER JOIN users u ON u.id = sm.user_id
          WHERE sm.shop_id = ?1 AND sm.user_id = ?2
          LIMIT 1
          ''',
          variables: [
            Variable.withString(actor.shopId),
            Variable.withString(input.targetUserId),
          ],
          readsFrom: {_db.shopMembers, _db.users},
        ).getSingle();

        return PosSuccess<CashierAccountModel>(_mapRow(updated));
      });
    } on Object {
      return const PosError<CashierAccountModel>(
        'Could not update cashier account.',
        code: 'storageError',
      );
    }
  }

  @override
  Future<PosResult<void>> resetCashierPin({
    required AuthActorContext actor,
    required ResetCashierPinInput input,
  }) async {
    if (!PinFormatValidator.isValidPin(input.newPin)) {
      return const PosError<void>(
        'PIN must be 4 to 6 numeric digits.',
        code: 'invalidPinFormat',
      );
    }

    final newHash = await CredentialHasher.hashSecretAsync(input.newPin);
    final now = _timeProvider.nowEpochMs();

    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: actor,
          permission: PosPermission.manageCashiers,
          nowEpochMs: _timeProvider.nowEpochMs(),
        );
        if (auth is PosError<UserRole>) {
          return PosError<void>(auth.message, code: auth.code);
        }

        final targetMember = await (_db.select(_db.shopMembers)
              ..where(
                (t) =>
                    t.shopId.equals(actor.shopId) &
                    t.userId.equals(input.targetUserId),
              )
              ..limit(1))
            .getSingleOrNull();
        if (targetMember == null) {
          return const PosError<void>(
            'Cashier membership not found in this shop.',
            code: 'membershipNotFound',
          );
        }

        await (_db.update(_db.users)
              ..where((t) => t.id.equals(input.targetUserId)))
            .write(
          UsersCompanion(
            pinHash: Value(newHash),
            failedPinAttempts: const Value(0),
            pinLockedUntilEpochMs: const Value(null),
            pinUpdatedAtEpochMs: Value(now),
          ),
        );
        return const PosSuccess<void>(null);
      });
    } on Object {
      return const PosError<void>(
        'Could not reset cashier PIN.',
        code: 'storageError',
      );
    }
  }

  static CashierAccountModel _mapRow(QueryRow row) {
    return CashierAccountModel(
      membershipId: row.read<String>('membership_id'),
      shopId: row.read<String>('shop_id'),
      userId: row.read<String>('user_id'),
      fullName: row.read<String>('full_name'),
      phoneOrUsername: row.read<String>('phone_or_username'),
      role: UserRole.fromWire(row.read<String>('role')),
      isUserActive: row.read<bool>('user_is_active'),
      isMembershipActive: row.read<bool>('member_is_active'),
      failedPinAttempts: row.read<int>('failed_pin_attempts'),
      pinLockedUntilEpochMs: row.readNullable<int>('pin_locked_until_epoch_ms'),
      pinUpdatedAtEpochMs: row.readNullable<int>('pin_updated_at_epoch_ms'),
      createdAtEpochMs: row.read<int>('created_at_epoch_ms'),
    );
  }
}
