import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Deep-emerald branded startup gate rendered while `AuthSessionController`
/// validates local SQLite shop setup and persisted `auth_sessions`.
class SessionBootstrapScreen extends ConsumerWidget {
  const SessionBootstrapScreen({super.key});

  static const Key screenKey = Key('auth_splash_screen');
  static const Key retryButtonKey = Key('auth_splash_retry_button');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final authState = ref.watch(authSessionControllerProvider);
    final hasError = authState.status == AuthSessionStatus.error;

    return Scaffold(
      key: screenKey,
      backgroundColor: EssyColors.darkGreen,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              EssyColors.kadeEmeraldLight,
              EssyColors.darkGreen,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.28),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const EssyBrandMark(
                      onDark: true,
                      showIcon: false,
                      fontSize: 34,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.statusOfflineReady,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withOpacity(0.86),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),
                    if (hasError) ...[
                      Card(
                        color: colors.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: colors.onErrorContainer,
                                size: 28,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.authSplashErrorTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colors.onErrorContainer,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: FilledButton(
                                  key: retryButtonKey,
                                  onPressed: () => ref
                                      .read(
                                        authSessionControllerProvider.notifier,
                                      )
                                      .initializeSession(),
                                  child: Text(l10n.authSplashRetryCta),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.authSplashInitializing,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.88),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
