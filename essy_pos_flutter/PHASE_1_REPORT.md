# Essy POS Flutter — Phase 1 Completion Report (Flutter Foundation)

**Date**: 2026-12-26 (`Asia/Colombo`)  
**Flutter SDK**: `3.24.5` (stable) • **Dart SDK**: `3.5.4`  
**Original Kotlin Reference Project (`../app`)**: Preserved 100% untouched and unmodified.

---

## 1. Resolved Dependencies & Versions (`pubspec.lock`)

All dependencies were selected specifically for compatibility with Dart `^3.5.4` and Flutter `3.24.5` (`flutter_localizations` SDK pin `intl: 0.19.0`) and resolved cleanly via `flutter pub get`:

| Package | Constraint (`pubspec.yaml`) | Resolved Version (`pubspec.lock`) | Purpose |
| :--- | :--- | :--- | :--- |
| `flutter_riverpod` | `^2.5.1` | **`2.6.1`** | Compile-safe reactive state management & dependency injection |
| `go_router` | `^14.2.0` | **`14.8.1`** | Declarative routing (`StatefulShellRoute.indexedStack`) |
| `drift` | `^2.20.0` | **`2.23.1`** | Type-safe SQLite queries, migrations, transactions & streams |
| `sqlite3` | `^2.4.6` | **`2.9.4`** | Dart FFI bindings to native SQLite3 |
| `sqlite3_flutter_libs` | `^0.5.24` | **`0.5.42`** | Bundles native SQLite binaries across Android, iOS, macOS, Windows & Linux |
| `dio` | `^5.7.0` | **`5.11.1`** | HTTP/REST client foundation for future Spring Boot sync API |
| `freezed_annotation` | `^2.4.4` | **`2.4.4`** | Immutable value-model annotations (zero runtime reflection) |
| `flutter_secure_storage` | `^9.2.2` | **`9.2.4`** | Platform keyring/keystore wrapper for future sync tokens |
| `uuid` | `^4.5.0` | **`4.7.0`** | Offline `UUIDv4` primary-key and transaction-token generation |
| `crypto` | `^3.0.5` | **`3.0.8`** | Pure-Dart `HMAC-SHA256` & `SHA-256` for PBKDF2 PINs and backup digests |
| `intl` | `0.19.0` | **`0.19.0`** | Matches Flutter 3.24.5 `flutter_localizations` pin & date formatting |
| `path_provider` | `^2.1.4` | **`2.1.5`** | Per-OS application support database directory resolution |
| `path` | `^1.9.0` | **`1.9.0`** | Cross-platform filesystem path joining |
| `file_picker` | `^8.1.2` | **`8.3.7`** | Native SAF / desktop file dialogs for portable backup & restore |
| `build_runner` *(dev)* | `^2.4.12` | **`2.4.13`** | Code generation runner |
| `drift_dev` *(dev)* | `^2.20.0` | **`2.23.1`** | Compile-time SQLite schema & row generator |
| `freezed` *(dev)* | `^2.5.7` | **`2.5.7`** | Immutable model generator |
| `flutter_lints` *(dev)* | `^4.0.0` | **`4.0.0`** | Recommended Flutter static lint rules |

---

## 2. Files Created & Updated in Phase 1

### Configuration & Build
- `pubspec.yaml` & `pubspec.lock`
- `l10n.yaml`
- `android/settings.gradle` (AGP `8.7.3`, Kotlin `2.1.10`)
- `android/app/build.gradle` (`minSdk = 26`, `compileSdk = 35`, `targetSdk = 34`, `ndkVersion = "27.0.12077973"`, Java `17`)
- `android/gradle/wrapper/gradle-wrapper.properties` (Gradle `8.12`)

### Core Utilities, Security & Database (`lib/core/`)
- `lib/core/constants/pos_enums.dart` — Exact Room v2 SQLite wire-format enums (`UserRole`, `UnitType`, `SaleStatus`, `PaymentMethod`, `StockMovementType`, `SyncStatus`, `SyncEntityType`, `SyncOperation`)
- `lib/core/errors/pos_result.dart` — Sealed `PosResult<T>` (`PosSuccess<T>`, `PosError<T>`)
- `lib/core/formatting/lkr_money.dart` — Exact 64-bit integer cents & milli-unit `HALF_UP` arithmetic, formatting, parsing, and `MoneyOverflowException` bounds checking (zero `double`)
- `lib/core/formatting/colombo_time.dart` — Deterministic `Asia/Colombo` (`UTC+05:30`) `TimeProvider`, `SystemTimeProvider`, and `FixedTimeProvider`
- `lib/core/security/credential_hasher.dart` — `32,000`-iteration `PBKDF2-HMAC-SHA256` (`32000:base64UrlNoPad(salt16):base64UrlNoPad(dk32)`) with `Random.secure()` 16-byte salts and constant-time verification
- `lib/core/security/secure_credential_store.dart` — `PlatformSecureCredentialStore`, `InMemorySecureCredentialStore`, and explicit `PlatformSecurityBacking` metadata
- `lib/core/database/tables/pos_tables.dart` — All 16 normalized Drift table classes and 41 `@TableIndex` declarations
- `lib/core/database/essy_pos_database.dart` — `@DriftDatabase` (`schemaVersion = 2`), non-destructive `v1 -> v2` migration (`sale_refunds` & `sale_refund_items`), `PRAGMA foreign_keys = ON`, WAL & 2 MB cache pragmas, and foundation/ledger queries
- `lib/core/database/essy_pos_database.g.dart` — Generated Drift schema implementation
- `lib/core/database/database_connection.dart` — `LazyDatabase` + `NativeDatabase.createInBackground` background isolate opener
- `lib/core/database/database_initializer.dart` — Thread-safe atomic first-launch Sri Lankan shop seeder (`Sampath Grocery & Stores`, device `C1`, Owner/Cashier accounts, 6 categories, 15 SKUs, 15 `OPENING_STOCK` ledger movements)
- `lib/core/database/database_providers.dart` — Riverpod providers including non-blocking `shopFoundationBootstrapProvider`

### App Bootstrap, Theme, Localization & Navigation (`lib/app/`, `lib/shared/`, `lib/features/`)
- `lib/main.dart` — Sanitized error handlers + immediate `ProviderScope` launch (zero main-thread DB blocking; zero idle background workers)
- `lib/app/app.dart` — `EssyPosApp` (`MaterialApp.router`)
- `lib/app/theme/essy_colors.dart`, `lib/app/theme/essy_theme.dart`, `lib/app/theme/theme_mode_controller.dart`
- `lib/app/localization/locale_controller.dart`
- `lib/app/localization/l10n/app_en.arb`, `app_si.arb`, `app_ta.arb` + generated `lib/app/localization/generated/app_localizations*.dart`
- `lib/app/router/app_router.dart` — `GoRouter` `StatefulShellRoute.indexedStack` (`/sell` primary, `/products`, `/stock`, `/sales`, `/more`)
- `lib/shared/widgets/adaptive_pos_scaffold.dart` — Responsive `< 720dp` bottom `NavigationBar` / `>= 720dp` desktop `NavigationRail`
- `lib/shared/widgets/phase1_placeholder_view.dart` & 5 clearly marked temporary Phase 1 section placeholder screens (`sell`, `products`, `inventory`, `sales`, `settings`)

### Automated Tests (`test/`)
- `test/core/lkr_money_time_and_security_test.dart` (`10` tests)
- `test/database/database_foundation_and_migration_test.dart` (`6` tests)
- `test/features/navigation_theme_and_localization_test.dart` (`4` tests)

---

## 3. Database Schema & Generated Code Status

- **Generated Code Status**:
  - `dart run build_runner build --delete-conflicting-outputs`: **Succeeded** (`lib/core/database/essy_pos_database.g.dart` up to date, zero conflicts).
  - `flutter gen-l10n`: **Succeeded** (`app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_si.dart`, `app_localizations_ta.dart` generated cleanly across 130+ localized keys).
- **Database Schema Status (`schemaVersion = 2`)**:
  - Verified all **16 tables** (`shops`, `users`, `shop_members`, `devices`, `categories`, `products`, `customers`, `sales`, `sale_items`, `sale_refunds`, `sale_refund_items`, `payments`, `stock_movements`, `sync_events`, `device_sync_cursors`, `cart_draft_items`) and **41 named SQLite indexes** directly against `sqlite_master`.
  - Verified `PRAGMA foreign_keys = ON`, `ON DELETE RESTRICT`, `ON DELETE CASCADE`, `ON DELETE SET NULL`, unique constraints, atomic transaction rollback, cold file reopen persistence, and non-destructive `v1 (14-table) -> v2 (16-table)` migration.

---

## 4. Test & Static Analysis Results

| Verification Step | Command | Result |
| :--- | :--- | :--- |
| Dependency Resolution | `flutter pub get` | **Passed** |
| Drift Code Generation | `dart run build_runner build --delete-conflicting-outputs` | **Passed** |
| Static Analysis | `flutter analyze` | **Passed (`0` issues found)** |
| Automated Unit, DB & Widget Tests | `flutter test --reporter expanded` | **Passed (`20/20` tests passing, `0` failed)** |

*(Note: During `1.3x` text-scale testing on a narrow `360 x 640` viewport, the widget test caught a real `23 px` `AppBar` horizontal overflow with the longer Sinhala `"අන්තර්ජාලය රහිතව සූදානම්"` badge; bounded `ConstrainedBox` + ellipsis hardening was applied in `Phase1PlaceholderView` and `AdaptivePosScaffold` and re-verified across all 5 tabs in both Sinhala and Tamil.)*

---

## 5. Platform Build Results & Documented Host/Platform Limitations

| Target Platform | Phase 1 Build Status on Current Host (`Ubuntu 26.04 x86_64`) | Notes & Host Toolchain Requirements |
| :--- | :--- | :--- |
| **Android (`Debug APK`)** | **BUILT & VERIFIED** (`build/app/outputs/flutter-apk/app-debug.apk`, `192 MB` universal debug JIT APK) | Targets `minSdk = 26` (Android 8.0+). *Note*: Flutter debug APKs bundle the JIT Dart VM, VM Service, debug symbols, and native `.so` libraries for all 3 ABIs (`arm64-v8a`, `armeabi-v7a`, `x86_64`); release size auditing uses AOT `--release --split-per-abi` in Phase 7. No physical Android phone is currently attached via `adb`. |
| **Linux Desktop** | **Source & Native SQLite Verified (`flutter test`); C++ Runner Not Built on Host** | Host audit confirmed `clang++`, `cmake`, `ninja`, `libgtk-3-dev`, and `libsecret-1-dev` headers are not installed on this machine (`sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libsecret-1-dev` enables `flutter build linux`). |
| **Windows Desktop** | **Project Runner Configured; Requires Windows Host** | Flutter cannot cross-compile Win32 C++ (`windows/`) binaries from Linux; requires Windows 10/11 with Visual Studio C++ Desktop workload. |
| **macOS Desktop** | **Project Runner Configured; Requires macOS Host** | Compiling Cocoa/Swift (`macos/`) binaries requires macOS with Xcode and CocoaPods. |
| **iOS Mobile** | **Project Runner Configured; Requires macOS Host** | Compiling iOS (`ios/`) binaries and code-signing requires macOS with Xcode and CocoaPods. |

### Platform-Specific Security Limitations Documented
- **PINs & Passwords**: Stored identically across all 5 platforms in SQLite as salted `32,000`-iteration `PBKDF2-HMAC-SHA256` hashes (`CredentialHasher`), never in OS preference files or plaintext.
- **Secure Token Storage (`PlatformSecureCredentialStore`)**:
  - **Android**: Uses Android Keystore AES encryption (`EncryptedSharedPreferences`).
  - **iOS / macOS**: Uses Apple Keychain (`first_unlock_this_device`). Note that unsigned macOS debug builds may prompt for local keychain access unless code-signed with entitlements.
  - **Windows**: Uses Windows DPAPI tied to the logged-in Windows user account (software-backed if TPM is absent; any process running as the same logged-in OS user can request decryption).
  - **Linux**: Uses `libsecret` (`org.freedesktop.secrets` — GNOME Keyring / KWallet). On minimal/headless Linux kiosks without an unlocked Secret Service daemon, `PlatformSecureCredentialStore` degrades gracefully to an explicit in-memory session store (`PlatformSecurityBacking.inMemoryFallback`) rather than crashing.

---

## 6. Remaining Items for Subsequent Phases (Stopped Per Instructions)

- Phase 1 foundation is complete and verified; **Phase 2 has not been started** per instructions.
- Temporary placeholder screens (`SellFoundationPlaceholderScreen`, `ProductsFoundationPlaceholderScreen`, `StockFoundationPlaceholderScreen`, `SalesFoundationPlaceholderScreen`, and `MoreFoundationPlaceholderScreen` cashier/backup sections) are clearly tagged in code to be replaced incrementally in **Phase 2 (Core POS)**, **Phase 3 (Business Operations)**, and **Phase 4 (Reliability)**.
