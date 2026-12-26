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

/// Explicitly controls whether an empty local SQLite database should be
/// auto-seeded with the Sri Lankan demo shop (`Sampath Grocery & Stores`).
///
/// MUST remain `false` in production so fresh installations start with an empty
/// database and route to `/onboarding` (AUDIT-01). Development/test harnesses
/// may opt in via provider override.
final seedDemoShopOnEmptyDatabaseProvider = Provider<bool>((ref) => false);

/// Non-blocking startup bootstrap provider.
///
/// Opens and migrates the Drift SQLite database on its background isolate
/// without blocking the first UI frame. On a fresh production install (when
/// [seedDemoShopOnEmptyDatabaseProvider] is `false`), returns `null` so
/// `AuthSessionController` transitions cleanly to `onboardingRequired`.
final shopFoundationBootstrapProvider =
    FutureProvider<ShopFoundationSnapshot?>((ref) async {
  final database = ref.watch(essyPosDatabaseProvider);
  final shouldSeedDemo = ref.watch(seedDemoShopOnEmptyDatabaseProvider);

  // Trigger Drift schema creation / migration safely without seeding demo data.
  await database.getPrimaryShop();

  if (shouldSeedDemo) {
    final initializer = ref.watch(databaseInitializerProvider);
    await initializer.ensureInitialized();
  }

  return database.loadFoundationSnapshot();
});
