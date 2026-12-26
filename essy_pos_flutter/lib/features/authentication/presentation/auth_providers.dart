import 'dart:async';

import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/data/drift_auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/inactivity_session_service.dart';
import 'package:essy_pos_flutter/features/cashiers/data/drift_cashier_repository.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return DriftAuthRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
    credentialStore: ref.watch(secureCredentialStoreProvider),
  );
});

final cashierRepositoryProvider = Provider<CashierRepository>((ref) {
  return DriftCashierRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

final inactivitySessionServiceProvider =
    Provider<InactivitySessionService>((ref) {
  final service = InactivitySessionService(
    timeProvider: ref.watch(timeProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

@immutable
class AuthSessionControllerState {
  const AuthSessionControllerState({
    this.status = AuthSessionStatus.initializing,
    this.session,
    this.lockedUser,
    this.shopId,
    this.deviceId,
    this.isBusy = false,
    this.errorMessage,
    this.errorCode,
  });

  final AuthSessionStatus status;

  /// Non-null ONLY when [status] is [AuthSessionStatus.authenticated].
  final AuthenticatedSessionContext? session;

  /// Non-sensitive profile preview for a locked terminal (never grants access).
  final ActiveShopCashierProfile? lockedUser;

  final String? shopId;
  final String? deviceId;
  final bool isBusy;
  final String? errorMessage;
  final String? errorCode;

  bool get isAuthenticated =>
      status == AuthSessionStatus.authenticated && session != null;

  bool get isOnboardingRequired =>
      status == AuthSessionStatus.onboardingRequired;

  bool get isLocked => status == AuthSessionStatus.locked;

  bool get isUnauthenticated => status == AuthSessionStatus.unauthenticated;

  AuthSessionControllerState copyWith({
    AuthSessionStatus? status,
    AuthenticatedSessionContext? session,
    bool clearSession = false,
    ActiveShopCashierProfile? lockedUser,
    bool clearLockedUser = false,
    String? shopId,
    String? deviceId,
    bool? isBusy,
    String? errorMessage,
    String? errorCode,
    bool clearError = false,
  }) {
    return AuthSessionControllerState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      lockedUser: clearLockedUser ? null : (lockedUser ?? this.lockedUser),
      shopId: shopId ?? this.shopId,
      deviceId: deviceId ?? this.deviceId,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
    );
  }
}

/// Centralized application-level authentication & session lifecycle controller.
///
/// All identity and role values originate strictly from validated SQLite
/// records (`auth_sessions`, `shops`, `devices`, `users`, `shop_members`) —
/// never from arbitrary UI widget arguments.
class AuthSessionController extends Notifier<AuthSessionControllerState> {
  Future<void>? _inFlightInit;

  @override
  AuthSessionControllerState build() {
    _inFlightInit = null;

    // INT-02: Single consolidated bootstrap listener inside AuthSessionController.
    ref.listen(shopFoundationBootstrapProvider, (_, next) {
      next.when(
        data: (snapshot) {
          if (state.status == AuthSessionStatus.initializing &&
              _inFlightInit == null) {
            unawaited(
              initializeSession(
                shopId: snapshot.shopId,
                deviceId: snapshot.deviceId,
              ),
            );
          }
        },
        loading: () {},
        error: (_, __) {
          if (state.status == AuthSessionStatus.initializing) {
            ref.read(inactivitySessionServiceProvider).stopTracking();
            state = const AuthSessionControllerState(
              status: AuthSessionStatus.error,
              isBusy: false,
              errorMessage: 'Failed to initialize local shop database.',
              errorCode: 'storageError',
            );
          }
        },
      );
    });

    final bootstrap = ref.read(shopFoundationBootstrapProvider);
    if (bootstrap.hasValue) {
      final existingSnapshot = bootstrap.requireValue;
      Future<void>.microtask(() {
        if (state.status == AuthSessionStatus.initializing &&
            _inFlightInit == null) {
          unawaited(
            initializeSession(
              shopId: existingSnapshot.shopId,
              deviceId: existingSnapshot.deviceId,
            ),
          );
        }
      });
    } else if (bootstrap.hasError) {
      return const AuthSessionControllerState(
        status: AuthSessionStatus.error,
        isBusy: false,
        errorMessage: 'Failed to initialize local shop database.',
        errorCode: 'storageError',
      );
    }

    return const AuthSessionControllerState();
  }

  /// Restores an existing authenticated session on startup after validating:
  /// 1. Primary shop exists AND `setup_completed == 1` (otherwise `onboardingRequired`)
  /// 2. `auth_sessions` record for the local device
  /// 3. `session_state == AUTHENTICATED` and within `inactivity_lock_seconds`
  /// 4. Active `users` row
  /// 5. Active `shop_members` row for `(shop_id, user_id)`
  /// 6. Device ownership (`devices.shop_id == shop_id`)
  Future<void> initializeSession({
    String? shopId,
    String? deviceId,
  }) {
    final existing = _inFlightInit;
    if (existing != null) {
      return existing;
    }

    final future = _initializeSessionInternal(
      shopId: shopId,
      deviceId: deviceId,
    );
    _inFlightInit = future;
    return future.whenComplete(() {
      if (identical(_inFlightInit, future)) {
        _inFlightInit = null;
      }
    });
  }

  Future<void> _initializeSessionInternal({
    String? shopId,
    String? deviceId,
  }) async {
    state = state.copyWith(
      status: AuthSessionStatus.initializing,
      clearSession: true,
      isBusy: true,
      clearError: true,
    );

    try {
      final db = ref.read(essyPosDatabaseProvider);

      // INT-01: Check primary shop and setup_completed before attempting session restore.
      final ShopRow? targetShop;
      if (shopId != null && shopId.isNotEmpty) {
        targetShop = await (db.select(db.shops)
              ..where((t) => t.id.equals(shopId))
              ..limit(1))
            .getSingleOrNull();
      } else {
        targetShop = await db.getPrimaryShop();
      }

      if (targetShop == null || !targetShop.setupCompleted) {
        ref.read(inactivitySessionServiceProvider).stopTracking();
        final primaryDevice = targetShop != null
            ? await db.getPrimaryDeviceForShop(targetShop.id)
            : null;
        state = AuthSessionControllerState(
          status: AuthSessionStatus.onboardingRequired,
          shopId: targetShop?.id,
          deviceId: deviceId ?? primaryDevice?.id,
          isBusy: false,
        );
        return;
      }

      final resolvedDeviceId = (deviceId != null && deviceId.isNotEmpty)
          ? deviceId
          : (await db.getPrimaryDeviceForShop(targetShop.id))?.id;

      if (resolvedDeviceId == null || resolvedDeviceId.isEmpty) {
        ref.read(inactivitySessionServiceProvider).stopTracking();
        state = AuthSessionControllerState(
          status: AuthSessionStatus.onboardingRequired,
          shopId: targetShop.id,
          isBusy: false,
        );
        return;
      }

      final restored = await ref.read(authRepositoryProvider).restoreSession(
            shopId: targetShop.id,
            deviceId: resolvedDeviceId,
          );

      if (restored == null ||
          restored.sessionState == AuthSessionState.LOGGED_OUT) {
        ref.read(inactivitySessionServiceProvider).stopTracking();
        state = AuthSessionControllerState(
          status: AuthSessionStatus.unauthenticated,
          shopId: targetShop.id,
          deviceId: resolvedDeviceId,
          isBusy: false,
        );
        return;
      }

      if (restored.sessionState == AuthSessionState.LOCKED) {
        ref.read(inactivitySessionServiceProvider).stopTracking();
        state = AuthSessionControllerState(
          status: AuthSessionStatus.locked,
          lockedUser: _profileFromSession(restored),
          shopId: targetShop.id,
          deviceId: resolvedDeviceId,
          isBusy: false,
        );
        return;
      }

      await _activateVerifiedSession(restored);
    } on Object {
      ref.read(inactivitySessionServiceProvider).stopTracking();
      state = AuthSessionControllerState(
        status: AuthSessionStatus.error,
        shopId: state.shopId,
        deviceId: state.deviceId,
        isBusy: false,
        errorMessage: 'Failed to restore local authentication session.',
        errorCode: 'storageError',
      );
    }
  }

  /// Completes first-time offline shop + owner registration and transitions
  /// directly into an authenticated session.
  Future<PosResult<AuthenticatedSessionContext>> completeOnboarding(
    OwnerOnboardingInput input,
  ) async {
    if (state.isBusy) {
      return const PosError<AuthenticatedSessionContext>(
        'Onboarding submission is already in progress.',
        code: 'busy',
      );
    }
    state = state.copyWith(isBusy: true, clearError: true);

    final result =
        await ref.read(authRepositoryProvider).registerOwnerAndShop(input);
    switch (result) {
      case PosSuccess<AuthSessionModel>(data: final verified):
        final ctx = await _activateVerifiedSession(verified);
        return PosSuccess<AuthenticatedSessionContext>(ctx);
      case PosError<AuthSessionModel>(message: final msg, code: final code):
        state = state.copyWith(
          isBusy: false,
          errorMessage: msg,
          errorCode: code,
        );
        return PosError<AuthenticatedSessionContext>(msg, code: code);
    }
  }

  /// Authenticates [userId] offline using PBKDF2-HMAC-SHA256 on a worker isolate.
  Future<PosResult<AuthenticatedSessionContext>> authenticateWithPin({
    required String userId,
    required String pin,
  }) async {
    final binding = await _resolveDeviceBinding(
      shopId: state.shopId,
      deviceId: state.deviceId,
    );
    if (binding == null) {
      const err = PosError<AuthenticatedSessionContext>(
        'Local shop device is not initialized.',
        code: 'shopNotFound',
      );
      state = state.copyWith(
        status: AuthSessionStatus.unauthenticated,
        clearSession: true,
        isBusy: false,
        errorMessage: err.message,
        errorCode: err.code,
      );
      return err;
    }

    state = state.copyWith(
      shopId: binding.shopId,
      deviceId: binding.deviceId,
      isBusy: true,
      clearError: true,
    );

    final result = await ref.read(authRepositoryProvider).authenticateByPin(
          shopId: binding.shopId,
          deviceId: binding.deviceId,
          userId: userId,
          pin: pin,
        );

    switch (result) {
      case PosSuccess<AuthSessionModel>(data: final verified):
        final ctx = await _activateVerifiedSession(verified);
        return PosSuccess<AuthenticatedSessionContext>(ctx);
      case PosError<AuthSessionModel>(message: final msg, code: final code):
        state = state.copyWith(
          isBusy: false,
          errorMessage: msg,
          errorCode: code,
        );
        return PosError<AuthenticatedSessionContext>(msg, code: code);
    }
  }

  /// Unlocks a locked session via PIN authentication without deleting carts.
  Future<PosResult<AuthenticatedSessionContext>> unlockWithPin({
    required String pin,
    String? userId,
  }) {
    final targetUserId = userId ?? state.lockedUser?.userId;
    if (targetUserId == null || targetUserId.trim().isEmpty) {
      return Future<PosResult<AuthenticatedSessionContext>>.value(
        const PosError<AuthenticatedSessionContext>(
          'Select a cashier account to unlock.',
          code: 'userNotFound',
        ),
      );
    }
    return authenticateWithPin(userId: targetUserId, pin: pin);
  }

  /// Switches the active cashier on the local device after verifying
  /// [targetUserId]'s PIN and active shop membership.
  ///
  /// Preserves every cashier's `cart_draft_items` and `checkout_sessions`.
  /// If authentication fails, the current authenticated session stays intact.
  Future<PosResult<AuthenticatedSessionContext>> switchCashier({
    required String targetUserId,
    required String pin,
  }) async {
    final binding = await _resolveDeviceBinding(
      shopId: state.shopId,
      deviceId: state.deviceId,
    );
    if (binding == null) {
      const err = PosError<AuthenticatedSessionContext>(
        'Local shop device is not initialized.',
        code: 'shopNotFound',
      );
      state = state.copyWith(
        errorMessage: err.message,
        errorCode: err.code,
      );
      return err;
    }

    state = state.copyWith(isBusy: true, clearError: true);

    final result = await ref.read(authRepositoryProvider).switchCashier(
          shopId: binding.shopId,
          deviceId: binding.deviceId,
          targetUserId: targetUserId,
          pin: pin,
        );

    switch (result) {
      case PosSuccess<AuthSessionModel>(data: final verified):
        final ctx = await _activateVerifiedSession(verified);
        return PosSuccess<AuthenticatedSessionContext>(ctx);
      case PosError<AuthSessionModel>(message: final msg, code: final code):
        state = state.copyWith(
          isBusy: false,
          errorMessage: msg,
          errorCode: code,
        );
        return PosError<AuthenticatedSessionContext>(msg, code: code);
    }
  }

  /// Locks the local session in SQLite and memory without clearing carts.
  Future<void> lockSession() async {
    ref.read(inactivitySessionServiceProvider).stopTracking();

    final currentSession = state.session;
    final shopId = currentSession?.shopId ?? state.shopId;
    final deviceId = currentSession?.deviceId ?? state.deviceId;
    final lockedProfile = currentSession != null
        ? ActiveShopCashierProfile(
            userId: currentSession.userId,
            shopId: currentSession.shopId,
            fullName: currentSession.userFullName,
            phoneOrUsername: currentSession.phoneOrUsername,
            role: currentSession.role,
          )
        : state.lockedUser;

    if (shopId != null && deviceId != null) {
      await ref.read(authRepositoryProvider).lockSession(
            shopId: shopId,
            deviceId: deviceId,
          );
    }

    state = AuthSessionControllerState(
      status: AuthSessionStatus.locked,
      session: null,
      lockedUser: lockedProfile,
      shopId: shopId,
      deviceId: deviceId,
      isBusy: false,
    );
  }

  /// Logs out the local session, clears the secure-storage cashier marker, and
  /// preserves unfinished carts in SQLite for future sign-in.
  Future<void> logout() async {
    ref.read(inactivitySessionServiceProvider).stopTracking();

    final shopId = state.session?.shopId ?? state.shopId;
    final deviceId = state.session?.deviceId ?? state.deviceId;

    if (shopId != null && deviceId != null) {
      await ref.read(authRepositoryProvider).logoutSession(
            shopId: shopId,
            deviceId: deviceId,
          );
    }

    state = AuthSessionControllerState(
      status: AuthSessionStatus.unauthenticated,
      session: null,
      lockedUser: null,
      shopId: shopId,
      deviceId: deviceId,
      isBusy: false,
    );
  }

  /// Records user activity, updating SQLite throttled by [InactivitySessionService].
  Future<bool> recordUserActivity() async {
    final current = state.session;
    if (!state.isAuthenticated || current == null) {
      return false;
    }
    final persisted =
        await ref.read(inactivitySessionServiceProvider).recordActivity();
    if (state.isAuthenticated && state.session != null) {
      final now = ref.read(timeProvider).nowEpochMs();
      state = state.copyWith(
        session: state.session!.withLastActivity(now),
      );
    }
    return persisted;
  }

  /// Persists the exact last-activity timestamp when the app enters the
  /// background (`AppLifecycleState.paused`) without periodic SQLite writes.
  Future<bool> persistActivityOnPause() async {
    final current = state.session;
    if (!state.isAuthenticated || current == null) {
      return false;
    }
    final persisted =
        await ref.read(inactivitySessionServiceProvider).flushActivityNow();
    if (persisted && state.isAuthenticated && state.session != null) {
      final now = ref.read(timeProvider).nowEpochMs();
      state = state.copyWith(
        session: state.session!.withLastActivity(now),
      );
    }
    return persisted;
  }

  /// Evaluates inactivity timeout immediately (e.g. on lifecycle resume).
  Future<bool> checkInactivityNow() {
    return ref.read(inactivitySessionServiceProvider).checkInactivityNow();
  }

  Future<AuthenticatedSessionContext> _activateVerifiedSession(
    AuthSessionModel verified,
  ) async {
    final ctx = AuthenticatedSessionContext.fromVerifiedSession(verified);
    state = AuthSessionControllerState(
      status: AuthSessionStatus.authenticated,
      session: ctx,
      lockedUser: _profileFromSession(verified),
      shopId: ctx.shopId,
      deviceId: ctx.deviceId,
      isBusy: false,
    );

    await ref.read(inactivitySessionServiceProvider).startTracking(
          inactivityLockSeconds: ctx.inactivityLockSeconds,
          lastActivityEpochMs: ctx.lastActivityEpochMs,
          onLockRequired: lockSession,
          onPersistActivity: () =>
              ref.read(authRepositoryProvider).touchSessionActivity(
                    shopId: ctx.shopId,
                    deviceId: ctx.deviceId,
                  ),
        );
    return ctx;
  }

  Future<({String shopId, String deviceId})?> _resolveDeviceBinding({
    String? shopId,
    String? deviceId,
  }) async {
    if (shopId != null &&
        shopId.isNotEmpty &&
        deviceId != null &&
        deviceId.isNotEmpty) {
      return (shopId: shopId, deviceId: deviceId);
    }
    final snapshot =
        await ref.read(essyPosDatabaseProvider).loadFoundationSnapshot();
    if (snapshot == null) {
      return null;
    }
    return (shopId: snapshot.shopId, deviceId: snapshot.deviceId);
  }

  static ActiveShopCashierProfile _profileFromSession(AuthSessionModel s) {
    return ActiveShopCashierProfile(
      userId: s.userId,
      shopId: s.shopId,
      fullName: s.userFullName,
      phoneOrUsername: s.phoneOrUsername,
      role: s.role,
    );
  }
}

final authSessionControllerProvider =
    NotifierProvider<AuthSessionController, AuthSessionControllerState>(
  AuthSessionController.new,
);

/// Single source of truth for the live, verified application session context.
///
/// Returns `null` whenever the session is initializing, unauthenticated, locked,
/// or in an error state.
final authenticatedSessionContextProvider =
    Provider<AuthenticatedSessionContext?>((ref) {
  final authState = ref.watch(authSessionControllerProvider);
  return authState.isAuthenticated ? authState.session : null;
});

/// Convenience RBAC check derived strictly from [authenticatedSessionContextProvider].
final hasPermissionProvider =
    Provider.family<bool, PosPermission>((ref, permission) {
  final session = ref.watch(authenticatedSessionContextProvider);
  return session?.hasPermission(permission) ?? false;
});

/// Loads active staff profiles (without `pinHash`) for the current local shop
/// to display on the offline login screen.
final activeShopCashiersProvider =
    FutureProvider<List<ActiveShopCashierProfile>>((ref) async {
  final shopId = ref.watch(
    authSessionControllerProvider.select((s) => s.shopId),
  );
  if (shopId == null || shopId.isEmpty) {
    return const <ActiveShopCashierProfile>[];
  }
  return ref
      .watch(authRepositoryProvider)
      .listActiveShopCashiers(shopId: shopId);
});

/// Loads the display name of the local shop for pre-auth screens (`/login`).
final authShopNameProvider = FutureProvider<String?>((ref) async {
  final shopId = ref.watch(
    authSessionControllerProvider.select((s) => s.shopId),
  );
  final db = ref.watch(essyPosDatabaseProvider);
  if (shopId != null && shopId.isNotEmpty) {
    final row = await (db.select(db.shops)
          ..where((t) => t.id.equals(shopId))
          ..limit(1))
        .getSingleOrNull();
    return row?.name;
  }
  return (await db.getPrimaryShop())?.name;
});
