import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/app/theme/theme_mode_controller.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/phase1_placeholder_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Phase 1 More/Settings screen providing live trilingual (`en`, `si`, `ta`)
/// language switching and Material 3 Light/Dark/System appearance controls,
/// with TEMPORARY PHASE 1 PLACEHOLDER metadata for cashier PIN switch & backup (Phase 3/4).
class MoreFoundationPlaceholderScreen extends ConsumerWidget {
  const MoreFoundationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final activeLocale = ref.watch(localeControllerProvider);
    final activeThemeMode = ref.watch(themeModeControllerProvider);
    final canManageCashiers =
        ref.watch(hasPermissionProvider(PosPermission.manageCashiers));
    final canManageShopSettings =
        ref.watch(hasPermissionProvider(PosPermission.manageShopSettings));

    return Phase1PlaceholderView(
      sectionKey: 'more',
      title: l10n.moreHeaderTitle,
      icon: Icons.settings,
      showPlaceholderBadge: false,
      descriptionBuilder: (loc, snapshot) => loc.placeholderMoreSubtitle(
        snapshot.cashierCount,
      ),
      extraContent: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canManageCashiers || canManageShopSettings) ...[
            Card(
              child: Column(
                children: [
                  if (canManageCashiers)
                    ListTile(
                      key: const Key('more_manage_cashiers_tile'),
                      minTileHeight: 56,
                      leading: const Icon(Icons.group_outlined),
                      title: Text(l10n.moreManageCashiersTitle),
                      subtitle: Text(l10n.moreManageCashiersSubtitle),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.go(AppRoutes.moreCashiers),
                    ),
                  if (canManageCashiers && canManageShopSettings)
                    const Divider(height: 1),
                  if (canManageShopSettings) ...[
                    ListTile(
                      key: const Key('more_shop_settings_tile'),
                      minTileHeight: 56,
                      leading: const Icon(Icons.store_outlined),
                      title: Text(l10n.moreShopSettingsTitle),
                      subtitle: Text(l10n.moreShopSettingsSubtitle),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.go(AppRoutes.moreShopSettings),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('more_backup_restore_tile'),
                      minTileHeight: 56,
                      leading: const Icon(Icons.backup_outlined),
                      title: Text(l10n.backupRestoreTitle),
                      subtitle: Text(l10n.backupCreateAction),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.go(AppRoutes.moreBackupRestore),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: spacing.md),
          ],
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              key: const Key('more_lock_counter_button'),
              onPressed: () => ref
                  .read(authSessionControllerProvider.notifier)
                  .lockSession(),
              icon: const Icon(Icons.lock_outline_rounded, size: 18),
              label: Text(l10n.moreLockCounterCta),
            ),
          ),
          SizedBox(height: spacing.md),
          Card(
            child: Padding(
              padding: EdgeInsets.all(spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.moreLanguageTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: spacing.md),
                  Wrap(
                    spacing: spacing.sm,
                    runSpacing: spacing.sm,
                    children: [
                      _LocaleOptionButton(
                        buttonKey: const Key('locale_btn_en'),
                        label: l10n.languageEnglish,
                        selected: activeLocale.languageCode == 'en',
                        onTap: () => ref
                            .read(localeControllerProvider.notifier)
                            .setLocale(EssyLocales.english),
                      ),
                      _LocaleOptionButton(
                        buttonKey: const Key('locale_btn_si'),
                        label: l10n.languageSinhala,
                        selected: activeLocale.languageCode == 'si',
                        onTap: () => ref
                            .read(localeControllerProvider.notifier)
                            .setLocale(EssyLocales.sinhala),
                      ),
                      _LocaleOptionButton(
                        buttonKey: const Key('locale_btn_ta'),
                        label: l10n.languageTamil,
                        selected: activeLocale.languageCode == 'ta',
                        onTap: () => ref
                            .read(localeControllerProvider.notifier)
                            .setLocale(EssyLocales.tamil),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: spacing.md),
          Card(
            child: Padding(
              padding: EdgeInsets.all(spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.themeModeTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: spacing.md),
                  Wrap(
                    spacing: spacing.sm,
                    runSpacing: spacing.sm,
                    children: [
                      _LocaleOptionButton(
                        buttonKey: const Key('theme_btn_light'),
                        label: l10n.themeLight,
                        selected: activeThemeMode == ThemeMode.light,
                        onTap: () => ref
                            .read(themeModeControllerProvider.notifier)
                            .setThemeMode(ThemeMode.light),
                      ),
                      _LocaleOptionButton(
                        buttonKey: const Key('theme_btn_dark'),
                        label: l10n.themeDark,
                        selected: activeThemeMode == ThemeMode.dark,
                        onTap: () => ref
                            .read(themeModeControllerProvider.notifier)
                            .setThemeMode(ThemeMode.dark),
                      ),
                      _LocaleOptionButton(
                        buttonKey: const Key('theme_btn_system'),
                        label: l10n.themeSystem,
                        selected: activeThemeMode == ThemeMode.system,
                        onTap: () => ref
                            .read(themeModeControllerProvider.notifier)
                            .setThemeMode(ThemeMode.system),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocaleOptionButton extends StatelessWidget {
  const _LocaleOptionButton({
    required this.buttonKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return FilledButton.icon(
        key: buttonKey,
        onPressed: onTap,
        icon: const Icon(Icons.check, size: 18),
        label: Text(label),
      );
    }
    return OutlinedButton(
      key: buttonKey,
      onPressed: onTap,
      child: Text(label),
    );
  }
}
