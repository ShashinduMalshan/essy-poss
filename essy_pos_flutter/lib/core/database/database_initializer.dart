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

      // 40-item Sri Lankan grocery showcase catalog (SKUs 1001–1040) with Drive images
      _SeedProduct('Samba Rice (1kg)', '8901001010011', catRiceId, 23000, 20500,
          40000, 10000, UnitType.KG, 22,
          sku: '1001', imageUrl: 'assets/images/products/1001.jpg'),
      _SeedProduct('White Nadu Rice (1kg)', '8901001010028', catRiceId, 22000,
          19500, 45000, 10000, UnitType.KG, 21,
          sku: '1002', imageUrl: 'assets/images/products/1002.jpg'),
      _SeedProduct('Red Dhal / Mysoredhal (500g)', '8901001010035', catRiceId,
          17000, 15000, 30000, 8000, UnitType.PACK, 20,
          sku: '1003', imageUrl: 'assets/images/products/1003.jpg'),
      _SeedProduct('White Sugar (1kg)', '8901001010042', catCookingId, 29000,
          26000, 35000, 10000, UnitType.KG, 19,
          sku: '1004', imageUrl: 'assets/images/products/1004.jpg'),
      _SeedProduct('Wheat Flour (1kg)', '8901001010059', catCookingId, 21000,
          18500, 30000, 8000, UnitType.KG, 18,
          sku: '1005', imageUrl: 'assets/images/products/1005.jpg'),
      _SeedProduct('Table Salt (400g)', '8901001010066', catCookingId, 10000,
          8200, 40000, 10000, UnitType.PACK, 17,
          sku: '1006', imageUrl: 'assets/images/products/1006.jpg'),
      _SeedProduct('Coconut Oil (1L)', '8901001010073', catCookingId, 75000,
          68000, 20000, 5000, UnitType.L, 16,
          sku: '1007', imageUrl: 'assets/images/products/1007.jpg'),
      _SeedProduct('Fresh Eggs (Pack of 10)', '8901001010080', catDairyId,
          45000, 40000, 25000, 6000, UnitType.PACK, 16,
          sku: '1008', imageUrl: 'assets/images/products/1008.jpg'),
      _SeedProduct('Full Cream Milk Powder (400g)', '8901001010097', catDairyId,
          115000, 105000, 20000, 5000, UnitType.PACK, 15,
          sku: '1009', imageUrl: 'assets/images/products/1009.jpg'),
      _SeedProduct('Ceylon Black Tea (100g)', '8901001010103', catTeaId, 28000,
          24500, 30000, 6000, UnitType.PACK, 15,
          sku: '1010', imageUrl: 'assets/images/products/1010.jpg'),
      _SeedProduct('Instant Noodles (75g)', '8901001010110', catBiscuitsId,
          12000, 10200, 40000, 10000, UnitType.PACK, 14,
          sku: '1011', imageUrl: 'assets/images/products/1011.jpg'),
      _SeedProduct('Cream Cracker Biscuits (190g)', '8901001010127',
          catBiscuitsId, 18000, 15800, 30000, 8000, UnitType.PACK, 14,
          sku: '1012', imageUrl: 'assets/images/products/1012.jpg'),
      _SeedProduct('Sliced White Bread (450g)', '8901001010134', catDairyId,
          15000, 12800, 20000, 5000, UnitType.PACK, 14,
          sku: '1013', imageUrl: 'assets/images/products/1013.jpg'),
      _SeedProduct('Chilli Powder (100g)', '8901001010141', catCookingId, 19000,
          16000, 25000, 6000, UnitType.PACK, 13,
          sku: '1014', imageUrl: 'assets/images/products/1014.jpg'),
      _SeedProduct('Curry Powder (100g)', '8901001010158', catCookingId, 18000,
          15200, 25000, 6000, UnitType.PACK, 13,
          sku: '1015', imageUrl: 'assets/images/products/1015.jpg'),
      _SeedProduct('Canned Mackerel (425g)', '8901001010165', catCookingId,
          48000, 43000, 20000, 5000, UnitType.PCS, 13,
          sku: '1016', imageUrl: 'assets/images/products/1016.jpg'),
      _SeedProduct('Laundry Soap Bar', '8901001010172', catHouseholdId, 13000,
          11000, 35000, 8000, UnitType.PCS, 12,
          sku: '1017', imageUrl: 'assets/images/products/1017.jpg'),
      _SeedProduct('Dishwashing Liquid (250ml)', '8901001010189',
          catHouseholdId, 25000, 21500, 25000, 6000, UnitType.PCS, 12,
          sku: '1018', imageUrl: 'assets/images/products/1018.jpg'),
      _SeedProduct('Toothpaste (100g)', '8901001010196', catHouseholdId, 24000,
          20800, 25000, 6000, UnitType.PCS, 12,
          sku: '1019', imageUrl: 'assets/images/products/1019.jpg'),
      _SeedProduct('Drinking Water (1.5L)', '8901001010202', catTeaId, 15000,
          12000, 48000, 12000, UnitType.PCS, 12,
          sku: '1020', imageUrl: 'assets/images/products/1020.jpg'),
      _SeedProduct('Dash Dishwash Liquid Lime (1L)', '8901001010219',
          catHouseholdId, 88000, 79000, 15000, 4000, UnitType.L, 11,
          sku: '1021', imageUrl: 'assets/images/products/1021.jpg'),
      _SeedProduct('Mr. Pop Cassava Chips Salted (50g)', '8901001010226',
          catBiscuitsId, 12000, 10000, 30000, 8000, UnitType.PACK, 11,
          sku: '1022', imageUrl: 'assets/images/products/1022.jpg'),
      _SeedProduct('Signal Toothbrush Medium (Pack of 3)', '8901001010233',
          catHouseholdId, 40000, 34500, 20000, 5000, UnitType.PACK, 11,
          sku: '1023', imageUrl: 'assets/images/products/1023.jpg'),
      _SeedProduct('Lays Tipi Tip Snack (50g)', '8901001010240', catBiscuitsId,
          12000, 10000, 35000, 8000, UnitType.PACK, 11,
          sku: '1024', imageUrl: 'assets/images/products/1024.jpg'),
      _SeedProduct('Baby Cheramy Toothbrush Soft (Pack of 3)', '8901001010257',
          catHouseholdId, 43000, 37000, 18000, 4000, UnitType.PACK, 10,
          sku: '1025', imageUrl: 'assets/images/products/1025.jpg'),
      _SeedProduct('Anchor Flavoured Milk Vanilla (180ml)', '8901001010264',
          catDairyId, 13000, 11200, 36000, 10000, UnitType.PCS, 10,
          sku: '1026', imageUrl: 'assets/images/products/1026.jpg'),
      _SeedProduct('Gold Coin Devilled Chicken Noodles (80g)', '8901001010271',
          catBiscuitsId, 15000, 12800, 30000, 8000, UnitType.PACK, 10,
          sku: '1027', imageUrl: 'assets/images/products/1027.jpg'),
      _SeedProduct(
          'Freelan Chilli Pieces (Kalli Miris) (250g)',
          '8901001010288',
          catCookingId,
          55000,
          48500,
          20000,
          5000,
          UnitType.PACK,
          10,
          sku: '1028',
          imageUrl: 'assets/images/products/1028.jpg'),
      _SeedProduct('Comfort Floor Cleaner Lemon (500ml)', '8901001010295',
          catHouseholdId, 44000, 38500, 18000, 4000, UnitType.PCS, 9,
          sku: '1029', imageUrl: 'assets/images/products/1029.jpg'),
      _SeedProduct('Wijeya Tamarind Paste (200g)', '8901001010301',
          catCookingId, 30000, 26000, 22000, 5000, UnitType.PACK, 9,
          sku: '1030', imageUrl: 'assets/images/products/1030.jpg'),
      _SeedProduct("Ma's Fenugreek Seeds (Uluhal) (50g)", '8901001010318',
          catCookingId, 9000, 7500, 30000, 8000, UnitType.PACK, 9,
          sku: '1031', imageUrl: 'assets/images/products/1031.jpg'),
      _SeedProduct('Fresh Green Chillies (100g)', '8901001010325', catCookingId,
          11000, 9000, 25000, 6000, UnitType.PACK, 9,
          sku: '1032', imageUrl: 'assets/images/products/1032.jpg'),
      _SeedProduct('Rexona Baby Wipes (Pack of 40)', '8901001010332',
          catHouseholdId, 40000, 34500, 20000, 5000, UnitType.PACK, 8,
          sku: '1033', imageUrl: 'assets/images/products/1033.jpg'),
      _SeedProduct('Araliya Basmati Rice (1kg)', '8901001010349', catRiceId,
          46000, 41000, 25000, 6000, UnitType.KG, 8,
          sku: '1034', imageUrl: 'assets/images/products/1034.jpg'),
      _SeedProduct('Sunlight Toilet Paper Roll (Pack of 4)', '8901001010356',
          catHouseholdId, 53000, 46500, 20000, 5000, UnitType.PACK, 8,
          sku: '1035', imageUrl: 'assets/images/products/1035.jpg'),
      _SeedProduct('Diva Aluminium Foil Roll (5m)', '8901001010363',
          catHouseholdId, 41000, 35500, 18000, 4000, UnitType.PCS, 8,
          sku: '1036', imageUrl: 'assets/images/products/1036.jpg'),
      _SeedProduct('Kist Canned Sardines (155g)', '8901001010370', catCookingId,
          30000, 26000, 24000, 6000, UnitType.PCS, 7,
          sku: '1037', imageUrl: 'assets/images/products/1037.jpg'),
      _SeedProduct('Local Red Kakulu Rice (5kg)', '8901001010387', catRiceId,
          103000, 94000, 15000, 4000, UnitType.PACK, 7,
          sku: '1038', imageUrl: 'assets/images/products/1038.jpg'),
      _SeedProduct('Signal Baby Shampoo (200ml)', '8901001010394',
          catHouseholdId, 70000, 62000, 15000, 4000, UnitType.PCS, 7,
          sku: '1039', imageUrl: 'assets/images/products/1039.jpg'),
      _SeedProduct('Head & Shoulders Deodorant Roll-On (50ml)', '8901001010400',
          catHouseholdId, 67000, 59000, 15000, 4000, UnitType.PCS, 7,
          sku: '1040', imageUrl: 'assets/images/products/1040.jpg'),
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
            sku: Value(seed.sku),
            barcode: Value(seed.barcode),
            imageUrl: Value(seed.imageUrl),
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
    this.initialPopularity, {
    this.sku,
    this.imageUrl,
  });

  final String name;
  final String barcode;
  final String categoryId;
  final int priceCents;
  final int costCents;
  final int stockMilli;
  final int minStockMilli;
  final UnitType unit;
  final int initialPopularity;
  final String? sku;
  final String? imageUrl;
}
