import 'dart:async';

import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/app/theme/theme_mode_controller.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/domain/inactivity_session_service.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root application widget wiring Material 3 [EssyTheme], trilingual ARB
/// [AppLocalizations], adaptive [GoRouter] navigation, lifecycle inactivity
/// checks, and non-blocking Drift database initialization.
class EssyPosApp extends ConsumerStatefulWidget {
  const EssyPosApp({super.key});

  @override
  ConsumerState<EssyPosApp> createState() => _EssyPosAppState();
}

class _EssyPosAppState extends ConsumerState<EssyPosApp>
    with WidgetsBindingObserver {
  late final InactivitySessionService _inactivityService;

  @override
  void initState() {
    super.initState();
    _inactivityService = ref.read(inactivitySessionServiceProvider);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref.read(authSessionControllerProvider.notifier).checkInactivityNow(),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityService.stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Kick off non-blocking background database initialization and restore any
    // validated local auth_sessions record without blocking first-frame UI.
    ref.listen(shopFoundationBootstrapProvider, (_, next) {
      final snapshot = next.valueOrNull;
      if (snapshot == null) {
        return;
      }
      final authState = ref.read(authSessionControllerProvider);
      if (authState.status == AuthSessionStatus.initializing &&
          !authState.isBusy) {
        unawaited(
          ref.read(authSessionControllerProvider.notifier).initializeSession(
                shopId: snapshot.shopId,
                deviceId: snapshot.deviceId,
              ),
        );
      }
    });

    final initialSnapshot =
        ref.read(shopFoundationBootstrapProvider).valueOrNull;
    final currentAuth = ref.read(authSessionControllerProvider);
    if (initialSnapshot != null &&
        currentAuth.status == AuthSessionStatus.initializing &&
        !currentAuth.isBusy) {
      Future<void>.microtask(() {
        if (!mounted) {
          return;
        }
        final latest = ref.read(authSessionControllerProvider);
        if (latest.status == AuthSessionStatus.initializing && !latest.isBusy) {
          unawaited(
            ref.read(authSessionControllerProvider.notifier).initializeSession(
                  shopId: initialSnapshot.shopId,
                  deviceId: initialSnapshot.deviceId,
                ),
          );
        }
      });
    }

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
