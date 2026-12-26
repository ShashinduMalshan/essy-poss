# Essy POS Flutter — Architecture & Feature-First Design

## 1. Architectural Principles
1. **Offline-First Operational Autonomy**: Local Drift/SQLite (`essy_pos.db` at `schemaVersion = 2`) is the single operational source of truth on every phone and desktop PC. Checkout, search, refunds, stock ledger updates, cashier PIN verification, and local backups never block on network availability.
2. **Non-Blocking Launch & Idle-Safe Startup**:
   - `main.dart` mounts `ProviderScope(child: EssyPosApp())` immediately on frame 0 without awaiting file I/O.
   - `shopFoundationBootstrapProvider` opens and migrates SQLite on a background Dart isolate (`NativeDatabase.createInBackground`) and runs `DatabaseInitializer.ensureInitialized()` off the UI thread.
   - Zero unnecessary background sync timers or WorkManager jobs are started at launch.
3. **UI-Independent Business Logic**: Domain rules (`LkrMoney`, `TimeProvider`, `CredentialHasher`, `DatabaseInitializer`, and upcoming Phase 2–4 use cases) live in pure Dart classes with zero `BuildContext` or widget dependencies.

## 2. Implemented Phase 1 Directory Layout

```text
lib/
  main.dart                                   # Global error sanitization + ProviderScope launch
  app/
    app.dart                                  # MaterialApp.router + theme + ARB localization + non-blocking DB warmup
    router/
      app_router.dart                         # GoRouter StatefulShellRoute.indexedStack (/sell, /products, /stock, /sales, /more)
    theme/
      essy_colors.dart                        # Kade Emerald, Harvest Amber, Slate Teal & EssyExtendedColors
      essy_theme.dart                         # Material 3 Light/Dark ThemeData, tabular figures, >= 48dp touch targets
      theme_mode_controller.dart              # Riverpod Notifier<ThemeMode> (defaults to readable Light theme)
    localization/
      locale_controller.dart                  # Riverpod Notifier<Locale> (en, si, ta)
      l10n/
        app_en.arb                            # 130+ English retail POS strings
        app_si.arb                            # 130+ Sinhala (සිංහල) strings
        app_ta.arb                            # 130+ Tamil (தமிழ்) strings
      generated/
        app_localizations*.dart               # Strongly-typed generated Flutter localizations
  core/
    constants/
      pos_enums.dart                          # Exact Kotlin Room SQLite wire enums (UserRole, UnitType, StockMovementType...)
    errors/
      pos_result.dart                         # Sealed PosResult<T> (PosSuccess / PosError)
    formatting/
      lkr_money.dart                          # Exact 64-bit integer cents & milli-unit HALF_UP arithmetic (zero double)
      colombo_time.dart                       # Deterministic Asia/Colombo (UTC+05:30) business dates & receipt timestamps
    security/
      credential_hasher.dart                  # Bit-for-bit Kotlin-compatible PBKDF2-HMAC-SHA256 (32000:saltB64Url:dkB64Url)
      secure_credential_store.dart            # Platform-aware token vault with honest per-OS security guarantees
    database/
      tables/
        pos_tables.dart                       # All 16 normalized Drift tables & 41 named SQLite indexes
      essy_pos_database.dart                  # @DriftDatabase v2 + non-destructive v1->v2 migration + WAL/FK pragmas
      essy_pos_database.g.dart                # Generated Drift schema & type-safe companions/rows
      database_connection.dart                # LazyDatabase + NativeDatabase.createInBackground
      database_initializer.dart               # Atomic first-launch Sri Lankan shop, staff, category & 15-SKU seeder
      database_providers.dart                 # Riverpod dependency graph for DB, clock, secure store & bootstrap
  features/
    sell/presentation/                        # SellFoundationPlaceholderScreen (TEMPORARY PHASE 1 PLACEHOLDER -> Phase 2)
    products/presentation/                    # ProductsFoundationPlaceholderScreen (TEMPORARY PHASE 1 PLACEHOLDER -> Phase 2)
    inventory/presentation/                   # StockFoundationPlaceholderScreen (TEMPORARY PHASE 1 PLACEHOLDER -> Phase 3)
    sales/presentation/                       # SalesFoundationPlaceholderScreen (TEMPORARY PHASE 1 PLACEHOLDER -> Phase 3)
    settings/presentation/                    # MoreFoundationPlaceholderScreen (live language & theme controls + Phase 3/4 placeholders)
  shared/
    widgets/
      adaptive_pos_scaffold.dart              # Mobile NavigationBar (< 720dp) / Desktop NavigationRail (>= 720dp)
      phase1_placeholder_view.dart            # Explicit Phase 1 placeholder wrapper with live DB readiness & retry recovery
```

## 3. Security & Platform Storage Honesty
- **Cashier PINs**: Never stored in plaintext or reversible encryption; stored exclusively as `32,000`-iteration `PBKDF2-HMAC-SHA256` hashes with 16-byte `Random.secure()` salts and verified in constant time (`CredentialHasher`). Verified directly against Java 21 JCE `SecretKeyFactory("PBKDF2WithHmacSHA256")` vectors.
- **Session/Sync Token Storage (`PlatformSecureCredentialStore`)**: Explicitly surfaces `PlatformSecurityBacking` so callers know Android Keystore and iOS/macOS Keychain provide hardware-backed key isolation when available, whereas Windows DPAPI is OS-user-scoped and Linux `libsecret` requires an unlocked D-Bus Secret Service keyring (falling back cleanly to volatile in-memory session storage on headless Linux setups).
