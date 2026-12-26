import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Sanitize uncaught framework and async errors without exposing sensitive data or stack traces.
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    if (kDebugMode) {
      debugPrint('EssyPOS unhandled async error: ${error.runtimeType}');
    }
    return true;
  };

  if (kReleaseMode) {
    ErrorWidget.builder = (FlutterErrorDetails details) {
      return const Material(
        color: EssyColors.surfaceLight,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Icon(
              Icons.warning_amber_rounded,
              size: 40,
              color: EssyColors.errorLight,
            ),
          ),
        ),
      );
    };
  }

  // Launch UI immediately inside ProviderScope; database initialization runs
  // asynchronously on a background SQLite isolate via shopFoundationBootstrapProvider.
  runApp(
    const ProviderScope(
      child: EssyPosApp(),
    ),
  );
}
