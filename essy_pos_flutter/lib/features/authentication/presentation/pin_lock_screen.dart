import 'dart:async';

import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_error_localizer.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/pin_keypad_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Offline counter lock screen (`/lock`) preserving unfinished carts and
/// checkout recovery sessions while requiring PIN unlock.
class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key});

  static const Key screenKey = Key('auth_lock_screen');
  static const Key cashierNameKey = Key('lock_cashier_name');
  static const Key cartSavedNoticeKey = Key('lock_cart_saved_notice');
  static const Key errorBannerKey = Key('lock_error_banner');
  static const Key switchCashierButtonKey = Key('lock_switch_cashier_button');

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  String _pin = '';
  bool _isSubmitting = false;
  String? _errorCode;
  int _lockoutRemainingSeconds = 0;
  Timer? _lockoutTimer;

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }

  void _startLockoutCountdown(int seconds) {
    _lockoutTimer?.cancel();
    if (seconds <= 0) {
      setState(() => _lockoutRemainingSeconds = 0);
      return;
    }
    setState(() => _lockoutRemainingSeconds = seconds);
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockoutRemainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _lockoutRemainingSeconds = 0;
          if (_errorCode == 'pinLockedOut') {
            _errorCode = null;
          }
        });
      } else {
        setState(() => _lockoutRemainingSeconds--);
      }
    });
  }

  void _onDigitPressed(String digit) {
    if (_isSubmitting || _lockoutRemainingSeconds > 0 || _pin.length >= 6) {
      return;
    }
    setState(() {
      _pin += digit;
      if (_errorCode == 'invalidPin' || _errorCode == 'invalidPinFormat') {
        _errorCode = null;
      }
    });
  }

  void _onBackspacePressed() {
    if (_isSubmitting || _pin.isEmpty) {
      return;
    }
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _onClearPressed() {
    if (_isSubmitting || _pin.isEmpty) {
      return;
    }
    setState(() => _pin = '');
  }

  Future<void> _submitUnlock() async {
    if (_isSubmitting || _lockoutRemainingSeconds > 0 || _pin.length < 4) {
      return;
    }
    final lockedUser = ref.read(authSessionControllerProvider).lockedUser;
    if (lockedUser == null) {
      await ref.read(authSessionControllerProvider.notifier).logout();
      return;
    }

    final enteredPin = _pin;
    setState(() {
      _isSubmitting = true;
      _errorCode = null;
    });

    try {
      final result = await ref
          .read(authSessionControllerProvider.notifier)
          .unlockWithPin(pin: enteredPin);

      if (!mounted) {
        return;
      }

      switch (result) {
        case PosSuccess<AuthenticatedSessionContext>():
          _lockoutTimer?.cancel();
          setState(() {
            _pin = '';
            _isSubmitting = false;
            _errorCode = null;
            _lockoutRemainingSeconds = 0;
          });
        case PosError<AuthenticatedSessionContext>(
            message: final rawMsg,
            code: final code,
          ):
          // If user or membership was deactivated/invalidated while locked,
          // transition safely to /login rather than leaving the counter stuck.
          if (code == 'userInactive' ||
              code == 'membershipNotFound' ||
              code == 'userNotFound' ||
              code == 'deviceNotFound') {
            setState(() {
              _pin = '';
              _isSubmitting = false;
              _errorCode = code;
            });
            await ref.read(authSessionControllerProvider.notifier).logout();
            return;
          }
          final lockSec =
              code == 'pinLockedOut' ? extractLockoutSeconds(rawMsg) : null;
          setState(() {
            _pin = '';
            _isSubmitting = false;
            _errorCode = code ?? 'storageError';
          });
          if (lockSec != null && lockSec > 0) {
            _startLockoutCountdown(lockSec);
          }
      }
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _pin = '';
        _isSubmitting = false;
        _errorCode = 'storageError';
      });
    }
  }

  Future<void> _handleSwitchCashier() async {
    if (_isSubmitting) {
      return;
    }
    _lockoutTimer?.cancel();
    // Transitions cleanly to /login without deleting any unfinished cart or
    // persisted checkout_sessions for the previous cashier.
    await ref.read(authSessionControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final authState = ref.watch(authSessionControllerProvider);
    final lockedUser = authState.lockedUser;
    final busy = _isSubmitting || authState.isBusy;
    final isLockedOut = _lockoutRemainingSeconds > 0;

    final errorText = _errorCode != null
        ? localizeAuthError(
            l10n,
            _errorCode,
            lockoutSeconds: _lockoutRemainingSeconds,
          )
        : (lockedUser == null ? l10n.authLockSessionExpiredNotice : null);

    return Scaffold(
      key: PinLockScreen.screenKey,
      backgroundColor: EssyColors.darkGreen,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.authLockTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.authLockSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.82),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (lockedUser != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.6),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lockedUser.fullName,
                                key: PinLockScreen.cashierNameKey,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                localizeUserRole(l10n, lockedUser.role),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white.withOpacity(0.78),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    key: PinLockScreen.cartSavedNoticeKey,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: EssyShapes.borderMedium,
                    ),
                    child: Text(
                      l10n.authLockCartSavedNotice,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withOpacity(0.92),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      key: PinLockScreen.errorBannerKey,
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 340),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isLockedOut
                            ? colors.secondaryContainer
                            : colors.errorContainer,
                        borderRadius: EssyShapes.borderMedium,
                      ),
                      child: Text(
                        errorText,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isLockedOut
                              ? colors.onSecondaryContainer
                              : colors.onErrorContainer,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  PinKeypadWidget(
                    pinLength: _pin.length,
                    isBusy: busy,
                    isDisabled: lockedUser == null || isLockedOut,
                    onDarkSurface: true,
                    submitLabel: l10n.authLockUnlockCta,
                    onDigitPressed: _onDigitPressed,
                    onBackspacePressed: _onBackspacePressed,
                    onClearPressed: _onClearPressed,
                    onSubmitPressed: () => unawaited(_submitUnlock()),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 48,
                    child: TextButton(
                      key: PinLockScreen.switchCashierButtonKey,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white.withOpacity(0.92),
                      ),
                      onPressed:
                          busy ? null : () => unawaited(_handleSwitchCashier()),
                      child: Text(l10n.authLockSwitchCashierCta),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
