import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Public, non-sensitive shop settings view model (never exposes internal DB IDs).
@immutable
class ShopSettingsViewModel {
  const ShopSettingsViewModel({
    required this.shopName,
    this.phone,
    required this.inactivityLockSeconds,
  });

  final String shopName;
  final String? phone;
  final int inactivityLockSeconds;
}

/// Loads current shop settings scoped strictly to [authenticatedSessionContextProvider].
final currentShopSettingsProvider =
    FutureProvider<ShopSettingsViewModel?>((ref) async {
  final shopId = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.shopId),
  );
  if (shopId == null) {
    return null;
  }
  final db = ref.watch(essyPosDatabaseProvider);
  final shop = await (db.select(db.shops)
        ..where((t) => t.id.equals(shopId))
        ..limit(1))
      .getSingleOrNull();
  if (shop == null) {
    return null;
  }
  return ShopSettingsViewModel(
    shopName: shop.name,
    phone: shop.phone,
    inactivityLockSeconds: shop.inactivityLockSeconds,
  );
});

@immutable
class ShopSettingsControllerState {
  const ShopSettingsControllerState({
    this.isSubmitting = false,
  });

  final bool isSubmitting;
}

/// Manages OWNER-authorized offline shop settings updates via [AuthRepository].
class ShopSettingsController extends Notifier<ShopSettingsControllerState> {
  @override
  ShopSettingsControllerState build() {
    ref.watch(
      authenticatedSessionContextProvider.select(
        (s) => s == null ? null : (s.shopId, s.userId, s.deviceId),
      ),
    );
    return const ShopSettingsControllerState();
  }

  Future<PosResult<void>> saveSettings({
    required String shopName,
    String? phone,
    required int inactivityLockSeconds,
  }) async {
    if (state.isSubmitting) {
      return const PosError<void>(
        'Settings update is already in progress.',
        code: 'busy',
      );
    }
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return const PosError<void>(
        'An active authenticated session is required.',
        code: 'sessionNotAuthenticated',
      );
    }

    state = const ShopSettingsControllerState(isSubmitting: true);
    try {
      final result = await ref.read(authRepositoryProvider).updateShopSettings(
            actor: session.toActorContext(),
            input: UpdateShopSettingsInput(
              shopName: shopName,
              phone: phone ?? '',
              inactivityLockSeconds: inactivityLockSeconds,
            ),
          );
      if (result is PosSuccess<void>) {
        ref.invalidate(currentShopSettingsProvider);
        ref.invalidate(authShopNameProvider);
        ref.invalidate(shopFoundationBootstrapProvider);
        // AUDIT-02: Update active session metadata and inactivity timeout in place
        // without clearing the authenticated session or flashing /splash.
        await ref
            .read(authSessionControllerProvider.notifier)
            .refreshActiveSessionMetadata();
      }
      return result;
    } finally {
      state = const ShopSettingsControllerState(isSubmitting: false);
    }
  }
}

final shopSettingsControllerProvider =
    NotifierProvider<ShopSettingsController, ShopSettingsControllerState>(
  ShopSettingsController.new,
);
