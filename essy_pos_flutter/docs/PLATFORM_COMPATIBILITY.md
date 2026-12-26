# Essy POS Flutter — Cross-Platform & Plugin Compatibility Matrix

## 1. Target Platforms & Host Toolchain Audit

Essy POS Flutter targets **5 operating systems** from one shared Dart/Flutter codebase (`Flutter 3.24.5` stable / `Dart 3.5.4`):
1. **Android** (`minSdk = 26` / Android 8.0+, `targetSdk = 34`, 2 GB RAM budget phone optimization)
2. **Windows** (Windows 10/11 x64 desktop shop-counter POS)
3. **Linux** (x64 GTK 3 desktop POS)
4. **macOS** (macOS 10.15+ Apple Silicon / Intel desktop POS)
5. **iOS** (iOS 13.0+ iPhone / iPad mobile POS)

### Current Build Machine Verification (`Ubuntu 26.04.1 LTS x86_64`)
Audited via `flutter doctor -v` and `dpkg -l`:
- **Flutter & Dart SDK**: Installed and verified (`Flutter 3.24.5`, `Dart 3.5.4`).
- **Host Native SQLite (`libsqlite3-0` / `libsqlite3-dev` `3.46.1`)**: Installed at `/usr/lib/x86_64-linux-gnu/libsqlite3.so.0` — enables full native SQLite execution in `flutter test` (`NativeDatabase.memory()` and file-backed DB tests).
- **Android Build Toolchain**: Installed (`Android SDK 34.0.0`, `build-tools 34.0.0`, `OpenJDK 21.0.12`, `Gradle 8.12` cached). *Note*: `adb devices` shows no physical Android phone attached to this host.
- **Linux Desktop C++ Toolchain**: `libgtk-3-0t64` and `pkg-config` are present, but `clang++`, `cmake`, `ninja-build`, and `libgtk-3-dev` headers are **not currently installed** on this Linux host (`flutter build linux` requires `sudo apt install clang cmake ninja-build libgtk-3-dev`).
- **Windows / macOS / iOS Native Compilers**: Cross-compiling Windows (`.exe`), macOS (`.app`), and iOS (`.ipa`) requires their respective native host OS toolchains (Visual Studio C++ on Windows; Xcode + CocoaPods on macOS). Platform runner projects (`windows/`, `macos/`, `ios/`) are generated, configured, and kept free of platform-incompatible Dart imports so they compile cleanly on native CI/hosts.

---

## 2. Third-Party Plugin Compatibility Audit (Dart `^3.5.4` / Flutter `3.24.5`)

Every dependency was audited for null-safety, Dart 3.5 compatibility, binary size impact, and explicit platform support before selection:

| Capability | Selected Package | Android | iOS | Windows | Linux | macOS | Audit Notes & Platform Adapter Strategy |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **State Management** | `flutter_riverpod` (`2.6.1`) | Yes | Yes | Yes | Yes | Yes | Pure Dart/Flutter, zero native code, granular `select` rebuild control. |
| **Navigation** | `go_router` (`14.8.1`) | Yes | Yes | Yes | Yes | Yes | Pure Flutter, supports `StatefulShellRoute.indexedStack` for instant tab switching without losing Sell screen scroll/search state. |
| **SQLite ORM & Queries** | `drift` (`2.23.1`) + `sqlite3` (`2.9.4`) + `sqlite3_flutter_libs` (`0.5.42`) | Yes | Yes | Yes | Yes* | Yes | Bundles up-to-date SQLite C library via FFI across all 5 OSes (zero reflection, background isolate execution so main UI thread never blocks). *On Linux, uses system `libsqlite3.so` or bundled lib. |
| **App Directories** | `path_provider` (`2.1.5`) + `path` (`1.9.0`) | Yes | Yes | Yes | Yes | Yes | Resolves safe per-OS app-data database path (`getApplicationSupportDirectory()`). |
| **REST API Client** | `dio` (`5.11.1`) | Yes | Yes | Yes | Yes | Yes | Pure Dart HTTP/REST client for future Spring Boot sync APIs. |
| **Immutable Models** | `freezed_annotation` (`2.4.4`) / `freezed` (`2.5.7`) | Yes | Yes | Yes | Yes | Yes | Compile-time codegen only; zero runtime reflection bloat. |
| **PBKDF2 & SHA-256** | `crypto` (`3.0.8`) + pure Dart PBKDF2-HMAC-SHA256 | Yes | Yes | Yes | Yes | Yes | Pure Dart; zero native plugin variance across OSes; verified bit-for-bit against Java 21 JCE 32,000-iteration `PBKDF2WithHmacSHA256`. |
| **Secure Token Storage** | `flutter_secure_storage` (`9.2.4`) | Yes | Yes | Yes | Yes* | Yes | Uses Android Keystore, iOS/macOS Keychain, Windows DPAPI, and Linux `libsecret-1` (*requires `libsecret-1-dev` when building Linux desktop binary; wrapped behind `PlatformSecureCredentialStore` with safe fallback). |
| **Camera Barcode Scan** | `mobile_scanner` *(Phase 4, wrapped behind `BarcodeScannerService`)* | Yes | Yes | No* | No* | Yes | Native offline barcode scanning (`EAN-13`, `EAN-8`, `UPC-A`, `UPC-E`, `Code 128`) + torch on Android/iOS/macOS. *Windows & Linux use USB/Bluetooth HID keyboard-wedge capture + manual barcode entry dialog. |
| **Backup File Picker** | `file_picker` (`8.3.7`) | Yes | Yes | Yes | Yes* | Yes | Uses Android SAF, iOS Files, Windows Win32 dialog, macOS NSOpenPanel/NSSavePanel, and Linux `zenity`/`kdialog`/`qarma`. |
| **Background Sync** | `PlatformSyncScheduler` *(Phase 5)* | Yes | Partial* | Adapter | Adapter | Adapter | Wrapped behind `PlatformSyncScheduler`: Android uses native WorkManager; iOS uses BGTaskScheduler best-effort + foreground resume sync; Windows/Linux/macOS sync while app is open and on network reconnect. |
| **Localization & Time** | `flutter_localizations` + `intl` (`0.19.0`) | Yes | Yes | Yes | Yes | Yes | Official ARB codegen for English (`en`), Sinhala (`si`), and Tamil (`ta`) + deterministic `Asia/Colombo` (`UTC+05:30`) date/time formatting. |
| **UUID Generation** | `uuid` (`4.7.0`) | Yes | Yes | Yes | Yes | Yes | Cryptographically strong `UUIDv4` (`Uuid().v4()`) matching Kotlin `UUID.randomUUID()`. |

---

## 3. Documented Platform Differences (Honest Cross-Platform Contract)

Per Section 1, 11, and 14 of the migration specification, the following OS-level differences are explicitly architected via `lib/core/platform/` adapters rather than hidden:

1. **Barcode Input (Mobile Camera vs. Desktop Peripherals)**:
   - **Android & iOS** (and **macOS** with Continuity/FaceTime camera): Support live camera preview, automatic 1D barcode recognition (`EAN-13`, `EAN-8`, `UPC-A`, `UPC-E`, `Code 128`), flashlight toggle (where hardware torch exists), and 2,000 ms duplicate-scan suppression—plus Bluetooth/USB HID scanner input and manual entry.
   - **Windows & Linux Desktop**: Desktop shop counters in Sri Lanka use inexpensive plug-and-play **USB or Bluetooth 2.4 GHz laser/CCD barcode scanners** operating in HID keyboard-wedge mode (emitting digits rapidly followed by `Enter`), not laptop webcams. On Windows and Linux, `BarcodeScannerService` disables the camera preview button cleanly (showing a clear desktop scanner prompt) and captures rapid HID barcode keystrokes globally on the `Sell` and `Product Editor` screens alongside manual barcode entry.
2. **Background Synchronization Execution**:
   - **Android**: Supports OS-scheduled background outbox flushing when connectivity returns (WorkManager constraints: network connected, battery not low).
   - **iOS**: Apple's `BGAppRefreshTask` is opportunistic and throttled by iOS battery heuristics; therefore, sync is guaranteed on app launch, after checkout when online, and on connectivity restoration while foregrounded, with background refresh treated only as best-effort.
   - **Windows, Linux & macOS**: Desktop POS apps run foregrounded during shop hours; sync runs via an in-process periodic/connectivity-driven scheduler while the application is running (no invasive OS service/daemon installed silently).
3. **Database Migration Between Existing Kotlin Android App and Flutter App**:
   - Never open a Room-managed `essy_pos.db` directly with Drift without validation (Room maintains `room_master_table` identity hashes and Android-specific file paths).
   - Instead, existing Android Kotlin users migrate their shop data via the **tested, wire-compatible `essy-pos-local-backup` v1 JSON export/import flow**, which validates SHA-256 integrity, schema compatibility (`v1` 14-table or `v2` 16-table), and `PRAGMA foreign_key_check` in an isolated staging SQLite database before atomic import into Drift on any of the 5 target platforms.
