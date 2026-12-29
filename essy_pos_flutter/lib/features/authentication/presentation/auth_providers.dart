import 'dart:async';

import 'package:drift/drift.dart' show InsertMode;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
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
  int _transitionEpoch = 0;

  @override
  AuthSessionControllerState build() {
    _inFlightInit = null;
    _transitionEpoch = 0;

    // INT-02 & AUDIT-01: Single consolidated bootstrap listener inside AuthSessionController.
    ref.listen(shopFoundationBootstrapProvider, (_, next) {
      next.when(
        data: (snapshot) {
          if (state.status == AuthSessionStatus.initializing &&
              _inFlightInit == null &&
              _transitionEpoch == 0) {
            unawaited(
              initializeSession(
                shopId: snapshot?.shopId,
                deviceId: snapshot?.deviceId,
              ),
            );
          }
        },
        loading: () {},
        error: (_, __) {
          if (state.status == AuthSessionStatus.initializing &&
              _transitionEpoch == 0) {
            _transitionEpoch++;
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
      final existingSnapshot = bootstrap.valueOrNull;
      Future<void>.microtask(() {
        if (state.status == AuthSessionStatus.initializing &&
            _inFlightInit == null &&
            _transitionEpoch == 0) {
          unawaited(
            initializeSession(
              shopId: existingSnapshot?.shopId,
              deviceId: existingSnapshot?.deviceId,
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
    final epoch = ++_transitionEpoch;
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
      if (epoch != _transitionEpoch) {
        return;
      }

      if (targetShop == null || !targetShop.setupCompleted) {
        ref.read(inactivitySessionServiceProvider).stopTracking();
        final primaryDevice = targetShop != null
            ? await db.getPrimaryDeviceForShop(targetShop.id)
            : null;
        if (epoch != _transitionEpoch) {
          return;
        }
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
      if (epoch != _transitionEpoch) {
        return;
      }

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
      if (epoch != _transitionEpoch) {
        return;
      }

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

      await _activateVerifiedSession(restored, expectedEpoch: epoch);
    } on Object {
      if (epoch != _transitionEpoch) {
        return;
      }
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

  /// AUDIT-02: Refreshes shop name and inactivity lock duration in place on
  /// the live authenticated session without clearing authentication or flashing `/splash`.
  Future<void> refreshActiveSessionMetadata() async {
    final current = state.session;
    if (!state.isAuthenticated || current == null) {
      return;
    }
    final capturedEpoch = _transitionEpoch;
    try {
      final db = ref.read(essyPosDatabaseProvider);
      final shop = await (db.select(db.shops)
            ..where((t) => t.id.equals(current.shopId))
            ..limit(1))
          .getSingleOrNull();
      if (shop == null ||
          capturedEpoch != _transitionEpoch ||
          !state.isAuthenticated ||
          state.session == null) {
        return;
      }

      final updatedSession = state.session!.withShopMetadata(
        shopName: shop.name,
        inactivityLockSeconds: shop.inactivityLockSeconds,
      );
      state = state.copyWith(session: updatedSession);

      await ref.read(inactivitySessionServiceProvider).startTracking(
            inactivityLockSeconds: updatedSession.inactivityLockSeconds,
            lastActivityEpochMs: updatedSession.lastActivityEpochMs,
            onLockRequired: lockSession,
            onPersistActivity: () =>
                ref.read(authRepositoryProvider).touchSessionActivity(
                      shopId: updatedSession.shopId,
                      deviceId: updatedSession.deviceId,
                    ),
          );
    } on Object {
      // Preserve live authenticated session if metadata refresh fails transiently.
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
    final epoch = ++_transitionEpoch;
    state = state.copyWith(isBusy: true, clearError: true);

    final result =
        await ref.read(authRepositoryProvider).registerOwnerAndShop(input);
    if (epoch != _transitionEpoch) {
      if (result is PosSuccess<AuthSessionModel>) {
        await _reconcileAuthoritativeSessionToDb(
          fallbackShopId: result.data.shopId,
          fallbackDeviceId: result.data.deviceId,
        );
      }
      return const PosError<AuthenticatedSessionContext>(
        'Session state changed during onboarding.',
        code: 'staleTransition',
      );
    }
    switch (result) {
      case PosSuccess<AuthSessionModel>(data: final verified):
        final ctx =
            await _activateVerifiedSession(verified, expectedEpoch: epoch);
        ref.invalidate(shopFoundationBootstrapProvider);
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
    final epoch = ++_transitionEpoch;
    ({String shopId, String deviceId})? binding;
    final currentShopId = state.shopId;
    final currentDeviceId = state.deviceId;
    if (currentShopId != null &&
        currentShopId.isNotEmpty &&
        currentDeviceId != null &&
        currentDeviceId.isNotEmpty) {
      binding = (shopId: currentShopId, deviceId: currentDeviceId);
    } else {
      binding = await _resolveDeviceBinding(
        shopId: currentShopId,
        deviceId: currentDeviceId,
      );
      if (epoch != _transitionEpoch) {
        return const PosError<AuthenticatedSessionContext>(
          'Session state changed during authentication.',
          code: 'staleTransition',
        );
      }
    }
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

    // AUDIT-03: If a newer transition (e.g., lock, logout, or newer login/switch)
    // superseded this attempt while PBKDF2 was running, discard stale state AND
    // reconcile SQLite auth_sessions to the authoritative newer state!
    if (epoch != _transitionEpoch) {
      if (result is PosSuccess<AuthSessionModel>) {
        await _reconcileAuthoritativeSessionToDb(
          fallbackShopId: binding.shopId,
          fallbackDeviceId: binding.deviceId,
        );
      }
      return const PosError<AuthenticatedSessionContext>(
        'Session state changed during authentication.',
        code: 'staleTransition',
      );
    }

    switch (result) {
      case PosSuccess<AuthSessionModel>(data: final verified):
        final ctx =
            await _activateVerifiedSession(verified, expectedEpoch: epoch);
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
    final epoch = ++_transitionEpoch;
    final binding = await _resolveDeviceBinding(
      shopId: state.shopId,
      deviceId: state.deviceId,
    );
    if (epoch != _transitionEpoch) {
      return const PosError<AuthenticatedSessionContext>(
        'Session state changed during cashier switch.',
        code: 'staleTransition',
      );
    }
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

    if (epoch != _transitionEpoch) {
      if (result is PosSuccess<AuthSessionModel>) {
        await _reconcileAuthoritativeSessionToDb(
          fallbackShopId: binding.shopId,
          fallbackDeviceId: binding.deviceId,
        );
      }
      return const PosError<AuthenticatedSessionContext>(
        'Session state changed during cashier switch.',
        code: 'staleTransition',
      );
    }

    switch (result) {
      case PosSuccess<AuthSessionModel>(data: final verified):
        final ctx =
            await _activateVerifiedSession(verified, expectedEpoch: epoch);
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
    final epoch = ++_transitionEpoch;
    ref.read(inactivitySessionServiceProvider).stopTracking();

    final currentSession = state.session;
    var shopId = currentSession?.shopId ?? state.shopId;
    var deviceId = currentSession?.deviceId ?? state.deviceId;
    final lockedProfile = currentSession != null
        ? ActiveShopCashierProfile(
            userId: currentSession.userId,
            shopId: currentSession.shopId,
            fullName: currentSession.userFullName,
            phoneOrUsername: currentSession.phoneOrUsername,
            role: currentSession.role,
          )
        : state.lockedUser;

    state = AuthSessionControllerState(
      status: AuthSessionStatus.locked,
      session: null,
      lockedUser: lockedProfile,
      shopId: shopId,
      deviceId: deviceId,
      isBusy: false,
    );

    if (shopId == null || deviceId == null) {
      final binding = await _resolveDeviceBinding(
        shopId: shopId,
        deviceId: deviceId,
      );
      shopId = binding?.shopId;
      deviceId = binding?.deviceId;
      if (epoch == _transitionEpoch && shopId != null && deviceId != null) {
        state = state.copyWith(shopId: shopId, deviceId: deviceId);
      }
    }

    if (shopId != null && deviceId != null) {
      await ref.read(authRepositoryProvider).lockSession(
            shopId: shopId,
            deviceId: deviceId,
          );
      if (epoch != _transitionEpoch) {
        await _reconcileAuthoritativeSessionToDb(
          fallbackShopId: shopId,
          fallbackDeviceId: deviceId,
        );
      }
    }
  }

  /// Logs out the local session, clears the secure-storage cashier marker, and
  /// preserves unfinished carts in SQLite for future sign-in.
  Future<void> logout() async {
    final epoch = ++_transitionEpoch;
    ref.read(inactivitySessionServiceProvider).stopTracking();

    var shopId = state.session?.shopId ?? state.shopId;
    var deviceId = state.session?.deviceId ?? state.deviceId;

    state = AuthSessionControllerState(
      status: AuthSessionStatus.unauthenticated,
      session: null,
      lockedUser: null,
      shopId: shopId,
      deviceId: deviceId,
      isBusy: false,
    );

    if (shopId == null || deviceId == null) {
      final binding = await _resolveDeviceBinding(
        shopId: shopId,
        deviceId: deviceId,
      );
      shopId = binding?.shopId;
      deviceId = binding?.deviceId;
      if (epoch == _transitionEpoch && shopId != null && deviceId != null) {
        state = state.copyWith(shopId: shopId, deviceId: deviceId);
      }
    }

    if (shopId != null && deviceId != null) {
      await ref.read(authRepositoryProvider).logoutSession(
            shopId: shopId,
            deviceId: deviceId,
          );
      if (epoch != _transitionEpoch) {
        await _reconcileAuthoritativeSessionToDb(
          fallbackShopId: shopId,
          fallbackDeviceId: deviceId,
        );
      }
    }
  }

  /// Records user activity, immediately resetting the in-memory inactivity
  /// timer in [InactivitySessionService] while throttling SQLite writes (15s).
  ///
  /// Only updates [state.session.lastActivityEpochMs] when activity is actually
  /// persisted so routine pointer taps never trigger unnecessary Riverpod
  /// rebuilds or stream re-subscriptions across the app.
  Future<bool> recordUserActivity() async {
    final current = state.session;
    if (!state.isAuthenticated || current == null) {
      return false;
    }
    final inactivityService = ref.read(inactivitySessionServiceProvider);
    final persisted = await inactivityService.recordActivity();
    if (persisted && state.isAuthenticated && state.session != null) {
      final persistedAt = inactivityService.lastPersistedActivityEpochMs;
      if (state.session!.lastActivityEpochMs != persistedAt) {
        state = state.copyWith(
          session: state.session!.withLastActivity(persistedAt),
        );
      }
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
    AuthSessionModel verified, {
    int? expectedEpoch,
  }) async {
    final ctx = AuthenticatedSessionContext.fromVerifiedSession(verified);
    if (expectedEpoch != null && expectedEpoch != _transitionEpoch) {
      await _reconcileAuthoritativeSessionToDb(
        fallbackShopId: ctx.shopId,
        fallbackDeviceId: ctx.deviceId,
      );
      return ctx;
    }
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

  /// Reconciles SQLite `auth_sessions` and the secure-storage cashier marker
  /// to match the authoritative in-memory [state] whenever a stale async
  /// transition completes out-of-order after a newer transition.
  Future<void> _reconcileAuthoritativeSessionToDb({
    required String fallbackShopId,
    required String fallbackDeviceId,
  }) async {
    final current = state;
    final shopId = current.session?.shopId ?? current.shopId ?? fallbackShopId;
    final deviceId =
        current.session?.deviceId ?? current.deviceId ?? fallbackDeviceId;
    if (shopId.isEmpty || deviceId.isEmpty) {
      return;
    }

    final authRepo = ref.read(authRepositoryProvider);
    switch (current.status) {
      case AuthSessionStatus.locked:
        await authRepo.lockSession(shopId: shopId, deviceId: deviceId);
        return;
      case AuthSessionStatus.unauthenticated:
        await authRepo.logoutSession(shopId: shopId, deviceId: deviceId);
        return;
      case AuthSessionStatus.authenticated:
        final active = current.session;
        if (active == null) {
          return;
        }
        final db = ref.read(essyPosDatabaseProvider);
        await db.into(db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: active.deviceId,
                shopId: active.shopId,
                userId: active.userId,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: active.lastActivityEpochMs,
                authenticatedAtEpochMs: active.authenticatedAtEpochMs,
                updatedAtEpochMs: ref.read(timeProvider).nowEpochMs(),
              ),
              mode: InsertMode.insertOrReplace,
            );
        await ref.read(secureCredentialStoreProvider).writeSecret(
              key: PlatformSecureCredentialStore.activeCashierUserIdKey,
              value: active.userId,
            );
        return;
      case AuthSessionStatus.initializing:
      case AuthSessionStatus.onboardingRequired:
      case AuthSessionStatus.error:
        return;
    }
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
  final role = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.role),
  );
  return role != null && RolePermissionPolicy.allows(role, permission);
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
