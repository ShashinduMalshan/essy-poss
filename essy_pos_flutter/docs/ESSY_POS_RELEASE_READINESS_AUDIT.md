# Essy POS — Performance Stabilization & Release Readiness Audit

**Audit Type:** Read-Only Engineering & Device Release-Readiness Audit  
**Date:** 2026-12-27  
**Target Device:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80 / Mali-G52 MC2, Android 13, 1080×2400 @ 90 Hz)  
**SDK:** Flutter `3.24.5` / Dart `3.5.4` | **Renderer:** Skia OpenGL (retained per Step 5 experiment) | **DB Schema:** Drift v8  

---

## 1. Technical Validation Gate

| Check | Command | Status | Evidence |
| --- | --- | :---: | --- |
| Code Formatting | `dart format --set-exit-if-changed --output=none .` | **WARNING** | All 115 hand-written Dart files are formatted cleanly; 4 generated files (`lib/app/localization/generated/app_localizations*.dart`) had format diffs after `flutter gen-l10n` regeneration during build. |
| Static Analysis | `flutter analyze` | **PASS** | `No issues found! (ran in 1.8s)` |
| Automated Test Suite | `flutter test --reporter compact` | **PASS** | **138 / 138 passed** (133 prior + 5 test groups / 18 security checks in `test/features/backup_crypto_hardening_test.dart`). |
| Release APK Build | `flutter build apk --release` | **PASS** | Built `build/app/outputs/flutter-apk/app-release.apk` (`60.9 MB` universal APK), installed & verified on Galaxy A32; Phase 4.1 offline `AES-256-GCM + AAD + 600k PBKDF2` encrypted SAF backup (`191.4 KB`, `19.2 s` background isolate, peak `144.3 MB` PSS) & isolated restore verified (`docs/PHASE_4_1_CRYPTOGRAPHY_TEST_REPORT.md`). |

---

## 2. Core Functional & Architectural Audit (10 Areas)

| # | Area | Status | Evidence |
| --- | --- | :---: | --- |
| 1 | **Startup & Auth Restoration** | **PASS** | Non-blocking Drift isolate (`NativeDatabase.createInBackground`); `AuthSessionController` validates `shops.setup_completed`, `auth_sessions`, `users`, `shop_members`, and `devices`. Release APK cold start: **`1,340 ms`** (`TotalTime`), hot resume: **`126 ms`**. |
| 2 | **Sell Screen Responsiveness** | **PASS** | Steps 1–3 retained: cart rebuild isolation (`Test 9`), outer `Card(clipBehavior: Clip.none)` (`Test 10`), shadow removal. Profile Skia OpenGL 6-action Sell benchmark: UI p50 **`0.95 ms`** / p90 **`5.61–6.10 ms`**; Raster p50 **`6.50–10.27 ms`** / p90 **`11.33–12.38 ms`** (vs Impeller Vulkan `15.7 ms` p50 / `86%` > 11.11 ms). |
| 3 | **Product Search & Category Filtering** | **PASS** | Separate indexed B-Tree query paths (`barcode`, `sku`, `name`, `category`). 5,000-SKU automated benchmark: `exactBarcode=4.6 ms`, `barcodePrefix=2.2 ms`, `sku=2.2 ms`, `name=3.0 ms`, `paginatedCategory2Pages=17.5 ms`. Keyed `sellCatalogProductsProvider` reuses stream across cart updates. |
| 4 | **Cart Persistence & Quantity Updates** | **PASS** | Backed by `cart_draft_items` scoped to `(shop_id, cashier_id, device_id)`; integer milli-units & LKR cents (`LkrMoney`); unavailable product & price-change integrity gates verified by `persistent_cart_repository_test.dart` and `persistent_cart_widget_test.dart`. |
| 5 | **Checkout Transaction Reliability** | **PASS** | Single atomic SQLite transaction (sale, items, cash payment, conditional stock decrement, stock movement, sync outbox, cart clear); persistent `checkout_sessions` idempotency & crash recovery verified by `atomic_cash_checkout_test.dart`, `checkout_reliability_patch_test.dart`, and `checkout_edge_cases_audit_test.dart`. |
| 6 | **Receipt Generation & Sales History** | **PASS** | Immutable `sales` / `sale_items` snapshots; RBAC-enforced visibility (CASHIER sees own sales; OWNER/MANAGER see shop sales); Sales History & Receipt nav on Galaxy A32: UI p50 **`1.08–1.17 ms`**, Raster p50 **`8.17–9.88 ms`**. |
| 7 | **Inventory & Stock Movements** | **PASS** | Append-only `stock_movements` ledger (`OPENING_STOCK`, `PURCHASE_RECEIVED`, `MANUAL_ADJUSTMENT_IN/OUT`, `DAMAGED`, `EXPIRED`, `SALE`, `SALE_RETURN` ready); conditional stock guard prevents negative stock; idempotent `client_operation_id`; verified by `inventory_ledger_repository_test.dart` & `inventory_ui_widget_test.dart`. |
| 8 | **Cashier Switching & RBAC** | **PASS** | Centralized `RolePermissionPolicy` enforced inside repository SQLite transactions; PBKDF2-HMAC-SHA256 (32,000 iterations on worker isolate); persistent 5/10-attempt PIN lockout; shop-scoped cashier deactivation & last-owner protection verified by `auth_rbac_and_cashiers_test.dart` & `security_hardening_3b11_test.dart`. |
| 9 | **Offline Operation** | **PASS** | 100% local SQLite + 40 bundled offline product assets (`assets/images/products/1001.jpg`–`1040.jpg`, `424 KB` total); zero network dependency for onboarding, login, billing, inventory, or receipts. |
| 10 | **Memory & Long-Running Stability** | **WARNING** | Release APK (`PID 22014`) stayed lean over 3 full 5-tab + Cart + Scroll + Background/Resume stress cycles (**`132.5 MB` → `153.2 MB` TOTAL PSS**, Graphics `47.6 MB → 51.6 MB`, Dalvik `7.8 MB → 2.3 MB`, **0 crashes/exceptions**). However, a **full 20-minute continuous endurance soak** has not yet been executed on device (see Section 4). |

---

## 3. Release Configuration, Signing, Permissions & Migration Audit

| Area | Status | Findings |
| --- | :---: | --- |
| **Android Release Signing** (`android/app/build.gradle`) | **BLOCKER** *(for public store)* / **WARNING** *(for controlled local pilot)* | `buildTypes.release` currently uses `signingConfig = signingConfigs.debug`. Acceptable only for controlled internal shop-pilot sideloading; **must** be replaced with a production release keystore (loaded from outside git) before public distribution. |
| **APK Packaging Size** | **WARNING** | `app-release.apk` is `60.1 MB` (universal fat APK bundling all ABIs). Use `flutter build apk --release --split-per-abi` or `flutter build appbundle --release` for ~20 MB per-device installs. |
| **Android Permissions** (`AndroidManifest.xml`) | **PASS** | Minimal permission surface: only `android.permission.INTERNET` (prepared for future cloud sync). No camera/location/storage over-permissions. `enable-impeller` is NOT set (Skia OpenGL active). |
| **Database Schema & Migrations** (`essy_pos_database.dart`) | **PASS** | Drift schema **v8** (`v1 → v2 → v3 → v4 → v5 → v6 → v7 → v8`) additive non-destructive migrations with `PRAGMA foreign_keys = ON`, WAL enabled, `cache_size = -2000`. Automated migration tests pass across all versions. |
| **Production Demo Seeding** (`database_providers.dart`) | **PASS** | `seedDemoShopOnEmptyDatabaseProvider` defaults to `false` (fresh install routes cleanly to `/onboarding`). |
| **Uncommitted Working Tree** | **WARNING** | Working tree contains uncommitted UI redesign, v8 image catalog, and performance optimization changes since `fcde70c` (intentionally left uncommitted per user instructions). |

---

## 4. Physical Device Pilot Validation Matrix — Samsung Galaxy A32 (`RF8R51E6SDP`)

**Tested Binary:** `app-release.apk` (`versionName=1.0.0`, `versionCode=1`, non-debuggable Release build, Skia OpenGL, Android 13 / API 33)

| # | Pilot Scenario | Status | Measured Evidence & Observations |
| --- | --- | :---: | --- |
| 1 | Release APK cold startup & hot resume | **PASS** | `PID 22014`: Cold launch `1,340 ms`, Hot resume after Home backgrounding `126 ms`, `0` crashes/ANRs/SQLite/Keystore/R8 errors. |
| 2 | **Test 1 — 10-product cart** | **PASS** | Added 10 distinct products across 5 grid rows; visually verified `Current Bill (10 items)`, `Subtotal (10): Rs. 4,180.00`, `Discount: Rs. 0.00`, `Total: Rs. 4,180.00` (`pilot_02_cart_10.png`). |
| 3 | **Test 2 — Large multi-product cart (26 distinct items / 30+ units), search, categories & scroll** | **PASS** *(26 distinct / 30+ units)* | Added 26 distinct products (`Subtotal (26): Rs. 14,730.00`, `30+` total item units including qty `2` rows, `pilot_04b_cart_30plus.png`); verified `"milk"` search, `Rice & Pulses` ↔ `All Items` category switching, and smooth Cart/Sell scrolling with zero stalls or errors. |
| 4 | **Test 3 — Full cash checkout & receipt persistence** | **PASS** | Billed 2 items (`Anchor Flavoured Milk Rs. 130.00` + `Araliya Basmati Rice 1kg Rs. 460.00` = `Rs. 590.00`); tested insufficient cash (`Rs. 8` → `SHORTFALL Rs. 582.00`, CTA disabled); tapped `Rs. 1,000.00` → live `BALANCE / CHANGE: Rs. 410.00` + `Give 4 × Rs. 100, 1 × Rs. 10`; completed sale → `Receipt #C1-20261227-0008` (`pilot_06_receipt_online.png`), persisted in Sales History (`pilot_08_sales_report_verified.png`). |
| 5 | **Test 4 / Final Test A — Authentication & RBAC (10 checks)** | **PASS** *(10/10 verified on physical Galaxy A32)* | Verified on Samsung Galaxy A32 (`SM-A325F`, Android 13, `app-release.apk`, Skia OpenGL) on 2026-12-29 with manual PIN entry by the authorized Owner and temporary `Pilot Cashier` (deactivated afterward via Owner UI). Zero crashes, zero logcat errors, zero cross-cashier data leakage. Full per-check evidence in Section 4D. |
| 6 | **Test 5 — Airplane Mode offline cash sale** | **PASS** | Enabled Android Airplane Mode (`cmd connectivity airplane-mode enable` → verified `enabled` + ✈ status icon); billed `Anchor Flavoured Milk Rs. 130.00`, paid `Rs. 500.00`, Change `Rs. 370.00` → `Receipt #C1-20261227-0009` (`pilot_07_receipt_airplane_mode_verified.png`), persisted in Sales Report (`Rs. 51,390.00`, `9` transactions, `pilot_08_sales_report_verified.png`); restored Airplane Mode to `disabled`. |
| 7 | **Test 6 / Final Test B — 20-minute continuous endurance soak** | **PASS with WARNING** *(lock/unlock portion NOT TESTED)* | Ran **1,224 s (20 min 24 s) continuously**, **46 scripted cycles**, same process `PID 29027` start→end (no restart), **0 crashes, 0 ANRs, 0 app exceptions, 0 unexpected session resets**. Memory plateaued after ~10 min but GPU memory roughly doubled — see Section 4C. Lock/unlock could not be included because it needs a private PIN. |

### 4A. Confirmed Pilot Defects — Resolution & Device Re-Verification

| ID | Severity | Status | Root Cause & Fix | Before → After Device Verification (Galaxy A32 `1080×2400`) |
| --- | :---: | :---: | --- | --- |
| **DEF-PILOT-01** | **MEDIUM (UX)** | **FIXED & VERIFIED** | **Root Cause:** `_showCartOnMobile` was local widget state inside `SellCartWorkspaceScreen`, preserved across `StatefulShellRoute.indexedStack` navigations so tapping `+ Next Customer` on `ReceiptDetailScreen` returned to an empty `Current Bill (0 items)` overlay.<br>**Fix:** Lifted mobile cart overlay visibility to `mobileCartOverlayVisibleProvider` in `lib/features/cart/presentation/cart_providers.dart`; wired `SellCartWorkspaceScreen` (`sell_cart_workspace_screen.dart`) to watch/update it (leaving tablet/desktop two-pane layout untouched); reset it to `false` on checkout completion in `cart_panel.dart` and on `+ Next Customer` in `receipt_detail_screen.dart`. | **Before:** Tapping `+ Next Customer` landed on empty `Current Bill (0 items)`, requiring an extra manual `←` tap.<br>**After:** Rebuilt `app-release.apk` (`60.2 MB`), completed a live sale, tapped `+ Next Customer` → landed directly on the Sell product catalog (`Cart (0)`, decremented stock `16 pcs left`, zero empty cart overlay; `pilot_fix_02b_after_next_customer.png`). |
| **DEF-PILOT-02** | **LOW (UX)** | **FIXED & VERIFIED** | **Root Cause:** Combined vertical padding/gaps inside `CashCheckoutDialog` (`cash_checkout_dialog.dart`) pushed the 4th keypad row (`00`, `0`, `⌫`) slightly behind the pinned footer on `1080×2400` (`411×914dp`).<br>**Fix:** Tightened non-interactive vertical spacing/padding (`insetPadding` vertical `10`, header vertical `4`, body `fromLTRB(12, 10, 12, 10)`, section gaps `8dp`, keypad row gap `6dp`, card vertical padding `8–10dp`) while **increasing** keypad button height from `46dp` to **`48dp`** (`Key('checkout_keypad_<label>')`) and preserving `SingleChildScrollView` + `SafeArea` for compact screens (`360×640`). | **Before:** Bottom keypad row (`00`, `0`, `⌫`) slightly clipped behind footer unless scrolled.<br>**After:** On Galaxy A32 `1080×2400` with `TOTAL DUE Rs. 130.00`, `CASH RECEIVED 500.00`, and `BALANCE / CHANGE Rs. 370.00` + note breakdown active, all 4 keypad rows (`1–9`, `00`, `0`, `⌫`) render **100% visible and unclipped** above `COMPLETE CASH SALE` with zero scrolling (`pilot_fix_01_keypad_unclipped.png`). |
| **OBS-PILOT-03** | **LOW (UX)** | **FIXED & VERIFIED** | **Root Cause:** `CartItemModel` and `CartSummary` only checked `isProductActive` and price changes, so requested quantities exceeding live `products.current_stock_milli` were not flagged in `CartPanel` until checkout failed.<br>**Fix:** Added integer milli-unit `availableStockMilli`, `hasInsufficientStock`, `stockShortfallMilli`, `CartItemAvailability.productMissing`, and `CartSummary.insufficientStockCount` / `hasInsufficientStockItems` in `lib/features/cart/domain/cart_model.dart` (blocking `isReadyForCheckout` when stock is insufficient); switched `DriftCartRepository._buildCartQuery` (`drift_cart_repository.dart`) to a shop-scoped `LEFT JOIN products` (`readsFrom: {cartDraftItems, products}`) so missing product records surface safely as unavailable and live inventory updates refresh cart stock automatically with zero new DB subscriptions; updated `CartPanel` (`cart_panel.dart`) to render an unmistakable `NOT ENOUGH STOCK` card banner with product name, available qty, requested qty, and optional one-tap `Use <available>` button without silently reducing quantities, while replacing the checkout CTA with `cartCheckoutBlockedInsufficientStock`. Checkout-time DB validation and atomic stock decrement remain untouched and authoritative. | **Before:** `Anchor Flavoured Milk` reached cart qty `29` vs `16 pcs left` with no in-cart warning; cashier only discovered shortfall at checkout.<br>**After:** Rebuilt `app-release.apk` (`60.2 MB`) and verified on Galaxy A32 (`obs_pilot_03_05_stock_warning_29_vs_16.png`): with `Anchor Flavoured Milk (29 pcs vs 16 pcs stock)` and `Araliya Basmati Rice (3 kg vs 112 kg stock)` in the same cart, ONLY Anchor Milk shows `NOT ENOUGH STOCK — Anchor Flavoured Milk Vanilla (180ml): only 16 pcs in stock, but 29 pcs in this bill. Reduce the quantity or remove the item.` + `Use 16 pcs`, qty stays `29`, and `Charge` is replaced by `Not enough stock for some items. Reduce the quantity before payment.`. Tapping `Use 16 pcs` (`obs_pilot_03_06_after_use_available.png`) updates qty to `16`, clears the warning, keeps Rice at `3`, and immediately restores `Charge Rs. 3,460.00 →`. |

**Files Changed (Pilot UI Defect Repair):**
- `lib/features/cart/presentation/cart_providers.dart`
- `lib/features/cart/presentation/sell_cart_workspace_screen.dart`
- `lib/features/cart/presentation/cart_panel.dart`
- `lib/features/checkout/presentation/receipt_detail_screen.dart`
- `lib/features/checkout/presentation/cash_checkout_dialog.dart`
- `test/features/pilot_ui_defect_repair_test.dart` *(new — 3 widget regression tests)*

**Regression Tests Added (`test/features/pilot_ui_defect_repair_test.dart`):**
1. Mobile (`411×914`): verifies all 12 keypad keys have height `>= 48dp` and sit strictly above `COMPLETE CASH SALE`, completes sale via keypad + quick denomination, verifies `+ Next Customer` closes the mobile cart overlay (`mobileCartOverlayVisibleProvider == false`), returns to `productGridKey` with empty cart, and allows starting a new sale immediately.
2. Tablet/Desktop (`1280×800`): verifies two-pane Sell + Cart layout remains unchanged after checkout and `+ Next Customer`.
3. Compact Mobile (`360×640`): verifies `CashCheckoutDialog` renders with zero layout overflow and the pinned `COMPLETE CASH SALE` CTA remains visible and tappable.

**Files Changed (`OBS-PILOT-03` Cart Stock Availability Warning):**
- `lib/features/cart/domain/cart_model.dart`
- `lib/features/cart/data/drift_cart_repository.dart`
- `lib/features/cart/presentation/cart_panel.dart`
- `test/features/cart_stock_availability_warning_test.dart` *(new — 6 regression tests covering below/equal/above stock, live inventory reduction refresh, deactivated & missing products, multi-product mixed stock isolation, blocked checkout, and successful checkout after adjustment)*

### 4C. Final Test B — 20-Minute Endurance Evidence (2026-12-27 23:47:14 → 2026-12-28 00:07:38)

**Method:** An ADB input script (`scratch/run_20min_endurance.sh`) ran the release APK with `svc power stayon usb`. Each ~26 s cycle did: Sell → All Items → add/increase (odd cycles) or decrease (even cycles) two products → `Rice & Pulses` → `Dairy & Bakerys` → `All Items` → search `"milk"` and clear → grid scroll → open Cart → tap Proceed to Payment → Back (dialog close, **no sale committed**) → close Cart → Products (scroll) → Stock (scroll) → Sales (scroll, open receipt row, Back) → More → Sell. **Every 3rd cycle:** Home → background 3 s → resume.

| Snapshot | Elapsed | PID | TOTAL PSS | Java Heap | Native Heap | Graphics | Code | Foreground |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Start | 0 s | 29027 | **141.2 MB** | 2.3 MB | 32.1 MB | 48.9 MB | 32.9 MB | Essy POS `MainActivity` |
| 5 min | 320 s | 29027 | **167.3 MB** | 2.7 MB | 44.2 MB | 75.9 MB | 21.1 MB | Essy POS `MainActivity` |
| 10 min | 609 s | 29027 | **273.1 MB** | 5.6 MB | 51.0 MB | 157.5 MB | 33.4 MB | Essy POS `MainActivity` |
| 15 min | 904 s | 29027 | **260.4 MB** | 4.2 MB | 50.8 MB | 152.2 MB | 31.0 MB | Essy POS `MainActivity` |
| 20 min | 1,223 s | 29027 | **263.7 MB** | 4.2 MB | 50.7 MB | 154.6 MB | 31.2 MB | Essy POS `MainActivity` |

**Findings**
- **Stability: PASS.** The same PID ran for the whole test. `dumpsys activity exit-info` shows no new exit records. Logcat contains no `FATAL EXCEPTION`, `ANR in`, `E/flutter` or Essy POS `SQLiteException` (the only `FATAL`/`ANR` grep hit was the `adbd` command line itself; Samsung `SemWifiTransportLayerUtils` Play Store lookup warnings are system noise). Snapshots at 10 and 20 minutes show the authenticated Sell screen with the same signed-in user, so there was no unexpected session reset or freeze.
- **Memory: WARNING (plateau, not unbounded growth).** TOTAL PSS rose from `141 MB` to `273 MB` by 10 minutes, then stayed between `260` and `264 MB` for the last 10 minutes. Almost all of the growth was GPU memory (`Graphics 48.9 → ~155 MB`; at 20 minutes `GL mtrack 136.5 MB`, `EGL mtrack 18.1 MB`). Dart/Java heap stayed at 2–6 MB and native heap levelled off around 51 MB. This looks like Skia GPU resource and image caches filling up and then stabilising, not a Dart-level leak. It has **not** been checked on 2–3 GB RAM phones.
- **Frame pacing (Android HWUI `gfxinfo`, whole run):** 2,439 frames; p50 `23 ms`, p90 `32 ms`, p99 `57 ms`; 78.2% flagged janky. As in the earlier performance reports, `gfxinfo` measures the Android view pipeline around Flutter's surface and overstates Flutter jank, so it is **not** comparable to the Flutter timeline Raster numbers in Section 2. No visible freezes were seen in the checkpoint screenshots.
- **Coverage limits (stated honestly):**
  - The script taps fixed coordinates. Sell, category, search, quantity changes, cart totals and navigation are confirmed by the checkpoint screenshots. Opening and closing the cash checkout dialog and the receipt each cycle were scripted but **not captured on screen**.
  - Lock/unlock was **not** run because it needs a PIN. The inactivity lock correctly did **not** fire during continuous use, but that is not a test of the inactivity timeout.
  - After the run, two follow-up verification taps landed in another app the user had opened on the phone. They were discarded, and no further device input was sent.

**Observation OBS-PILOT-03 (RESOLVED & VERIFIED — 2026-12-29):** Resolved in Section 4A above with live cart stock-availability warnings, checkout gating, 6 new regression tests (`124/124` passing), and physical Galaxy A32 verification (`obs_pilot_03_05_stock_warning_29_vs_16.png`, `obs_pilot_03_06_after_use_available.png`).

### 4D. Final Test A — Physical-Device Authentication & RBAC Validation (2026-12-29)

**Device:** Samsung Galaxy A32 (`SM-A325F`, Android 13, `app-release.apk` `v1.0.0`, Skia OpenGL)  
**Security note:** All Owner and Cashier PIN entries during the final round-trip validation were entered manually on the device; no PINs are logged or stored in this report.

| # | Check | Physical Device Status | Physical-Device Evidence (Screenshots) | Separate Automated Coverage |
| --- | --- | :---: | --- | --- |
| 1 | Owner login with correct PIN | **PASS** | Manual Owner PIN sign-in via `/login` (`auth_val_17_check_owner_login.png` → `auth_val_18_owner_sell_recovered.png`; `auth_val_06_current.png`) restored `Supiri Kade` (`Shasidu Malshan · Owner`). | `auth_rbac_and_cashiers_test.dart` |
| 2 | Incorrect PINs trigger configured lockout | **PASS** | 5 incorrect PIN attempts on temporary `Pilot Cashier` triggered lockout banner + countdown: `Too many incorrect attempts. Try again in 29s.` (`auth_val_11_lockout.png`). | 5/10-attempt persistent lockout tests |
| 3 | Owner creates/manages cashier | **PASS** | Owner opened **More → Manage Cashiers** (`auth_val_04_owner_cashiers.png`), created `Pilot Cashier` (`Cashier`, `ACTIVE`, `auth_val_08_add_cashier_form.png` → `auth_val_09_cashier_created.png`), and deactivated `Pilot Cashier` cleanly afterward (`auth_val_28_deactivate_confirm.png` → `auth_val_29_active_after_cleanup.png`, `auth_val_30_inactive_confirmed.png`). | Cashier repository + UI tests (Phase 3B-3 Step 3) |
| 4 | Cashier login with correct PIN | **PASS** | After lockout expiry, `Pilot Cashier` signed in cleanly to Sell (`PC · Supiri Kade · Pilot Cashier`, `auth_val_12_cashier_sell.png`) and re-authenticated manually on round-trip (`auth_val_20_select_cashier.png` → `auth_val_21_cashier_sell_recovered.png`). | Auth repository tests |
| 5 | Cashier blocked from owner-only settings/operations | **PASS** | Under **More**, `Manage Cashiers` and `Shop Settings` are hidden/restricted for `CASHIER` (`auth_val_13_cashier_more_rbac.png`). Under **Sales**, `Supiri Kade • CASHIER` shows `Rs. 0.00 / 0 transactions / No matching sales found` (Owner's sales history isolated, `auth_val_14_cashier_sales_rbac.png`). | `RolePermissionPolicy` repository-transaction tests, route guard tests |
| 6 | Manual lock | **PASS** | Tapping **Lock Counter** immediately locked to **Counter Locked** (`auth_val_05_manual_lock.png`). | Session controller tests |
| 7 | Inactivity lock | **PASS** | Idle on Sell from `09:59` (`obs_pilot_03_06_after_use_available.png`) to `10:04` automatically transitioned to **Counter Locked** (`auth_val_01_initial.png`). | `InactivitySessionService` timer tests |
| 8 | Correct PIN restores appropriate session | **PASS** | Manual Owner PIN unlock from **Counter Locked** restored `Supiri Kade` Sell screen (`auth_val_02_owner_unlocked.png`). | Session restoration tests |
| 9 | Cashier switch clears previous in-memory state | **PASS** | Switching Owner → `Pilot Cashier` → Owner → `Pilot Cashier` → Owner cleanly updated header identity (`SM` ↔ `PC`), Sales scope, More permissions, and active cart with zero cross-cashier state leakage (`auth_val_12`, `auth_val_18`, `auth_val_21`, `auth_val_23`). | INT-03 controller reset tests |
| 10 | Cart persistence follows session policy (per cashier/device scope) | **PASS** | **Owner cart recovery:** `Anchor Flavoured Milk Vanilla (180ml)`, qty `1`, `Rs. 130.00`, zero duplicates, zero Cashier items (`auth_val_18_owner_sell_recovered.png`, `auth_val_19_owner_cart_recovered.png`, `auth_val_23_owner_final_sell.png`).<br>**Cashier cart recovery:** `Araliya Basmati Rice (1kg)`, qty `1`, `Rs. 460.00`, zero duplicates, zero Owner items (`auth_val_15_cashier_own_cart.png`, `auth_val_21_cashier_sell_recovered.png`, `auth_val_22_cashier_cart_recovered.png`). | `persistent_cart_repository_test.dart` cashier isolation |

**Post-Authentication Sanity Checks & Cleanup (2026-12-29):**
- **Products & Stock:** Accessible and accurate after auth switching (`Products (40)`, `Inventory & Stock: 40 Active Products • Rs. 309,490.00`; `auth_val_24_sanity_products.png`, `auth_val_25_sanity_stock.png`).
- **OBS-PILOT-03 Stock Warning:** Confirmed still active after auth switching (`Anchor Flavoured Milk` qty `29` vs `16 pcs` stock → `NOT ENOUGH STOCK` banner + checkout blocked; restored back to qty `1` without committing a sale; `auth_val_26_sanity_stock_block.png`).
- **Temporary Cashier Cleanup:** `Pilot Cashier` deactivated via Owner UI (`Cashier deactivated for this shop.`, removed from Active list, visible under Inactive with historical records preserved; `auth_val_29_active_after_cleanup.png`, `auth_val_30_inactive_confirmed.png`); Owner session verified active on Sell (`auth_val_31_owner_still_works.png`); zero `FATAL`/`ANR`/`E/flutter`/`SQLiteException` logcat entries.
- **Minor Cosmetic Note (Non-blocking):** The **More** tab header card still displays the static badge `"Phase 1 Foundation Placeholder"` (`auth_val_03_owner_more.png`, `auth_val_13_cashier_more_rbac.png`) — cosmetic copy cleanup recommended before public release.

### 4B. Remaining Unverified / Pre-Public-Release Items

1. **Lock/unlock cycles inside endurance soak (`NOT TESTED` during the 20-min run):** Repeat a 5-minute endurance check with manual lock/unlock every minute and capture `dumpsys meminfo` before and after.
2. **Low-RAM (2–3 GB) physical device check (`NOT TESTED`):** Confirm Skia GPU cache plateau (`~264 MB` PSS on 4–6 GB Galaxy A32) remains safe without LMK kills on entry-level 2–3 GB Android phones.

---

## 5. Final Recommendation

### Final Pilot Validation Conclusion (2026-12-29)

1. **Remaining defects:** Zero open functional or security defects. `DEF-PILOT-01`, `DEF-PILOT-02`, and `OBS-PILOT-03` are all fixed, regression-tested (**124 / 124 passing**, `flutter analyze`: **0 issues**), and verified on the physical Samsung Galaxy A32. Two non-blocking warnings remain: GPU memory plateau (`~264 MB` PSS after 10 min on Galaxy A32) and the cosmetic `"Phase 1 Foundation Placeholder"` badge on the More tab.
2. **Authentication & permissions (Test A):** **PASS (10 / 10 on physical Galaxy A32)** — Owner login, 5-attempt lockout countdown, Owner cashier creation/deactivation, Cashier login, Cashier RBAC restriction (More & Sales), manual lock, automatic inactivity lock, PIN unlock, cashier switching isolation, and bidirectional Owner ↔ Cashier cart recovery all verified with screenshots and zero logcat errors.
3. **Endurance & memory (Test B):** **PASS with WARNING** — 20 min 24 s, 46 cycles, same PID, 0 crashes/ANRs/exceptions/session resets, PSS plateaued at `260–264 MB`. Lock/unlock cycles during endurance and 2–3 GB RAM device memory remain unverified.
4. **Final Decision:** **Extended Supervised Pilot Ready** *(NOT public-release ready).*
5. **Before public release:** production release keystore (outside git), split-per-ABI APK or AAB, low-RAM (2–3 GB) multi-day field soak + lock/unlock endurance check, removing the cosmetic `"Phase 1 Foundation Placeholder"` More badge, and reviewing/committing the currently uncommitted working tree.

### Verdict: **EXTENDED SUPERVISED PILOT READY** *(All 10 Physical-Device Auth/RBAC Checks Passed; DEF-PILOT-01, DEF-PILOT-02 & OBS-PILOT-03 Verified on Device; Production Signing Key & Low-RAM Soak Required Before Public Release)*

- **Proven on Physical Galaxy A32 (`app-release.apk`, `60.2 MB`, Skia OpenGL)**:
  - Cold start `738–1,340 ms`, hot resume `126 ms`, 20-minute soak `141 → 264 MB` PSS (plateau after ~10 min), `0` crashes/ANRs/SQLite/R8 errors.
  - 10-item and 26-item (`30+` units) carts, exact integer LKR totals, shortfall rejection, unclipped `48dp` numeric keypad (`DEF-PILOT-02`), Rs. 1,000 / Rs. 500 quick-cash change + note breakdown, **full Airplane Mode offline cash checkout**, direct return to Sell catalog on `+ Next Customer` (`DEF-PILOT-01`), live in-cart stock warning + checkout block (`OBS-PILOT-03`), and **all 10/10 Authentication, RBAC, Lockout, Inactivity Lock, and Bidirectional Per-Cashier Cart Isolation checks**.
- **Remaining Limitations / Before Public Release**:
  1. **Production Release Signing Key (`BLOCKER` for public distribution)**: Replace `signingConfigs.debug` in `android/app/build.gradle` and build split-per-ABI APKs or AAB.
  2. **Low-RAM (2–3 GB) memory check & lock/unlock endurance**: Verify GPU cache plateau (`~264 MB` PSS on Galaxy A32) on entry-level 2–3 GB Android phones and run lock/unlock cycles under sustained load.
  3. **Cosmetic polish & Git hygiene**: Remove `"Phase 1 Foundation Placeholder"` label on More screen; review, commit, and tag the uncommitted working tree.

---

## 6. Phase 4 / 4.1 / 4.2 Local Backup & Restore Addendum (2026-12-29)

- **Implementation & Cryptography Hardening (Phase 4 & 4.1):** Offline-first OWNER-only Local Backup & Restore implemented (`backupVersion: 2`, `AES-256-GCM` + canonical envelope AAD + `PBKDF2-HMAC-SHA256` 600,000 iterations on background `Isolate.run`, backward-compatible with `backupVersion: 1`).
- **Workflow & Recovery Hardening (Phase 4.2 — [PHASE_4_2_RESTORE_VALIDATION_REPORT.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_2_RESTORE_VALIDATION_REPORT.md)):**
  - Fixed `REC-01` (pre-restore safety backup failure now aborts cleanly with `storageError` before mutating live tables) and `REC-02` (post-restore `initializeSession()` immediately re-binds `/login` to the restored shop/device).
  - **Quality Gates:** `dart format` clean, `flutter analyze` **0 issues**, **140 / 140** automated tests passing (including end-to-end encrypted UI backup/restore + failure matrix on isolated DB), Release APK **`60.9 MB`** built cleanly.
  - **Physical Galaxy A32 (`RF8R51E6SDP`, non-destructive):** Verified `adb install -r` data preservation (`90.9 MB` PSS), Android SAF cancel recovery, v2 encrypted file selection, wrong-passphrase rejection (`149.2 MB` PSS), valid decryption & verified preview (`265` records, `191.4 KB`, `159.8 MB` PSS), confirmation dialog cancel recovery, and 100% live `Supiri Kade` DB/cart preservation (`163.6 MB` PSS, `0` logcat errors).
  - **Open physical limitation:** Destructive live-overwrite SAF restore remains `NOT TESTED` on physical hardware (intentionally skipped to protect live `Supiri Kade` data; test on a secondary Android device before multi-shop rollout).
- **Phase 4.3 Security & Reliability Audit ([PHASE_4_3_SECURITY_RELIABILITY_AUDIT.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_3_SECURITY_RELIABILITY_AUDIT.md), [PHASE_4_3_FAILURE_RECOVERY_TEST_REPORT.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_3_FAILURE_RECOVERY_TEST_REPORT.md)):**
  - Hardened `SEC-43-01` (50 MB pre-read SAF size cap preventing OOM), `SEC-43-02` (stale preview clearing on encrypted file switch), `SEC-43-03` (early legacy v1 parameter bounds check), `REL-43-01` (staging checks for device record and non-negative stock/sales), `REL-43-02` (`markTablesUpdated` + `PRAGMA wal_checkpoint(TRUNCATE)` after restore), `REL-43-03` (sanitized user-facing errors), and `REL-43-05` (retain newest 3 safety backups).
  - **Final Gates:** `flutter analyze` **0 issues**, **144 / 144** automated tests passing (including 1,822-record 600k PBKDF2 benchmark), Release APK **`60.9 MB`**, physical Galaxy A32 SAF corrupted-file rejection & background/resume verified (`90.1 → 98.6 MB` PSS, `0` logcat errors).
