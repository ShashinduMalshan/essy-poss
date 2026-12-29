import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_error_localizer.dart';
import 'package:essy_pos_flutter/features/settings/presentation/shop_settings_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_pos_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// OWNER-only offline shop settings screen (`/more/shop-settings`).
///
/// Allows editing shop name, optional contact number, and inactivity auto-lock
/// duration without exposing internal database identifiers.
class ShopSettingsScreen extends ConsumerStatefulWidget {
  const ShopSettingsScreen({super.key});

  static const Key screenKey = Key('shop_settings_screen');
  static const Key shopNameFieldKey = Key('shop_settings_name_field');
  static const Key shopPhoneFieldKey = Key('shop_settings_phone_field');
  static const Key saveButtonKey = Key('shop_settings_save_button');
  static const Key errorBannerKey = Key('shop_settings_error_banner');
  static Key timeoutOptionKey(int seconds) =>
      Key('shop_settings_timeout_$seconds');

  static const List<int> supportedTimeoutsSeconds = <int>[
    60,
    180,
    300,
    600,
    0,
  ];

  @override
  ConsumerState<ShopSettingsScreen> createState() => _ShopSettingsScreenState();
}

class _ShopSettingsScreenState extends ConsumerState<ShopSettingsScreen> {
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _shopPhoneController = TextEditingController();
  int _selectedTimeoutSeconds = 300;
  bool _hydrated = false;
  String? _errorMessage;

  @override
  void dispose() {
    _shopNameController.dispose();
    _shopPhoneController.dispose();
    super.dispose();
  }

  void _hydrateIfNeeded(ShopSettingsViewModel model) {
    if (_hydrated) {
      return;
    }
    _shopNameController.text = model.shopName;
    _shopPhoneController.text = model.phone ?? '';
    _selectedTimeoutSeconds = model.inactivityLockSeconds;
    _hydrated = true;
  }

  String _timeoutLabel(AppLocalizations l10n, int seconds) {
    return switch (seconds) {
      60 => l10n.shopSettingsTimeout1Min,
      180 => l10n.shopSettingsTimeout3Min,
      300 => l10n.shopSettingsTimeout5Min,
      600 => l10n.shopSettingsTimeout10Min,
      0 => l10n.shopSettingsTimeoutNever,
      _ => '${seconds}s',
    };
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final shopName = _shopNameController.text.trim();
    if (shopName.isEmpty) {
      setState(() => _errorMessage = l10n.authValidationShopNameRequired);
      return;
    }

    setState(() => _errorMessage = null);

    final result =
        await ref.read(shopSettingsControllerProvider.notifier).saveSettings(
              shopName: shopName,
              phone: _shopPhoneController.text.trim(),
              inactivityLockSeconds: _selectedTimeoutSeconds,
            );

    if (!mounted) {
      return;
    }
    switch (result) {
      case PosSuccess<void>():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.shopSettingsSavedSuccess)),
        );
      case PosError<void>(code: final code):
        setState(() => _errorMessage = localizeAuthError(l10n, code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settingsAsync = ref.watch(currentShopSettingsProvider);
    final isSubmitting = ref.watch(shopSettingsControllerProvider).isSubmitting;

    return Scaffold(
      key: ShopSettingsScreen.screenKey,
      appBar: EssyPosAppBar(
        title: l10n.shopSettingsTitle,
        actions: [
          IconButton(
            tooltip: l10n.shopSettingsSaveCta,
            onPressed: isSubmitting ? null : _save,
            icon: const Icon(Icons.save_outlined, color: Colors.white),
          ),
        ],
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.authErrorGeneric),
          ),
        ),
        data: (model) {
          if (model != null) {
            _hydrateIfNeeded(model);
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorMessage != null) ...[
                      Container(
                        key: ShopSettingsScreen.errorBannerKey,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              key: ShopSettingsScreen.shopNameFieldKey,
                              controller: _shopNameController,
                              enabled: !isSubmitting,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: l10n.shopSettingsShopNameLabel,
                                prefixIcon: const Icon(Icons.store_outlined),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              key: ShopSettingsScreen.shopPhoneFieldKey,
                              controller: _shopPhoneController,
                              enabled: !isSubmitting,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: l10n.shopSettingsPhoneLabel,
                                prefixIcon: const Icon(Icons.phone_outlined),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              l10n.shopSettingsLockTimeoutLabel,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final seconds in ShopSettingsScreen
                                    .supportedTimeoutsSeconds)
                                  SizedBox(
                                    height: 48,
                                    child: _selectedTimeoutSeconds == seconds
                                        ? FilledButton(
                                            key: ShopSettingsScreen
                                                .timeoutOptionKey(seconds),
                                            onPressed: isSubmitting
                                                ? null
                                                : () => setState(
                                                      () =>
                                                          _selectedTimeoutSeconds =
                                                              seconds,
                                                    ),
                                            child: Text(
                                              _timeoutLabel(l10n, seconds),
                                            ),
                                          )
                                        : OutlinedButton(
                                            key: ShopSettingsScreen
                                                .timeoutOptionKey(seconds),
                                            onPressed: isSubmitting
                                                ? null
                                                : () => setState(
                                                      () =>
                                                          _selectedTimeoutSeconds =
                                                              seconds,
                                                    ),
                                            child: Text(
                                              _timeoutLabel(l10n, seconds),
                                            ),
                                          ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 54,
                              child: FilledButton(
                                key: ShopSettingsScreen.saveButtonKey,
                                onPressed: isSubmitting ? null : _save,
                                child: isSubmitting
                                    ? SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: colors.onPrimary,
                                        ),
                                      )
                                    : Text(l10n.shopSettingsSaveCta),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
