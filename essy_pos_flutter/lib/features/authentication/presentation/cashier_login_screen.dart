import 'dart:async';

import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_error_localizer.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/pin_keypad_widget.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Offline cashier login screen (`/login`) with active staff selection,
/// large numeric PIN keypad, lockout countdown, and duplicate-tap protection.
class CashierLoginScreen extends ConsumerStatefulWidget {
  const CashierLoginScreen({super.key});

  static const Key screenKey = Key('auth_login_screen');
  static const Key shopNameKey = Key('login_shop_name');
  static const Key activeUserNameKey = Key('login_active_user_name');
  static const Key errorBannerKey = Key('login_error_banner');
  static Key cashierCardKey(String userId) => Key('login_cashier_$userId');

  @override
  ConsumerState<CashierLoginScreen> createState() => _CashierLoginScreenState();
}

class _CashierLoginScreenState extends ConsumerState<CashierLoginScreen> {
  String? _selectedUserId;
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

  Future<void> _submitPin(String userId) async {
    if (_isSubmitting || _lockoutRemainingSeconds > 0 || _pin.length < 4) {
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
          .authenticateWithPin(
            userId: userId,
            pin: enteredPin,
          );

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final useTwoPane = width >= EssyBreakpoints.twoPaneBillingWidth;

    final authState = ref.watch(authSessionControllerProvider);
    final shopNameAsync = ref.watch(authShopNameProvider);
    final cashiersAsync = ref.watch(activeShopCashiersProvider);
    final cashiers = cashiersAsync.valueOrNull ?? const [];

    ActiveShopCashierProfile? activeCashier;
    if (cashiers.isNotEmpty) {
      activeCashier = cashiers.firstWhere(
        (c) => c.userId == _selectedUserId,
        orElse: () => cashiers.first,
      );
    }

    final busy = _isSubmitting || authState.isBusy;
    final isLockedOut = _lockoutRemainingSeconds > 0;
    final errorText = _errorCode != null
        ? localizeAuthError(
            l10n,
            _errorCode,
            lockoutSeconds: _lockoutRemainingSeconds,
          )
        : null;

    final headerSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: EssyColors.kadeEmeraldLight,
            borderRadius: EssyShapes.borderExtraLarge,
          ),
          child: Column(
            children: [
              const EssyBrandMark(onDark: true, showIcon: true, fontSize: 22),
              const SizedBox(height: 6),
              Text(
                shopNameAsync.valueOrNull ?? l10n.appName,
                key: CashierLoginScreen.shopNameKey,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                l10n.authLoginTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.85),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (cashiersAsync.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (cashiers.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.authLoginNoCashiers),
            ),
          )
        else ...[
          Text(
            l10n.authLoginSelectCashier,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final member in cashiers)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _CashierSelectorTile(
                member: member,
                selected: member.userId == activeCashier?.userId,
                enabled: !busy,
                onTap: () {
                  _lockoutTimer?.cancel();
                  setState(() {
                    _selectedUserId = member.userId;
                    _pin = '';
                    _errorCode = null;
                    _lockoutRemainingSeconds = 0;
                  });
                },
              ),
            ),
        ],
      ],
    );

    final keypadSection = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (activeCashier != null) ...[
          Text(
            activeCashier.fullName,
            key: CashierLoginScreen.activeUserNameKey,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.authLoginEnterPin,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (errorText != null) ...[
          Container(
            key: CashierLoginScreen.errorBannerKey,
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
          const SizedBox(height: 8),
        ],
        PinKeypadWidget(
          pinLength: _pin.length,
          isBusy: busy,
          isDisabled: activeCashier == null || isLockedOut,
          submitLabel: l10n.authLoginSignInCta,
          onDigitPressed: _onDigitPressed,
          onBackspacePressed: _onBackspacePressed,
          onClearPressed: _onClearPressed,
          onSubmitPressed: () {
            if (activeCashier != null) {
              unawaited(_submitPin(activeCashier.userId));
            }
          },
        ),
      ],
    );

    return Scaffold(
      key: CashierLoginScreen.screenKey,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: useTwoPane ? 820 : 420),
              child: useTwoPane
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: headerSection),
                        const SizedBox(width: 28),
                        Expanded(child: Center(child: keypadSection)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        headerSection,
                        const SizedBox(height: 12),
                        Center(child: keypadSection),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CashierSelectorTile extends StatelessWidget {
  const _CashierSelectorTile({
    required this.member,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final ActiveShopCashierProfile member;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: selected ? colors.primaryContainer : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: EssyShapes.borderMedium,
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        key: CashierLoginScreen.cashierCardKey(member.userId),
        borderRadius: EssyShapes.borderMedium,
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.fullName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        localizeUserRole(l10n, member.role),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: selected
                              ? colors.onPrimaryContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
