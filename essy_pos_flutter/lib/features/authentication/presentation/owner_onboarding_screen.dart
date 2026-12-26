import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_error_localizer.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Two-step offline first-time shop owner and shop registration screen.
///
/// Step 1: Owner full name, PIN (4–6 numeric digits), and Confirm PIN.
/// Step 2: Shop name and optional shop contact number.
class OwnerOnboardingScreen extends ConsumerStatefulWidget {
  const OwnerOnboardingScreen({super.key});

  static const Key screenKey = Key('auth_onboarding_screen');
  static const Key ownerNameFieldKey = Key('onboarding_owner_name_field');
  static const Key ownerPinFieldKey = Key('onboarding_owner_pin_field');
  static const Key confirmPinFieldKey = Key('onboarding_confirm_pin_field');
  static const Key nextButtonKey = Key('onboarding_next_button');
  static const Key shopNameFieldKey = Key('onboarding_shop_name_field');
  static const Key shopPhoneFieldKey = Key('onboarding_shop_phone_field');
  static const Key backButtonKey = Key('onboarding_back_button');
  static const Key completeButtonKey = Key('onboarding_complete_button');
  static const Key errorBannerKey = Key('onboarding_error_banner');

  @override
  ConsumerState<OwnerOnboardingScreen> createState() =>
      _OwnerOnboardingScreenState();
}

class _OwnerOnboardingScreenState extends ConsumerState<OwnerOnboardingScreen> {
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _shopPhoneController = TextEditingController();

  int _step = 1;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _ownerNameController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    _shopNameController.dispose();
    _shopPhoneController.dispose();
    super.dispose();
  }

  void _advanceToStep2() {
    final l10n = AppLocalizations.of(context);
    final ownerName = _ownerNameController.text.trim();
    final pin = _pinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (ownerName.isEmpty) {
      setState(() => _errorMessage = l10n.authValidationOwnerNameRequired);
      return;
    }
    if (!PinFormatValidator.isValidPin(pin)) {
      setState(() => _errorMessage = l10n.authValidationPinFormat);
      return;
    }
    if (pin != confirmPin) {
      setState(() => _errorMessage = l10n.authValidationPinMismatch);
      return;
    }

    setState(() {
      _errorMessage = null;
      _step = 2;
    });
  }

  Future<void> _submitSetup() async {
    if (_isSubmitting) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final ownerName = _ownerNameController.text.trim();
    final pin = _pinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();
    final shopName = _shopNameController.text.trim();
    final shopPhone = _shopPhoneController.text.trim();

    if (ownerName.isEmpty) {
      setState(() {
        _step = 1;
        _errorMessage = l10n.authValidationOwnerNameRequired;
      });
      return;
    }
    if (!PinFormatValidator.isValidPin(pin)) {
      setState(() {
        _step = 1;
        _errorMessage = l10n.authValidationPinFormat;
      });
      return;
    }
    if (pin != confirmPin) {
      setState(() {
        _step = 1;
        _errorMessage = l10n.authValidationPinMismatch;
      });
      return;
    }
    if (shopName.isEmpty) {
      setState(() => _errorMessage = l10n.authValidationShopNameRequired);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = await ref
          .read(authSessionControllerProvider.notifier)
          .completeOnboarding(
            OwnerOnboardingInput(
              shopName: shopName,
              ownerFullName: ownerName,
              ownerUsername: 'owner',
              ownerPin: pin,
              phone: shopPhone.isEmpty ? null : shopPhone,
            ),
          );

      if (!mounted) {
        return;
      }

      switch (result) {
        case PosSuccess<AuthenticatedSessionContext>():
          _pinController.clear();
          _confirmPinController.clear();
        case PosError<AuthenticatedSessionContext>(code: final code):
          setState(() {
            _isSubmitting = false;
            _errorMessage = localizeAuthError(l10n, code);
          });
      }
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = l10n.authErrorGeneric;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final authState = ref.watch(authSessionControllerProvider);
    final busy = _isSubmitting || authState.isBusy;

    return Scaffold(
      key: OwnerOnboardingScreen.screenKey,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: EssyShapes.borderMedium,
                        ),
                        child: Icon(
                          Icons.storefront_rounded,
                          color: colors.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.authOnboardingTitle,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.authOnboardingSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: EssyShapes.borderSmall,
                        ),
                        child: Text(
                          l10n.authOnboardingStepIndicator(_step),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _step == 1
                              ? l10n.authOnboardingStep1Title
                              : l10n.authOnboardingStep2Title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_errorMessage != null) ...[
                    Container(
                      key: OwnerOnboardingScreen.errorBannerKey,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.errorContainer,
                        borderRadius: EssyShapes.borderMedium,
                      ),
                      child: Text(
                        _errorMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onErrorContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _step == 1
                          ? _buildStep1(l10n, busy)
                          : _buildStep2(l10n, busy, colors),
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

  Widget _buildStep1(AppLocalizations l10n, bool busy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: OwnerOnboardingScreen.ownerNameFieldKey,
          controller: _ownerNameController,
          enabled: !busy,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.authOnboardingOwnerNameLabel,
            prefixIcon: const Icon(Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: OwnerOnboardingScreen.ownerPinFieldKey,
          controller: _pinController,
          enabled: !busy,
          obscureText: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.authOnboardingOwnerPinLabel,
            prefixIcon: const Icon(Icons.pin_outlined),
            counterText: '',
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: OwnerOnboardingScreen.confirmPinFieldKey,
          controller: _confirmPinController,
          enabled: !busy,
          obscureText: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: (_) => _advanceToStep2(),
          decoration: InputDecoration(
            labelText: l10n.authOnboardingConfirmPinLabel,
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: FilledButton(
            key: OwnerOnboardingScreen.nextButtonKey,
            onPressed: busy ? null : _advanceToStep2,
            child: Text(l10n.authOnboardingNextCta),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(
    AppLocalizations l10n,
    bool busy,
    ColorScheme colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: OwnerOnboardingScreen.shopNameFieldKey,
          controller: _shopNameController,
          enabled: !busy,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.authOnboardingShopNameLabel,
            prefixIcon: const Icon(Icons.store_outlined),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: OwnerOnboardingScreen.shopPhoneFieldKey,
          controller: _shopPhoneController,
          enabled: !busy,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitSetup(),
          decoration: InputDecoration(
            labelText: l10n.authOnboardingShopPhoneLabel,
            prefixIcon: const Icon(Icons.phone_outlined),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            SizedBox(
              height: 54,
              child: OutlinedButton(
                key: OwnerOnboardingScreen.backButtonKey,
                onPressed: busy
                    ? null
                    : () => setState(() {
                          _errorMessage = null;
                          _step = 1;
                        }),
                child: Text(l10n.authOnboardingBackCta),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 54,
                child: FilledButton(
                  key: OwnerOnboardingScreen.completeButtonKey,
                  onPressed: busy ? null : _submitSetup,
                  child: busy
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: colors.onPrimary,
                          ),
                        )
                      : Text(
                          l10n.authOnboardingCompleteCta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
