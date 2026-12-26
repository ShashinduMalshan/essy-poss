# Essy POS (Flutter Cross-Platform Edition)

Cross-platform Flutter & Dart migration of **Essy POS** — a fast, lightweight, offline-first Point of Sale application purpose-built for Sri Lankan neighborhood grocery shops (*kades*).

Targets **Android (8.0+ / `minSdk = 26`, 2 GB RAM friendly), Windows, Linux, macOS, and iOS** from a single feature-first Clean Architecture codebase while preserving 100% of the financial, inventory ledger, RBAC, partial/full refund, trilingual (`English`, `සිංහල`, `தமிழ்`), and portable backup invariants of the reference Kotlin implementation (`../app`).

---

## Current Status: Phase 3A Completed (Inventory Ledger Foundation)

- **Original Reference Kotlin Project (`../app`)**: Preserved 100% untouched.
- **Completed Phases**:
  - **Phase 1**: Exact 64-bit `LkrMoney`, `Asia/Colombo` `TimeProvider`, Kotlin-compatible `PBKDF2-HMAC-SHA256` `CredentialHasher`, Material 3 `EssyTheme`, trilingual ARB (`en`, `si`, `ta`), Drift DB, and adaptive `GoRouter` shell.
  - **Phase 2A**: Product & Category domain, Drift v3 SKU/barcode/name/category B-Tree indexed search (`< 5.1 ms` across 5,015 SKUs), shop isolation, and full CRUD screens.
  - **Phase 2B-1**: Crash-resilient persistent shopping cart (`cart_draft_items` v4 scoped by shop/cashier/device + price snapshot), live unavailable-product & price-change confirmation handling, concurrency serialization, and functional `CartPanel` + `/sell` workspace.
  - **Phase 2B-2 (+ 2B-2.1 / 2B-2.2)**: Atomic single-transaction offline cash checkout, SQLite-persisted `checkout_sessions` (v5) recovery, conditional SQL stock decrement, immutable `ReceiptDetailScreen`, and full edge-case audit (`10/10 PASS`).
  - **Phase 3A**: Offline-first permanent inventory ledger (`stock_movements` v6 with `client_operation_id` idempotency and `business_timestamp_epoch_ms`), stock receiving & adjustments (purchase, manual in/out, damaged, expired), indexed low-stock/out-of-stock/category-total/history queries, and 5 trilingual Material 3 inventory screens.
- **Verification**:
  - `flutter analyze`: `0` issues
  - `flutter test`: `63/63` passing
  - `flutter build apk --debug`: `build/app/outputs/flutter-apk/app-debug.apk` built cleanly

### Engineering Documentation
- [Phase 3A Report (Inventory Ledger Foundation)](docs/PHASE_3A_INVENTORY_LEDGER_REPORT.md)
- [Phase 2B-2.2 Edge-Case Verification Report](docs/PHASE_2B_2_2_FINAL_EDGE_CASE_REPORT.md)
- [Phase 2B-2.1 Reliability Patch Report](docs/PHASE_2B_2_1_RELIABILITY_PATCH_REPORT.md)
- [Phase 2B-2 Report (Atomic Offline Cash Checkout)](docs/PHASE_2B_2_REPORT.md)
- [Phase 2B-1 Report (Persistent Cart Engineering)](docs/PHASE_2B_1_REPORT.md)
- [Phase 2A Report (Product & Category Management)](docs/PHASE_2A_REPORT.md)
- [Phase 1 Completion Report](PHASE_1_REPORT.md)
- [Master Migration Checklist & Source-of-Truth Audit](docs/MIGRATION_CHECKLIST.md)
- [Verified Kotlin-to-Flutter/Dart Component Mapping](docs/MIGRATION_MAPPING.md)
- [Cross-Platform & Third-Party Plugin Compatibility Matrix](docs/PLATFORM_COMPATIBILITY.md)
- [16-Table Drift / SQLite Database Schema (v2)](docs/DATABASE_SCHEMA.md)
- [Feature-First Clean Architecture](docs/ARCHITECTURE.md)
- [Material 3 UI/UX Design System](docs/DESIGN_SYSTEM.md)
- [Performance Audit & 2 GB RAM Targets](docs/PERFORMANCE_AUDIT.md)
- [Migration Testing Plan & Verification Report](docs/TESTING_REPORT.md)

---

## Development & Build Commands

```bash
# 1. Resolve dependencies & generate ARB localizations
flutter pub get
flutter gen-l10n

# 2. Generate Drift database code
dart run build_runner build --delete-conflicting-outputs

# 3. Static analysis
flutter analyze

# 4. Run automated unit, Drift SQLite, migration, and widget tests
flutter test

# 5. Build Android Debug APK
flutter build apk --debug
```
