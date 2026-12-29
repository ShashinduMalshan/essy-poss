import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// TEMPORARY PHASE 1 PLACEHOLDER VIEW.
///
/// Clearly identifies unimplemented Phase 2–4 screens while surfacing live,
/// non-blocking Drift v2 database readiness and localized error recovery.
class Phase1PlaceholderView extends ConsumerWidget {
  const Phase1PlaceholderView({
    super.key,
    required this.sectionKey,
    required this.title,
    required this.icon,
    required this.descriptionBuilder,
    this.extraContent,
    this.showPlaceholderBadge = true,
  });

  final String sectionKey;
  final String title;
  final IconData icon;
  final String Function(AppLocalizations l10n, ShopFoundationSnapshot snapshot)
      descriptionBuilder;
  final Widget? extraContent;
  final bool showPlaceholderBadge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final extColors = context.essyColors;
    final bootstrapAsync = ref.watch(shopFoundationBootstrapProvider);

    return Scaffold(
      key: Key('phase1_placeholder_$sectionKey'),
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: spacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 132),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.sm,
                  vertical: spacing.xs,
                ),
                decoration: BoxDecoration(
                  color: extColors.successContainer,
                  borderRadius: EssyShapes.borderExtraSmall,
                ),
                child: Text(
                  l10n.statusOfflineReady,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: extColors.onSuccessContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: spacing.sm,
                          runSpacing: spacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 32,
                              color: theme.colorScheme.primary,
                            ),
                            if (showPlaceholderBadge)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: spacing.sm,
                                  vertical: spacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: extColors.warningContainer,
                                  borderRadius: EssyShapes.borderExtraSmall,
                                ),
                                child: Text(
                                  l10n.placeholderBadge,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: extColors.onWarningContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: spacing.md),
                        Text(
                          title,
                          style: theme.textTheme.headlineSmall,
                        ),
                        SizedBox(height: spacing.sm),
                        bootstrapAsync.when(
                          loading: () => Row(
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: spacing.md),
                              Expanded(
                                child: Text(
                                  l10n.statusInitializingDb,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                          error: (_, __) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.statusStartupErrorTitle,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                              SizedBox(height: spacing.md),
                              FilledButton.icon(
                                onPressed: () {
                                  ref.invalidate(
                                      shopFoundationBootstrapProvider);
                                },
                                icon: const Icon(Icons.refresh),
                                label: Text(l10n.statusRetryAction),
                              ),
                            ],
                          ),
                          data: (snapshot) {
                            if (snapshot == null) {
                              return Text(
                                l10n.statusInitializingDb,
                                style: theme.textTheme.bodyLarge,
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  descriptionBuilder(l10n, snapshot),
                                  style: theme.textTheme.bodyLarge,
                                ),
                                SizedBox(height: spacing.md),
                                Text(
                                  l10n.moreTimezoneCurrencyMeta,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (extraContent != null) ...[
                  SizedBox(height: spacing.lg),
                  extraContent!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
