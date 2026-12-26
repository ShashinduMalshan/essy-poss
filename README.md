# Essy POS — Offline-First Grocery POS for Sri Lankan Small Shops

Essy POS is a fast, lightweight, offline-first Android Point of Sale application engineered for neighborhood grocery shops (*kades*) in Sri Lanka. It targets affordable Android 8.0+ (`minSdk = 26`) smartphones—including 2 GB RAM devices—with zero internet required for billing, barcode scanning, inventory tracking, refunds, or local backup.

---

## Key Capabilities

- **Rush-Hour Sell Screen**:
  - Adaptive layout: compact one-handed portrait billing with sticky checkout dock on phones (`< 600dp`), automatic side-by-side two-panel POS layout on wide phones/tablets (`>= 600dp`).
  - Instant offline SQLite search by **product name**, **partial match**, or **B-Tree indexed numeric barcode**, plus **Frequent** and **Category** filter chips.
  - **Real-Time Offline CameraX + ZXing Barcode Scanner**: Live camera viewfinder, flashlight (torch) toggle, automatic 1D detection (`EAN-13`, `EAN-8`, `UPC-A`, `UPC-E`, `Code 128`) in both landscape and portrait orientations, 2-second duplicate-scan suppression, guaranteed `ImageProxy.close()`, graceful permission/no-camera fallbacks, instant add-to-cart on match, and one-tap **Create Product** dialog on unknown barcodes.
  - Built-in **Touch Numeric Keypad** (`>= 52dp` keys) for quick quantity changes (e.g., `1 -> 5` packs or `0.75 kg` loose rice/dhal) and bill discounts—avoiding slow Android soft-keyboard popups on budget phones.
- **Reliable Offline Cash Checkout**:
  - Prominent **Total Due** (`LKR / Rs.`), Sri Lankan quick rupee note buttons (`Exact`, `Rs. 100`, `Rs. 500`, `Rs. 1,000`, `Rs. 2,000`, `Rs. 5,000`), and live **Balance / Change** calculation.
  - Exact `Long` minor-unit money math (cents) and milli-unit quantities—zero `Float`/`Double` rounding errors.
  - Atomic Room/SQLite WAL `@Transaction` persisting `Sale`, snapshotted `SaleItem`s, `Payment`, `StockMovement` ledger entries, and `SyncEvent` outbox payload together.
  - Two-layer duplicate-sale protection (`Mutex` + `isSubmitting` UI lock + SQLite `UNIQUE(client_transaction_id)` idempotency).
  - Crash/LMK-resilient cart draft (`cart_draft_items`) so an interrupted bill is restored on app relaunch.
- **Complete Product Management, Refunds & RBAC**:
  - **Products**: Add, edit (`name`, `barcode`, `sellingPrice`, `costPrice`, `category`, `unitType`, `minStockLevel`), and activate/deactivate products with shop-wide duplicate barcode validation. Deactivation never deletes historical sales references and removes inactive items from unbilled cart drafts.
  - **Safe Partial & Full Refunds**: Find original sales, view item quantities and remaining refundable balances, record refund reasons, optionally return items to sellable stock via `CUSTOMER_RETURN` ledger movements, prevent over-refunding or duplicate refunds, preserve original sale records (`sale_refunds` + `sale_refund_items`), and update daily net sales reports immediately.
  - **Role-Based Access Control (RBAC)**: `OWNER`, `MANAGER`, and `CASHIER` roles enforced in both UI and repository (`CASHIER` cannot edit/deactivate products, adjust stock, perform refunds, or export/restore backups; `OWNER` required for backup/restore).
- **Local Backup & Restore (`More > Settings`)**:
  - Android Storage Access Framework (`CreateDocument` / `OpenDocument`) JSON export/import of all 16 Room business tables with UUID preservation, schema/version metadata, and canonical SHA-256 integrity checksum.
  - Isolated in-memory SQLite staging validation (`PRAGMA foreign_key_check`) before touching live tables, TOCTOU file-fingerprint check between preview and confirmation, single-transaction atomic restore, and `BackupStorageDestination` abstraction prepared for optional future cloud backup.
- **English, Sinhala (`සිංහල`) & Tamil (`தமிழ்`) Localization**:
  - Complete string externalization across `values/strings.xml`, `values-si/strings.xml`, and `values-ta/strings.xml` with instant runtime language switching in `More`.

---

## Documentation

- [Milestone 2 Verification & Audit Report](MILESTONE_2_REPORT.md)
- [System Architecture & Layered Design](docs/ARCHITECTURE.md)
- [Normalized Room / SQLite Database Schema (v2)](docs/DATABASE_SCHEMA.md)
- [Material 3 UI/UX Design System & Localization](docs/DESIGN_SYSTEM.md)
- [Performance, Low-End Compatibility & Security Audit](docs/PERFORMANCE_AUDIT.md)

---

## Setup & Build Instructions

### Prerequisites
- **JDK 17 or JDK 21** (configured for Java 21 in `gradle.properties`)
- **Android SDK Platform 34** (`ANDROID_HOME` or `sdk.dir` in `local.properties`)

### Build & Test Commands
```bash
# Run all 34 Debug + 34 Release unit, DB, barcode, refund, backup & Compose UI tests + Lint
./gradlew :app:test :app:lint

# Build Debug APK and R8-shrunk Release APK
./gradlew :app:assembleDebug :app:assembleRelease
```
- Debug APK (`13.4 MB`): `app/build/outputs/apk/debug/app-debug.apk`
- Unsigned R8-Minified Release APK (`2.30 MB`): `app/build/outputs/apk/release/app-release-unsigned.apk`

---

## Production Release Signing Guide

> **Important**: `app-release-unsigned.apk` is **unsigned** (`apksigner verify` fails with `Missing META-INF/MANIFEST.MF`) and is **not ready for public distribution or Google Play upload** until signed with a secure production release key.

1. **Generate a private upload/release keystore outside the Git repository**:
   ```bash
   keytool -genkeypair -v \
     -keystore ~/secure-keys/essy-pos-release.jks \
     -keyalg RSA -keysize 4096 -validity 9125 \
     -alias essy_pos_upload
   ```
2. **Provide signing credentials via environment variables or untracked `keystore.properties`** (never commit keystores or passwords to Git):
   - Configure `signingConfigs.create("release")` in `app/build.gradle.kts` reading `ESSY_KEYSTORE_PATH`, `ESSY_KEYSTORE_PASSWORD`, `ESSY_KEY_ALIAS`, and `ESSY_KEY_PASSWORD`, or sign aligned release artifacts via CLI:
   ```bash
   $ANDROID_HOME/build-tools/34.0.0/zipalign -v -p 4 \
     app/build/outputs/apk/release/app-release-unsigned.apk \
     app/build/outputs/apk/release/app-release-aligned.apk

   $ANDROID_HOME/build-tools/34.0.0/apksigner sign \
     --ks ~/secure-keys/essy-pos-release.jks \
     --ks-key-alias essy_pos_upload \
     --out app/build/outputs/apk/release/app-release-signed.apk \
     app/build/outputs/apk/release/app-release-aligned.apk

   $ANDROID_HOME/build-tools/34.0.0/apksigner verify --verbose \
     app/build/outputs/apk/release/app-release-signed.apk
   ```
3. **Enroll in Play App Signing** when distributing via Google Play, and store a separate offline backup of the keystore + credentials in a password manager / hardware vault.
