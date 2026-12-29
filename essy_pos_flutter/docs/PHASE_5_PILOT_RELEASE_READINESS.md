# Essy POS — Phase 5 Pilot Release Hygiene & Operational Readiness Report

**Date:** 2026-12-29  
**Project:** `essy_pos_flutter` (`v1.0.0+1`, Drift Schema `v8`, Flutter `3.24.5` / Dart `3.5.4`, Skia OpenGL)  
**Target Device:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80, Android 13, `RF8R51E6SDP`)  
**Final Pilot Classification:** **READY FOR CONTROLLED PILOT** *(Supervised testing with documented restrictions — NOT General Release Ready until external production signing keystore & low-RAM 2–3 GB soak are completed)*

---

## 1. Stage 1 — Initial & Final Git Audit and Change Classification

- **Branch:** `main` | **HEAD:** `fcde70c`
- **Initial Phase 5 Git State:** `96` paths (`64` modified, `32` untracked).
- **Final Phase 5 Git State:** `101` paths (`66` modified: added `.gitignore` and `phase1_placeholder_view.dart`; `36` untracked: added 4 Phase 5 docs). Zero files deleted, zero `git reset`/`git clean`, zero commits or pushes performed.

### Complete Path Classification

| Category | Count | Paths |
| :--- | :---: | :--- |
| **Essential Application Source** | 51 | `lib/app/localization/**` (8), `lib/app/router/app_router.dart`, `lib/app/theme/**` (2), `lib/core/**` (8), `lib/features/authentication/presentation/**` (6), `lib/features/backup/**` (5), `lib/features/cart/**` (5), `lib/features/cashiers/**` (2), `lib/features/categories/**` (1), `lib/features/checkout/**` (3), `lib/features/inventory/**` (2), `lib/features/products/**` (4), `lib/features/sales/**` (1), `lib/features/settings/**` (3), `lib/shared/widgets/**` (6) |
| **Assets (Product Images)** | 1 dir | `assets/` (bundled offline grocery product images) |
| **Automated Tests** | 26 | `test/core/**` (1), `test/database/**` (2), `test/features/**` (23) |
| **Documentation & Audits** | 16 | `docs/ESSY_POS_*` (2), `docs/GALAXY_A32_*` (2), `docs/PHASE_4*` (8), `docs/PHASE_5_*` (4) |
| **Build / Configuration** | 4 | `android/app/src/main/AndroidManifest.xml`, `.gitignore`, `pubspec.yaml`, `pubspec.lock` |
| **Temporary Logs (Do Not Commit)** | 2 | `essy_errors.txt`, `essy_gfxinfo.txt` *(preserved on disk; exclude from commits)* |
| **Generated / Unknown** | 0 | None (generated `app_localizations*.dart` and `essy_pos_database.g.dart` are tracked source artifacts) |

---

## 2. Stage 2 — UI Release Hygiene

- **Zero `print()` calls and zero `TODO`/`FIXME` markers** in `lib/`.
- **Fixed `UI-5-01`:** Removed the development-only `"Phase 1 Foundation Placeholder"` badge from the live More screen ([more_foundation_placeholder_screen.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/settings/presentation/more_foundation_placeholder_screen.dart), [phase1_placeholder_view.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/shared/widgets/phase1_placeholder_view.dart)) — verified visually on Galaxy A32 (`p5_more_clean.png`).
- **Fixed `UI-5-02`:** Updated `backupSecurityWarning` across **English, Sinhala, and Tamil** (`app_en.arb`, `app_si.arb`, `app_ta.arb`) and regenerated l10n via `flutter gen-l10n` so it accurately encourages passphrase encryption while preserving the overwrite warning — verified visually on Galaxy A32 (`p5_backup_copy.png`).
- **Trilingual & RBAC consistency:** English, Sinhala, and Tamil all render cleanly with zero overflow across 360dp phone & tablet (`navigation_theme_and_localization_test.dart`, `cashier_management_and_shop_settings_3b3_step3_test.dart`). Owner-only routes (`/more/cashiers`, `/more/shop-settings`, `/more/backup-restore`) enforce RBAC in both UI and repository transactions.

---

## 3. Stage 4 — Source Code & Security Review Summary

| Domain | Status | Key Guarantees Verified |
| :--- | :---: | :--- |
| Authentication & PIN | **PASS** | Kotlin-compatible `PBKDF2-HMAC-SHA256` with per-user salts, 5-attempt lockout, inactivity lock, no plaintext PIN storage/logging |
| RBAC | **PASS** | Centralized `RolePermissionPolicy` enforced inside repository SQLite transactions (no nullable-actor bypasses) |
| Checkout & Cart | **PASS** | Integer LKR cents & milli-units, single-transaction SQLite commit, conditional stock guard, persistent `checkout_sessions` idempotency, per-cashier/device cart isolation |
| Inventory Ledger | **PASS** | Append-only `stock_movements`, unique `client_operation_id`, atomic stock update + ledger write, zero negative stock |
| Local Backup & Restore | **PASS** | `AES-256-GCM` + canonical envelope AAD + `PBKDF2-600k` on background isolate, 50 MB pre-read cap (`SEC-43-01`), staging DB validation (`REL-43-01`), mandatory pre-restore safety backup (`REC-01`), WAL checkpoint + Drift stream refresh (`REL-43-02`), v1 & v2 compatibility |
| Android Permissions | **PASS** | Minimal manifest: `INTERNET` + `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` only; zero dangerous storage/location/SMS permissions |
| Release Signing | **PILOT-ONLY** | Currently signed with `CN=Android Debug` (`signingConfigs.debug`). `.gitignore` hardened for `*.jks`/`*.keystore`/`key.properties`. See [PHASE_5_ANDROID_SIGNING_GUIDE.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_5_ANDROID_SIGNING_GUIDE.md). |

---

## 4. Stage 6 — Release Build & Quality Gates

| Gate | Result |
| :--- | :--- |
| `flutter gen-l10n` | **PASS** |
| `dart format` | **PASS** (`0` changes) |
| `flutter analyze` | **PASS** (`0` issues) |
| `flutter test` | **PASS** (**144 / 144** passed in 35s) |
| `flutter build apk --release` | **PASS** (`60.9 MB`, `build/app/outputs/flutter-apk/app-release.apk`) |
| Application ID / Version | `lk.essypos.essy_pos_flutter` • `versionName=1.0.0`, `versionCode=1` |
| SDK Levels | `minSdk=26`, `targetSdk=34`, `compileSdk=35` |
| Current V2 Signer | `C=US, O=Android, CN=Android Debug` (`SHA-256: 9d85a9f0243a4d1999ab5f0cbef397bf86d0d57680c3c456601a2ff7aa92d741`) |
| Galaxy A32 `adb install -r` | **PASS** (live `Supiri Kade` DB & cart preserved; `0` crashes/ANRs/logcat errors; `154.3 MB` PSS) |

---

## 5. Remaining Risks & Known Limitations

1. **Production Release Signing (`BLOCKER` for general release):** Current APK uses `signingConfigs.debug`. Switching to a production keystore later requires a clean uninstall/reinstall (backup → uninstall debug-signed APK → install production-signed APK → restore).
2. **Low-RAM (2–3 GB) Android Hardware (`MEDIUM`):** Verified on 4–6 GB Galaxy A32 (`90–264 MB` PSS); 2–3 GB devices remain untested.
3. **Physical Destructive Restore & Live Stock Writes (`MEDIUM`):** Destructive SAF restore and live stock-receiving/adjustment mutations were intentionally not executed against the live `Supiri Kade` DB; both are verified in automated isolated DB suites and should be run once on a disposable secondary Android phone.
4. **Offline-Only Pilot Scope:** Multi-device cloud sync is intentionally deferred to a future phase; single-device offline operation + manual encrypted local backups are used during the pilot.

---

## 6. Stage 8 — Proposed Logical Commit Plan (Awaiting Explicit User Approval)

**No files have been staged, committed, or pushed.** Exclude temporary dumps (`essy_pos_flutter/essy_errors.txt`, `essy_pos_flutter/essy_gfxinfo.txt`) from all commits:

1. `feat(ui): modernize Essy POS Kade Emerald design system, product images, and pilot UI fixes`
   - `essy_pos_flutter/assets/`, `essy_pos_flutter/lib/app/theme/**`, `essy_pos_flutter/lib/shared/widgets/**`, `essy_pos_flutter/lib/core/database/**`, `essy_pos_flutter/lib/features/{authentication,cart,cashiers,categories,checkout,inventory,products,sales,settings}/**`, `essy_pos_flutter/lib/app/router/app_router.dart`, `essy_pos_flutter/lib/app/localization/**`, `essy_pos_flutter/pubspec.yaml`, `essy_pos_flutter/pubspec.lock`, `essy_pos_flutter/android/app/src/main/AndroidManifest.xml`
2. `feat(backup): add offline AES-256-GCM local backup, staging restore, and security hardening`
   - `essy_pos_flutter/lib/features/backup/**`, `essy_pos_flutter/.gitignore`
3. `test: add Phase 4 and Phase 5 backup, UI redesign, stock warning, and stability test suites`
   - `essy_pos_flutter/test/**`
4. `docs: add Galaxy A32 performance, backup security audits, and Phase 5 pilot readiness guides`
   - `essy_pos_flutter/docs/**`
