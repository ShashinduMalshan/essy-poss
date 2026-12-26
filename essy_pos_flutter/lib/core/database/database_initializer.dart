import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/credential_hasher.dart';
import 'package:uuid/uuid.dart';

/// First-launch offline shop initializer matching Kotlin `DatabaseInitializer.kt`.
///
/// Seeds `"Sampath Grocery & Stores"`, device `C1`, salted PBKDF2 Owner (`1234`)
/// and Cashier (`0000`) accounts, 6 Sri Lankan kade categories, 15 starter SKUs,
/// and 15 matching `OPENING_STOCK` ledger movements inside one atomic transaction.
class DatabaseInitializer {
  DatabaseInitializer({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Uuid? uuid,
    this.seedAuthenticatedSession = true,
  })  : _database = database,
        _timeProvider = timeProvider,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _database;
  final TimeProvider _timeProvider;
  final Uuid _uuid;

  /// When `true` (default for starter shop / test fixtures), seeds an initial
  /// `AUTHENTICATED` `auth_sessions` row for the starter owner on `C1`.
  final bool seedAuthenticatedSession;

  String? _cachedShopId;
  Future<String>? _inFlightInitialization;

  void invalidateCachedShopId() {
    _cachedShopId = null;
  }

  Future<String> ensureInitialized() {
    final cached = _cachedShopId;
    if (cached != null) {
      return Future<String>.value(cached);
    }
    final inFlight = _inFlightInitialization;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _initializeInternal();
    _inFlightInitialization = future;
    return future.whenComplete(() {
      _inFlightInitialization = null;
    });
  }

  Future<String> _initializeInternal() async {
    final existing = await _database.getPrimaryShop();
    if (existing != null) {
      _cachedShopId = existing.id;
      return existing.id;
    }
    return _seedDefaultSriLankanShop();
  }

  Future<String> _seedDefaultSriLankanShop() async {
    final now = _timeProvider.nowEpochMs();
    final shopId = _uuid.v4();
    final deviceId = _uuid.v4();
    final ownerId = _uuid.v4();
    final cashierId = _uuid.v4();

    // Compute PBKDF2 hashes prior to entering the SQLite write transaction.
    final ownerPinHash = CredentialHasher.hashSecret('1234');
    final cashierPinHash = CredentialHasher.hashSecret('0000');

    final catRiceId = _uuid.v4();
    final catDairyId = _uuid.v4();
    final catTeaId = _uuid.v4();
    final catBiscuitsId = _uuid.v4();
    final catCookingId = _uuid.v4();
    final catHouseholdId = _uuid.v4();

    final starterCatalog = <_SeedProduct>[
      _SeedProduct('Nadu Rice (Loose)', '8901001000011', catRiceId, 22000,
          19500, 50000, 10000, UnitType.KG, 25),
      _SeedProduct('Samba Rice 5kg Pack', '4792001001054', catRiceId, 125000,
          114000, 15000, 4000, UnitType.PACK, 14),
      _SeedProduct('Red Dhal (Mysore Parippu)', '8901001000028', catRiceId,
          31000, 27500, 35000, 8000, UnitType.KG, 30),
      _SeedProduct('White Sugar (Loose)', '8901001000035', catCookingId, 26000,
          23500, 40000, 10000, UnitType.KG, 28),
      _SeedProduct('Anchor Full Cream Milk 400g', '4791045001123', catDairyId,
          105000, 98000, 24000, 6000, UnitType.PACK, 22),
      _SeedProduct('Farm Fresh Egg (White)', '8901001000042', catDairyId, 4800,
          4200, 120000, 30000, UnitType.PCS, 35),
      _SeedProduct('Roast Paan / Bread 450g', '8901001000059', catDairyId,
          15000, 12500, 18000, 5000, UnitType.PCS, 26),
      _SeedProduct('Ceylon Tea Dust 200g', '4792022003013', catTeaId, 46000,
          41000, 20000, 5000, UnitType.PACK, 18),
      _SeedProduct('Milo Packet 180ml', '4791028004189', catTeaId, 13000, 11200,
          36000, 10000, UnitType.PCS, 20),
      _SeedProduct('Munchee Cream Cracker 190g', '4791016001190', catBiscuitsId,
          17000, 14800, 30000, 8000, UnitType.PACK, 24),
      _SeedProduct('Munchee Lemon Puff 200g', '4791016002203', catBiscuitsId,
          20000, 17500, 22000, 5000, UnitType.PACK, 16),
      _SeedProduct('Coconut Oil 1L Bottle', '4792055001109', catCookingId,
          72000, 65000, 14000, 4000, UnitType.L, 15),
      _SeedProduct('Chilli Powder 100g', '4792033001107', catCookingId, 19000,
          15500, 25000, 6000, UnitType.PACK, 17),
      _SeedProduct('Sunlight Soap Bar 110g', '4791009001114', catHouseholdId,
          14500, 12800, 40000, 10000, UnitType.PCS, 19),
      _SeedProduct('Signal Toothpaste 120g', '4791009002128', catHouseholdId,
          26000, 22800, 8000, 10000, UnitType.PCS, 10),
    ];

    await _database.transaction(() async {
      // Double-check inside transaction in case another connection initialized concurrently.
      final existing = await _database.getPrimaryShop();
      if (existing != null) {
        _cachedShopId = existing.id;
        return;
      }

      await _database.into(_database.shops).insert(
            ShopsCompanion.insert(
              id: shopId,
              name: 'Sampath Grocery & Stores',
              address: const Value('Galle Road, Panadura'),
              phone: const Value('0771234567'),
              currencyCode: const Value('LKR'),
              timezoneId: const Value('Asia/Colombo'),
              nextSaleSequence: const Value(1),
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );

      await _database.into(_database.devices).insert(
            DevicesCompanion.insert(
              id: deviceId,
              shopId: shopId,
              deviceName: 'Counter Phone 1',
              deviceCode: 'C1',
              lastSyncedAtEpochMs: const Value(null),
              registeredAtEpochMs: now,
            ),
          );

      await _database.into(_database.users).insert(
            UsersCompanion.insert(
              id: ownerId,
              fullName: 'Sampath Perera (Owner)',
              phoneOrUsername: 'owner',
              pinHash: ownerPinHash,
              passwordHash: Value(ownerPinHash),
              isActive: const Value(true),
              createdAtEpochMs: now,
            ),
          );

      await _database.into(_database.shopMembers).insert(
            ShopMembersCompanion.insert(
              id: _uuid.v4(),
              shopId: shopId,
              userId: ownerId,
              role: UserRole.OWNER,
              isActive: const Value(true),
              createdAtEpochMs: now,
            ),
          );

      await _database.into(_database.users).insert(
            UsersCompanion.insert(
              id: cashierId,
              fullName: 'Nimali Silva (Cashier)',
              phoneOrUsername: 'cashier1',
              pinHash: cashierPinHash,
              passwordHash: const Value(null),
              isActive: const Value(true),
              createdAtEpochMs: now,
            ),
          );

      await _database.into(_database.shopMembers).insert(
            ShopMembersCompanion.insert(
              id: _uuid.v4(),
              shopId: shopId,
              userId: cashierId,
              role: UserRole.CASHIER,
              isActive: const Value(true),
              createdAtEpochMs: now,
            ),
          );

      if (seedAuthenticatedSession) {
        await _database.into(_database.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: deviceId,
                shopId: shopId,
                userId: ownerId,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: now,
                authenticatedAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
              mode: InsertMode.insertOrReplace,
            );
      }

      final categoryEntries = <CategoriesCompanion>[
        CategoriesCompanion.insert(
          id: catRiceId,
          shopId: shopId,
          name: 'Rice & Pulses',
          sortOrder: const Value(1),
          isActive: const Value(true),
          createdAtEpochMs: now,
          updatedAtEpochMs: now,
        ),
        CategoriesCompanion.insert(
          id: catDairyId,
          shopId: shopId,
          name: 'Dairy & Bakery',
          sortOrder: const Value(2),
          isActive: const Value(true),
          createdAtEpochMs: now,
          updatedAtEpochMs: now,
        ),
        CategoriesCompanion.insert(
          id: catTeaId,
          shopId: shopId,
          name: 'Tea & Beverages',
          sortOrder: const Value(3),
          isActive: const Value(true),
          createdAtEpochMs: now,
          updatedAtEpochMs: now,
        ),
        CategoriesCompanion.insert(
          id: catBiscuitsId,
          shopId: shopId,
          name: 'Biscuits & Snacks',
          sortOrder: const Value(4),
          isActive: const Value(true),
          createdAtEpochMs: now,
          updatedAtEpochMs: now,
        ),
        CategoriesCompanion.insert(
          id: catCookingId,
          shopId: shopId,
          name: 'Spices & Cooking',
          sortOrder: const Value(5),
          isActive: const Value(true),
          createdAtEpochMs: now,
          updatedAtEpochMs: now,
        ),
        CategoriesCompanion.insert(
          id: catHouseholdId,
          shopId: shopId,
          name: 'Soap & Household',
          sortOrder: const Value(6),
          isActive: const Value(true),
          createdAtEpochMs: now,
          updatedAtEpochMs: now,
        ),
      ];

      await _database.batch((batch) {
        batch.insertAll(_database.categories, categoryEntries);
      });

      final productCompanions = <ProductsCompanion>[];
      final movementCompanions = <StockMovementsCompanion>[];

      for (final seed in starterCatalog) {
        final productId = _uuid.v4();
        productCompanions.add(
          ProductsCompanion.insert(
            id: productId,
            shopId: shopId,
            categoryId: Value(seed.categoryId),
            name: seed.name,
            nameSearchKey: seed.name.trim().toLowerCase(),
            barcode: Value(seed.barcode),
            sellingPriceCents: seed.priceCents,
            costPriceCents: Value(seed.costCents),
            currentStockMilli: seed.stockMilli,
            minStockMilli: seed.minStockMilli,
            unitType: Value(seed.unit),
            salesCount: Value(seed.initialPopularity),
            lastSoldAtEpochMs: Value(now),
            isActive: const Value(true),
            createdAtEpochMs: now,
            updatedAtEpochMs: now,
          ),
        );
        movementCompanions.add(
          StockMovementsCompanion.insert(
            id: _uuid.v4(),
            shopId: shopId,
            productId: productId,
            deviceId: deviceId,
            userId: ownerId,
            movementType: StockMovementType.OPENING_STOCK,
            quantityDeltaMilli: seed.stockMilli,
            balanceAfterMilli: seed.stockMilli,
            referenceId: const Value('INITIAL_ONBOARDING'),
            note: const Value('Opening inventory'),
            businessTimestampEpochMs: Value(now),
            syncStatus: const Value(SyncStatus.PENDING),
            createdAtEpochMs: now,
          ),
        );
      }

      await _database.batch((batch) {
        batch.insertAll(_database.products, productCompanions);
        batch.insertAll(_database.stockMovements, movementCompanions);
      });

      _cachedShopId = shopId;
    });

    return _cachedShopId!;
  }
}

class _SeedProduct {
  const _SeedProduct(
    this.name,
    this.barcode,
    this.categoryId,
    this.priceCents,
    this.costCents,
    this.stockMilli,
    this.minStockMilli,
    this.unit,
    this.initialPopularity,
  );

  final String name;
  final String barcode;
  final String categoryId;
  final int priceCents;
  final int costCents;
  final int stockMilli;
  final int minStockMilli;
  final UnitType unit;
  final int initialPopularity;
}
