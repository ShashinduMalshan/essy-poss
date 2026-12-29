import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/data/drift_auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:uuid/uuid.dart';

class SampleCatalogItem {
  const SampleCatalogItem({
    required this.sku,
    required this.name,
    required this.barcode,
    required this.categoryName,
    required this.priceCents,
    required this.costCents,
    required this.openingStockMilli,
    required this.minStockMilli,
    required this.unitType,
    required this.imageUrl,
  });

  final String sku;
  final String name;
  final String barcode;
  final String categoryName;
  final int priceCents;
  final int costCents;
  final int openingStockMilli;
  final int minStockMilli;
  final UnitType unitType;
  final String imageUrl;
}

/// RBAC-protected, idempotent one-tap importer for the 40-item Sri Lankan
/// grocery starter catalog (SKUs `1001`–`1040`) with Google Drive image URLs.
class SampleCatalogSeeder {
  SampleCatalogSeeder({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Uuid? uuid,
  })  : _db = database,
        _timeProvider = timeProvider,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final Uuid _uuid;

  static const String catRice = 'Rice & Pulses';
  static const String catDairy = 'Dairy & Bakery';
  static const String catTea = 'Tea & Beverages';
  static const String catBiscuits = 'Biscuits & Snacks';
  static const String catCooking = 'Spices & Cooking';
  static const String catHousehold = 'Soap & Household';

  static const List<SampleCatalogItem> items = <SampleCatalogItem>[
    SampleCatalogItem(
      sku: '1001',
      name: 'Samba Rice (1kg)',
      barcode: '8901001010011',
      categoryName: catRice,
      priceCents: 23000,
      costCents: 20500,
      openingStockMilli: 40000,
      minStockMilli: 10000,
      unitType: UnitType.KG,
      imageUrl: 'assets/images/products/1001.jpg',
    ),
    SampleCatalogItem(
      sku: '1002',
      name: 'White Nadu Rice (1kg)',
      barcode: '8901001010028',
      categoryName: catRice,
      priceCents: 22000,
      costCents: 19500,
      openingStockMilli: 45000,
      minStockMilli: 10000,
      unitType: UnitType.KG,
      imageUrl: 'assets/images/products/1002.jpg',
    ),
    SampleCatalogItem(
      sku: '1003',
      name: 'Red Dhal / Mysoredhal (500g)',
      barcode: '8901001010035',
      categoryName: catRice,
      priceCents: 17000,
      costCents: 15000,
      openingStockMilli: 30000,
      minStockMilli: 8000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1003.jpg',
    ),
    SampleCatalogItem(
      sku: '1004',
      name: 'White Sugar (1kg)',
      barcode: '8901001010042',
      categoryName: catCooking,
      priceCents: 29000,
      costCents: 26000,
      openingStockMilli: 35000,
      minStockMilli: 10000,
      unitType: UnitType.KG,
      imageUrl: 'assets/images/products/1004.jpg',
    ),
    SampleCatalogItem(
      sku: '1005',
      name: 'Wheat Flour (1kg)',
      barcode: '8901001010059',
      categoryName: catCooking,
      priceCents: 21000,
      costCents: 18500,
      openingStockMilli: 30000,
      minStockMilli: 8000,
      unitType: UnitType.KG,
      imageUrl: 'assets/images/products/1005.jpg',
    ),
    SampleCatalogItem(
      sku: '1006',
      name: 'Table Salt (400g)',
      barcode: '8901001010066',
      categoryName: catCooking,
      priceCents: 10000,
      costCents: 8200,
      openingStockMilli: 40000,
      minStockMilli: 10000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1006.jpg',
    ),
    SampleCatalogItem(
      sku: '1007',
      name: 'Coconut Oil (1L)',
      barcode: '8901001010073',
      categoryName: catCooking,
      priceCents: 75000,
      costCents: 68000,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.L,
      imageUrl: 'assets/images/products/1007.jpg',
    ),
    SampleCatalogItem(
      sku: '1008',
      name: 'Fresh Eggs (Pack of 10)',
      barcode: '8901001010080',
      categoryName: catDairy,
      priceCents: 45000,
      costCents: 40000,
      openingStockMilli: 25000,
      minStockMilli: 6000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1008.jpg',
    ),
    SampleCatalogItem(
      sku: '1009',
      name: 'Full Cream Milk Powder (400g)',
      barcode: '8901001010097',
      categoryName: catDairy,
      priceCents: 115000,
      costCents: 105000,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1009.jpg',
    ),
    SampleCatalogItem(
      sku: '1010',
      name: 'Ceylon Black Tea (100g)',
      barcode: '8901001010103',
      categoryName: catTea,
      priceCents: 28000,
      costCents: 24500,
      openingStockMilli: 30000,
      minStockMilli: 6000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1010.jpg',
    ),
    SampleCatalogItem(
      sku: '1011',
      name: 'Instant Noodles (75g)',
      barcode: '8901001010110',
      categoryName: catBiscuits,
      priceCents: 12000,
      costCents: 10200,
      openingStockMilli: 40000,
      minStockMilli: 10000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1011.jpg',
    ),
    SampleCatalogItem(
      sku: '1012',
      name: 'Cream Cracker Biscuits (190g)',
      barcode: '8901001010127',
      categoryName: catBiscuits,
      priceCents: 18000,
      costCents: 15800,
      openingStockMilli: 30000,
      minStockMilli: 8000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1012.jpg',
    ),
    SampleCatalogItem(
      sku: '1013',
      name: 'Sliced White Bread (450g)',
      barcode: '8901001010134',
      categoryName: catDairy,
      priceCents: 15000,
      costCents: 12800,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1013.jpg',
    ),
    SampleCatalogItem(
      sku: '1014',
      name: 'Chilli Powder (100g)',
      barcode: '8901001010141',
      categoryName: catCooking,
      priceCents: 19000,
      costCents: 16000,
      openingStockMilli: 25000,
      minStockMilli: 6000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1014.jpg',
    ),
    SampleCatalogItem(
      sku: '1015',
      name: 'Curry Powder (100g)',
      barcode: '8901001010158',
      categoryName: catCooking,
      priceCents: 18000,
      costCents: 15200,
      openingStockMilli: 25000,
      minStockMilli: 6000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1015.jpg',
    ),
    SampleCatalogItem(
      sku: '1016',
      name: 'Canned Mackerel (425g)',
      barcode: '8901001010165',
      categoryName: catCooking,
      priceCents: 48000,
      costCents: 43000,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1016.jpg',
    ),
    SampleCatalogItem(
      sku: '1017',
      name: 'Laundry Soap Bar',
      barcode: '8901001010172',
      categoryName: catHousehold,
      priceCents: 13000,
      costCents: 11000,
      openingStockMilli: 35000,
      minStockMilli: 8000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1017.jpg',
    ),
    SampleCatalogItem(
      sku: '1018',
      name: 'Dishwashing Liquid (250ml)',
      barcode: '8901001010189',
      categoryName: catHousehold,
      priceCents: 25000,
      costCents: 21500,
      openingStockMilli: 25000,
      minStockMilli: 6000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1018.jpg',
    ),
    SampleCatalogItem(
      sku: '1019',
      name: 'Toothpaste (100g)',
      barcode: '8901001010196',
      categoryName: catHousehold,
      priceCents: 24000,
      costCents: 20800,
      openingStockMilli: 25000,
      minStockMilli: 6000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1019.jpg',
    ),
    SampleCatalogItem(
      sku: '1020',
      name: 'Drinking Water (1.5L)',
      barcode: '8901001010202',
      categoryName: catTea,
      priceCents: 15000,
      costCents: 12000,
      openingStockMilli: 48000,
      minStockMilli: 12000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1020.jpg',
    ),
    SampleCatalogItem(
      sku: '1021',
      name: 'Dash Dishwash Liquid Lime (1L)',
      barcode: '8901001010219',
      categoryName: catHousehold,
      priceCents: 88000,
      costCents: 79000,
      openingStockMilli: 15000,
      minStockMilli: 4000,
      unitType: UnitType.L,
      imageUrl: 'assets/images/products/1021.jpg',
    ),
    SampleCatalogItem(
      sku: '1022',
      name: 'Mr. Pop Cassava Chips Salted (50g)',
      barcode: '8901001010226',
      categoryName: catBiscuits,
      priceCents: 12000,
      costCents: 10000,
      openingStockMilli: 30000,
      minStockMilli: 8000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1022.jpg',
    ),
    SampleCatalogItem(
      sku: '1023',
      name: 'Signal Toothbrush Medium (Pack of 3)',
      barcode: '8901001010233',
      categoryName: catHousehold,
      priceCents: 40000,
      costCents: 34500,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1023.jpg',
    ),
    SampleCatalogItem(
      sku: '1024',
      name: 'Lays Tipi Tip Snack (50g)',
      barcode: '8901001010240',
      categoryName: catBiscuits,
      priceCents: 12000,
      costCents: 10000,
      openingStockMilli: 35000,
      minStockMilli: 8000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1024.jpg',
    ),
    SampleCatalogItem(
      sku: '1025',
      name: 'Baby Cheramy Toothbrush Soft (Pack of 3)',
      barcode: '8901001010257',
      categoryName: catHousehold,
      priceCents: 43000,
      costCents: 37000,
      openingStockMilli: 18000,
      minStockMilli: 4000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1025.jpg',
    ),
    SampleCatalogItem(
      sku: '1026',
      name: 'Anchor Flavoured Milk Vanilla (180ml)',
      barcode: '8901001010264',
      categoryName: catDairy,
      priceCents: 13000,
      costCents: 11200,
      openingStockMilli: 36000,
      minStockMilli: 10000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1026.jpg',
    ),
    SampleCatalogItem(
      sku: '1027',
      name: 'Gold Coin Devilled Chicken Noodles (80g)',
      barcode: '8901001010271',
      categoryName: catBiscuits,
      priceCents: 15000,
      costCents: 12800,
      openingStockMilli: 30000,
      minStockMilli: 8000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1027.jpg',
    ),
    SampleCatalogItem(
      sku: '1028',
      name: 'Freelan Chilli Pieces (Kalli Miris) (250g)',
      barcode: '8901001010288',
      categoryName: catCooking,
      priceCents: 55000,
      costCents: 48500,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1028.jpg',
    ),
    SampleCatalogItem(
      sku: '1029',
      name: 'Comfort Floor Cleaner Lemon (500ml)',
      barcode: '8901001010295',
      categoryName: catHousehold,
      priceCents: 44000,
      costCents: 38500,
      openingStockMilli: 18000,
      minStockMilli: 4000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1029.jpg',
    ),
    SampleCatalogItem(
      sku: '1030',
      name: 'Wijeya Tamarind Paste (200g)',
      barcode: '8901001010301',
      categoryName: catCooking,
      priceCents: 30000,
      costCents: 26000,
      openingStockMilli: 22000,
      minStockMilli: 5000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1030.jpg',
    ),
    SampleCatalogItem(
      sku: '1031',
      name: "Ma's Fenugreek Seeds (Uluhal) (50g)",
      barcode: '8901001010318',
      categoryName: catCooking,
      priceCents: 9000,
      costCents: 7500,
      openingStockMilli: 30000,
      minStockMilli: 8000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1031.jpg',
    ),
    SampleCatalogItem(
      sku: '1032',
      name: 'Fresh Green Chillies (100g)',
      barcode: '8901001010325',
      categoryName: catCooking,
      priceCents: 11000,
      costCents: 9000,
      openingStockMilli: 25000,
      minStockMilli: 6000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1032.jpg',
    ),
    SampleCatalogItem(
      sku: '1033',
      name: 'Rexona Baby Wipes (Pack of 40)',
      barcode: '8901001010332',
      categoryName: catHousehold,
      priceCents: 40000,
      costCents: 34500,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1033.jpg',
    ),
    SampleCatalogItem(
      sku: '1034',
      name: 'Araliya Basmati Rice (1kg)',
      barcode: '8901001010349',
      categoryName: catRice,
      priceCents: 46000,
      costCents: 41000,
      openingStockMilli: 25000,
      minStockMilli: 6000,
      unitType: UnitType.KG,
      imageUrl: 'assets/images/products/1034.jpg',
    ),
    SampleCatalogItem(
      sku: '1035',
      name: 'Sunlight Toilet Paper Roll (Pack of 4)',
      barcode: '8901001010356',
      categoryName: catHousehold,
      priceCents: 53000,
      costCents: 46500,
      openingStockMilli: 20000,
      minStockMilli: 5000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1035.jpg',
    ),
    SampleCatalogItem(
      sku: '1036',
      name: 'Diva Aluminium Foil Roll (5m)',
      barcode: '8901001010363',
      categoryName: catHousehold,
      priceCents: 41000,
      costCents: 35500,
      openingStockMilli: 18000,
      minStockMilli: 4000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1036.jpg',
    ),
    SampleCatalogItem(
      sku: '1037',
      name: 'Kist Canned Sardines (155g)',
      barcode: '8901001010370',
      categoryName: catCooking,
      priceCents: 30000,
      costCents: 26000,
      openingStockMilli: 24000,
      minStockMilli: 6000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1037.jpg',
    ),
    SampleCatalogItem(
      sku: '1038',
      name: 'Local Red Kakulu Rice (5kg)',
      barcode: '8901001010387',
      categoryName: catRice,
      priceCents: 103000,
      costCents: 94000,
      openingStockMilli: 15000,
      minStockMilli: 4000,
      unitType: UnitType.PACK,
      imageUrl: 'assets/images/products/1038.jpg',
    ),
    SampleCatalogItem(
      sku: '1039',
      name: 'Signal Baby Shampoo (200ml)',
      barcode: '8901001010394',
      categoryName: catHousehold,
      priceCents: 70000,
      costCents: 62000,
      openingStockMilli: 15000,
      minStockMilli: 4000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1039.jpg',
    ),
    SampleCatalogItem(
      sku: '1040',
      name: 'Head & Shoulders Deodorant Roll-On (50ml)',
      barcode: '8901001010400',
      categoryName: catHousehold,
      priceCents: 67000,
      costCents: 59000,
      openingStockMilli: 15000,
      minStockMilli: 4000,
      unitType: UnitType.PCS,
      imageUrl: 'assets/images/products/1040.jpg',
    ),
  ];

  /// Atomically imports any missing items from the 40-item sample catalog into
  /// [session.shopId] after verifying `PosPermission.manageProducts` in SQLite.
  Future<PosResult<int>> importIntoActiveShop({
    required AuthenticatedSessionContext session,
  }) async {
    final now = _timeProvider.nowEpochMs();
    try {
      return await _db.transaction(() async {
        final auth = await DriftAuthRepository.authorizeActorInTx(
          db: _db,
          actor: session.toActorContext(),
          permission: PosPermission.manageProducts,
          nowEpochMs: now,
        );
        if (auth is PosError<UserRole>) {
          return PosError<int>(auth.message, code: auth.code);
        }

        // 1. Ensure starter categories exist for this shop
        final existingCategories = await (_db.select(_db.categories)
              ..where((t) => t.shopId.equals(session.shopId)))
            .get();
        final categoryIdByName = <String, String>{
          for (final c in existingCategories) c.name.trim().toLowerCase(): c.id,
        };

        final requiredCategories = <String>[
          catRice,
          catDairy,
          catTea,
          catBiscuits,
          catCooking,
          catHousehold,
        ];
        final newCategories = <CategoriesCompanion>[];
        for (var i = 0; i < requiredCategories.length; i++) {
          final name = requiredCategories[i];
          final key = name.toLowerCase();
          if (!categoryIdByName.containsKey(key)) {
            final id = _uuid.v4();
            categoryIdByName[key] = id;
            newCategories.add(
              CategoriesCompanion.insert(
                id: id,
                shopId: session.shopId,
                name: name,
                sortOrder: Value(i + 1),
                isActive: const Value(true),
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );
          }
        }
        if (newCategories.isNotEmpty) {
          await _db.batch((b) => b.insertAll(_db.categories, newCategories));
        }

        // 2. Skip any existing SKUs or barcodes so the import is 100% idempotent
        final existingProducts = await (_db.select(_db.products)
              ..where((t) => t.shopId.equals(session.shopId)))
            .get();
        final existingBySku = <String, ProductRow>{
          for (final p in existingProducts)
            if (p.sku != null) p.sku!.trim().toUpperCase(): p,
        };
        final existingBarcodes = <String>{
          for (final p in existingProducts)
            if (p.barcode != null) p.barcode!.trim(),
        };

        final newProducts = <ProductsCompanion>[];
        final newMovements = <StockMovementsCompanion>[];

        for (final item in items) {
          final existing = existingBySku[item.sku.toUpperCase()];
          if (existing != null) {
            if (existing.imageUrl != item.imageUrl) {
              await (_db.update(_db.products)
                    ..where((t) => t.id.equals(existing.id)))
                  .write(
                ProductsCompanion(
                  imageUrl: Value(item.imageUrl),
                  updatedAtEpochMs: Value(now),
                ),
              );
            }
            continue;
          }
          if (existingBarcodes.contains(item.barcode)) {
            continue;
          }
          final productId = _uuid.v4();
          final catId = categoryIdByName[item.categoryName.toLowerCase()];
          newProducts.add(
            ProductsCompanion.insert(
              id: productId,
              shopId: session.shopId,
              categoryId: Value(catId),
              name: item.name,
              nameSearchKey: item.name.trim().toLowerCase(),
              sku: Value(item.sku),
              barcode: Value(item.barcode),
              imageUrl: Value(item.imageUrl),
              sellingPriceCents: item.priceCents,
              costPriceCents: Value(item.costCents),
              currentStockMilli: item.openingStockMilli,
              minStockMilli: item.minStockMilli,
              unitType: Value(item.unitType),
              salesCount: const Value(0),
              lastSoldAtEpochMs: const Value(null),
              isActive: const Value(true),
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
          newMovements.add(
            StockMovementsCompanion.insert(
              id: _uuid.v4(),
              shopId: session.shopId,
              productId: productId,
              deviceId: session.deviceId,
              userId: session.userId,
              movementType: StockMovementType.OPENING_STOCK,
              quantityDeltaMilli: item.openingStockMilli,
              balanceAfterMilli: item.openingStockMilli,
              referenceId: const Value('SAMPLE_CATALOG_IMPORT'),
              note: const Value('Sample catalog opening inventory'),
              businessTimestampEpochMs: Value(now),
              syncStatus: const Value(SyncStatus.PENDING),
              createdAtEpochMs: now,
            ),
          );
        }

        if (newProducts.isNotEmpty) {
          await _db.batch((b) {
            b.insertAll(_db.products, newProducts);
            b.insertAll(_db.stockMovements, newMovements);
          });
        }

        return PosSuccess<int>(newProducts.length);
      });
    } on Object {
      return const PosError<int>(
        'Could not load sample catalog locally.',
        code: 'storageError',
      );
    }
  }
}
