import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/app/theme/theme_mode_controller.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root application widget wiring Material 3 [EssyTheme], trilingual ARB
/// [AppLocalizations], adaptive [GoRouter] navigation, and non-blocking Drift
/// database initialization.
class EssyPosApp extends ConsumerWidget {
  const EssyPosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kick off non-blocking background database initialization without blocking
    // first-frame rendering or launching unnecessary background sync workers.
    ref.listen(shopFoundationBootstrapProvider, (_, __) {});

    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return MaterialApp.router(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
      debugShowCheckedModeBanner: false,
      theme: EssyTheme.light(),
      darkTheme: EssyTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: EssyLocales.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
