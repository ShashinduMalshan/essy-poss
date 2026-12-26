import 'package:essy_pos_flutter/core/database/database_connection.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final timeProvider = Provider<TimeProvider>((ref) {
  return const SystemTimeProvider();
});

final secureCredentialStoreProvider = Provider<SecureCredentialStore>((ref) {
  return PlatformSecureCredentialStore();
});

final essyPosDatabaseProvider = Provider<EssyPosDatabase>((ref) {
  final db = EssyPosDatabase(openEssyDatabaseConnection());
  ref.onDispose(db.close);
  return db;
});

final databaseInitializerProvider = Provider<DatabaseInitializer>((ref) {
  return DatabaseInitializer(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

/// Non-blocking startup bootstrap provider.
///
/// Opens/migrates the Drift v2 SQLite database on its background isolate,
/// seeds the starter Sri Lankan shop if empty, and resolves live shop counts
/// without blocking the first UI frame or launching unnecessary background workers.
final shopFoundationBootstrapProvider =
    FutureProvider<ShopFoundationSnapshot>((ref) async {
  final initializer = ref.watch(databaseInitializerProvider);
  final database = ref.watch(essyPosDatabaseProvider);

  await initializer.ensureInitialized();
  final snapshot = await database.loadFoundationSnapshot();
  if (snapshot == null) {
    throw StateError('Local shop database initialized without a primary shop record.');
  }
  return snapshot;
});
