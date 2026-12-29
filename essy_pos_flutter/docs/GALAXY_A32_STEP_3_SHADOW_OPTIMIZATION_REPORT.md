# Essy POS — Step 3 Shadow Optimization Report (Samsung Galaxy A32)

**Date:** 2026-12-27  
**Device:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80 / Mali-G52 MC2, Android 13, 1080×2400 @ 90 Hz → **11.11 ms** frame budget)  
**Build:** Flutter `3.24.5` / Dart `3.5.4` Profile APK (`Skia OpenGL`, no backend change)

---

## 1. Shadow & Elevation Audit (Pre-Change Investigation)

| File & Widget | Effect | Blur / Spread / Opacity | Visible During | Decision |
| --- | --- | --- | --- | --- |
| `lib/features/cart/presentation/cart_panel.dart` (Summary bottom sheet) | `BoxShadow` | `blurRadius: 12`, `spread: 0`, `offset: (0, -4)`, `alpha: 0.06` light / `0.25` dark | Cart open/scroll, tablet Sell | **Removed** — replaced with `1.25px` top `BorderSide(color: colors.outlineVariant)` |
| `lib/features/checkout/presentation/receipt_detail_screen.dart` (Paper receipt card) | `BoxShadow` | `blurRadius: 14`, `spread: 0`, `offset: (0, 4)`, `alpha: 0.05` light / `0.25` dark | Receipt detail view | **Removed** — retained crisp `1px` `Border.all(color: colors.outlineVariant)` & `radius: 18` |
| `lib/features/sales/presentation/sales_receipts_screen.dart` (Net Sales KPI card) | `BoxShadow` | `blurRadius: 12`, `spread: 0`, `offset: (0, 4)`, `alpha: 0.04` light / `0.20` dark | Sales report view/scroll | **Removed** — retained crisp `1px` `Border.all(color: colors.outlineVariant)` & `radius: 18` |
| `lib/features/cart/presentation/sell_cart_workspace_screen.dart` (`FloatingActionButton.extended`, `_FloatingEmeraldCartBar`) | `Material` elevation | `elevation: 2` / `elevation: 4` | Sell screen floating dock | **Retained** — lightweight Material lift over scrolling product grid |
| `lib/app/theme/essy_theme.dart` (`cardTheme`, `appBarTheme`, `elevatedButtonTheme`) | `elevation: 0` | `0` | Global | **Unchanged** — already flat with `outlineVariant` borders |

### Root-Cause Check on the Step 2 `268.74 ms` First-Use Spike
- In Step 2, the first Cart open after cold install spiked to `GPURasterizer::Draw max = 268.74 ms` (`GrDirectContext::flushAndSubmit max = 255.21 ms`).
- After removing the `blurRadius: 12` `BoxShadow` on the Cart summary sheet in Step 3:
  - **Cold Cart Open max** dropped from **`268.74 ms` → `119.64 ms`** (`GrDirectContext::flushAndSubmit max`: **`255.21 ms` → `108.01 ms`**, **−55.5%**).
  - **Warm Cart Open/Close ×4 max** dropped to **`16.58 ms`** (`SurfaceFrame::Submit max = 8.27 ms`, `0.0% > 11.11 ms`).
- **Conclusion**: Removing the large-blur Gaussian shadow eliminated roughly half of the cold-open shader compilation spike; the remaining ~108 ms one-time cold spike is baseline Skia OpenGL first-use shader compilation for Cart widgets, which disappears completely once warm (`max 5.46 ms` flush).

---

## 2. Automated Verification

- `dart format`: Clean (3 files checked)
- `flutter analyze`: **0 issues**
- `flutter test`: **115 / 115 passed** (includes Step 1 rebuild isolation, Step 2 card boundary/clipping, Cart, Checkout, Receipt, Inventory, and Auth/RBAC suites)
- `flutter build apk --profile`: **Succeeded** (`39.1s`), installed on `RF8R51E6SDP`
- **Visual / functional regressions**: None. All rounded corners (`18–22dp`), card borders, hierarchy, contrast, cart actions, checkout math, and receipt readability are preserved.

---

## 3. Samsung Galaxy A32 Profile Benchmarks

### A. 6-Action Active Sell Benchmark Progression (Step 1 → Step 2 → Step 3 Run 1 & Run 2)

| Metric | Step 1 *(136 Raster)* | Step 2 *(252 Raster)* | Step 3 Run 1 *(258 Raster)* | Step 3 Run 2 *(265 Raster)* |
| --- | ---: | ---: | ---: | ---: |
| **UI `Animator::BeginFrame` p50 / p90** | `2.20` / `8.19 ms` | `0.90` / `5.60 ms` | `0.96` / `6.65 ms` | `1.02` / `5.83 ms` |
| **Raster `GPURasterizer::Draw` p50** | `10.66 ms` | `6.52 ms` | **`6.68 ms`** | **`6.50 ms`** |
| **Raster `GPURasterizer::Draw` p90** | `15.86 ms` | `11.49 ms` | **`11.46 ms`** | **`11.96 ms`** |
| **Raster `GPURasterizer::Draw` max** | `28.43 ms` | `268.74 ms`* | **`21.07 ms`** | **`22.39 ms`** |
| **Raster > 11.11 ms (90 Hz)** | 39.0% (`53/136`) | 11.9% (`30/252`) | **11.6%** (`30/258`) | **12.5%** (`33/265`) |
| **`SurfaceFrame::Submit` p50 / p90** | `8.71` / `12.99 ms` | `5.29` / `9.84 ms` | **`5.38`** / **`9.51 ms`** | **`5.12`** / **`10.07 ms`** |
| **`GrDirectContext::flushAndSubmit` p50 / p90 / max** | `2.74` / `9.38` / `19.94 ms` | `3.54` / `5.23` / `255.21 ms`* | **`3.63`** / **`5.82`** / **`13.47 ms`** | **`3.51`** / **`5.54`** / **`16.59 ms`** |

*\*Step 2 included a cold first-ever Cart open inside the 6-action run.*

### B. Dedicated Cart (Cold vs Warm) and Sales History / Receipt Benchmarks (Step 3)

| Benchmark | Frames (Raster) | UI p50 / p90 | Raster p50 / p90 / max | `SurfaceFrame::Submit` p50 / p90 | `flushAndSubmit` p50 / p90 / max | Raster > 11.11 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **1. Cold Cart Open/Close** | 6 | `0.02` / `19.63 ms` | `9.34` / `12.82` / **`119.64 ms`** | `6.40` / `8.30 ms` | `3.33` / `5.16` / **`108.01 ms`** | 33.3% (`2/6`) |
| **2. Warm Cart Open/Close ×4** | 20 | `17.61` / `20.93 ms` | **`8.35`** / `12.66` / **`16.58 ms`** | **`5.07`** / **`8.23 ms`** (0% > 11.1ms) | **`2.97`** / **`4.07`** / **`5.46 ms`** | 25.0% (`5/20`) |
| **5. Sales History & Receipt Nav** | 161 | `1.05` / `1.57 ms` | `8.79` / `11.78` / `21.38 ms` | `7.45` / `10.06 ms` | `1.82` / `4.25` / `16.14 ms` | 21.1% (`34/161`) |

---

## 4. Assessment & Remaining Bottlenecks

- **Recommendation**: **Retain Step 3.**
  - Removing the three low-opacity large-blur `BoxShadow`s cut the cold Cart first-open shader/raster spike by **55.5%** (`268.74 ms → 119.64 ms`), kept warm Cart `SurfaceFrame::Submit` at **0% > 11.11 ms** (`max 8.27 ms`), and held steady-state Sell Raster max tightly bounded at **`21.07–22.39 ms`** across two independent 258–265 frame runs.
- **Remaining Bottlenecks**:
  1. **Skia OpenGL cold-start shader compilation** (`~108 ms` on first-ever Cart open): inherent to Skia OpenGL on Mali-G52; **Step 5 (Impeller experiment)** is the primary candidate to test whether precompiled shaders eliminate first-use jank.
  2. **90 Hz `SurfaceFrame::Submit` floor (`5.1–7.5 ms` p50, `9.5–10.1 ms` p90)** on Mali-G52 MC2: leaves only ~1–3 ms headroom before the 11.11 ms 90 Hz deadline during heavy scrolling (`11.6–12.5%` of Sell frames > 11.11 ms).
  3. **Warm Cart screen toggle UI build/layout (`Animator::BeginFrame p50 = 17.61 ms` on the single toggle frame)** when swapping the full mobile Sell/Cart view inside `SellCartWorkspaceScreen`.
