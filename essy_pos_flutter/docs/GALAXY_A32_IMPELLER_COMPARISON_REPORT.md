# Essy POS — Step 5: Controlled Impeller vs Skia Comparison Report (Samsung Galaxy A32)

**Date:** 2026-12-27  
**Device:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80 / ARM Mali-G52 MC2 `OpenGL ES 3.2 v1.r26p0`, Vulkan 1.1 `version=4198400`, Android 13, 1080×2400 @ 90 Hz → **11.11 ms** frame budget)  
**SDK:** Flutter `3.24.5` / Dart `3.5.4`  
**APK Binary:** Identical Step 3 Profile APK (`build/app/outputs/flutter-apk/app-profile.apk`, zero source or `AndroidManifest.xml` changes)

---

## 1. Compatibility & Renderer Verification

- **Flutter 3.24.5 Support**: Confirmed via `flutter run -h -v` (`--[no-]enable-impeller`: available on Android, not default).
- **Galaxy A32 Vulkan Support**: Confirmed via `adb shell pm list features` (`android.hardware.vulkan.version=4198400` = Vulkan 1.1, `level=1`, `compute`).
- **Build & Launch Commands Used** (exact same binary, toggled purely at runtime via Flutter Android embedding intent extras):
  ```bash
  flutter build apk --profile
  adb -s RF8R51E6SDP install -r build/app/outputs/flutter-apk/app-profile.apk

  # Skia OpenGL session
  adb -s RF8R51E6SDP shell am start -W -n lk.essypos.essy_pos_flutter/.MainActivity --ez enable-impeller false

  # Impeller Vulkan session
  adb -s RF8R51E6SDP shell am start -W -n lk.essypos.essy_pos_flutter/.MainActivity --ez enable-impeller true
  ```
- **Live Renderer Verification (`adb logcat`)**:
  - **Skia Runs 1 & 2** (`PID 20204`, `PID 20510`): No Impeller backend initialized; VM timeline recorded `GrDirectContext::flushAndSubmit` + `AndroidContextGL::SwapBuffers` (Skia OpenGL).
  - **Impeller Runs 1 & 2** (`PID 20802`, `PID 21213`): Explicitly logged:
    `I flutter : [IMPORTANT:flutter/shell/platform/android/android_context_vulkan_impeller.cc(67)] Using the Impeller rendering backend (Vulkan).`
- **Stability**: `0` crashes, `0` Vulkan `VkResult` errors, and `0` Impeller errors across all 4 sessions.

---

## 2. Controlled Benchmark Comparison (2× Skia OpenGL vs 2× Impeller Vulkan)

All 4 sessions ran back-to-back on the same unlocked device using the exact same automated interaction script and `clearVMTimeline` + `getVMTimeline` measurement method.

### A. Cold Application Startup (`am start -W TotalTime`)

| Renderer | Run 1 | Run 2 | Average | Winner |
| --- | ---: | ---: | ---: | --- |
| **Skia OpenGL** | **1,157 ms** | **1,232 ms** | **1,195 ms** | **Skia (−276 ms faster)** |
| Impeller Vulkan | 1,486 ms | 1,455 ms | 1,471 ms | — |

### B. First-Use (Cold) Cart Open/Close

| Renderer (Run) | Raster n | UI p50 / p90 | Raster p50 / p90 / max | `SurfaceFrame::Submit` p50 / p90 / max | Raster > 11.11 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Skia OpenGL (Run 1)** | 6 | `3.51` / `18.53 ms` | **`8.32`** / **`11.61`** / **`29.89 ms`** | **`5.81`** / **`8.72`** / **`20.20 ms`** | **50.0%** (`3/6`) |
| **Skia OpenGL (Run 2)** | 7 | `1.78` / `24.14 ms` | **`12.36`** / **`15.82`** / **`24.82 ms`** | **`9.17`** / **`13.74`** / **`16.64 ms`** | **57.1%** (`4/7`) |
| Impeller Vulkan (Run 1) | 7 | `1.69` / `24.81 ms` | `20.20` / `26.05` / `35.25 ms` | `19.43` / `25.35` / `34.40 ms` | 71.4% (`5/7`) |
| Impeller Vulkan (Run 2) | 6 | `0.59` / `20.11 ms` | `11.22` / `27.54` / `58.85 ms` | `10.25` / `26.86` / `58.03 ms` | 66.7% (`4/6`) |

### C. Warm Cart Open/Close ×4

| Renderer (Run) | Raster n | UI p50 / p90 | Raster p50 / p90 / max | `SurfaceFrame::Submit` p50 / p90 / max | Raster > 11.11 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Skia OpenGL (Run 1)** | 22 | `17.31` / `21.49 ms` | `11.02` / **`13.51`** / **`17.42 ms`** | **`6.45`** / **`9.09`** / **`15.14 ms`** | 50.0% (`11/22`) |
| **Skia OpenGL (Run 2)** | 20 | `16.60` / `21.09 ms` | `10.09` / **`13.37`** / **`15.10 ms`** | **`6.45`–`9.09 ms`** (`SwapBuffers max 6.12 ms`) | — |
| Impeller Vulkan (Run 1) | 21 | `17.66` / `23.54 ms` | `9.14` / `30.87` / `31.36 ms` | `8.09` / `30.15` / `30.65 ms` | 33.3% (`7/21`) |
| Impeller Vulkan (Run 2) | 22 | `15.47` / `22.34 ms` | `10.32` / `23.23` / `30.76 ms` | `9.46` / `22.46` / `30.00 ms` | 50.0% (`11/22`) |

### D. Active 6-Action Sell Benchmark (Primary Counter Workload)

| Renderer (Run) | Raster n | UI p50 / p90 | Raster p50 / p90 / max | `SurfaceFrame::Submit` p50 / p90 | Raster > 11.11 ms (90 Hz) |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Skia OpenGL (Run 1)** | 259 | `0.95` / `6.10 ms` | **`6.50`** / **`11.33`** / **`27.34 ms`** | **`5.27`** / **`9.28 ms`** | **`10.8%`** (`28/259`) |
| **Skia OpenGL (Run 2)** | 258 | `0.95` / `5.61 ms` | **`10.27`** / **`12.38`** / **`23.64 ms`** | **`8.94`** / **`11.07 ms`** | **`22.5%`** (`58/258`) |
| Impeller Vulkan (Run 1) | 271 | `0.89` / `5.04 ms` | `15.70` / `17.42` / `29.41 ms` | `14.98` / `16.55 ms` | **85.6%** (`232/271`) |
| Impeller Vulkan (Run 2) | 277 | `0.93` / `5.05 ms` | `15.73` / `17.41` / `32.22 ms` | `14.99` / `16.45 ms` | **86.6%** (`240/277`) |

### E. Sales History & Receipt Navigation

| Renderer (Run) | Raster n | UI p50 / p90 | Raster p50 / p90 / max | `SurfaceFrame::Submit` p50 / p90 | Raster > 11.11 ms (90 Hz) |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Skia OpenGL (Run 1)** | 158 | `1.17` / `1.93 ms` | **`8.17`** / **`11.76`** / **`19.78 ms`** | **`6.98`** / **`10.17 ms`** | **`18.4%`** (`29/158`) |
| **Skia OpenGL (Run 2)** | 158 | `1.08` / `1.65 ms` | **`9.88`** / **`12.35`** / **`20.22 ms`** | **`8.51`** / **`11.13 ms`** | **`25.9%`** (`41/158`) |
| Impeller Vulkan (Run 1) | 132 | `0.93` / `1.70 ms` | `12.27` / `16.56` / `46.63 ms` | `11.64` / `15.64 ms` | **75.8%** (`100/132`) |
| Impeller Vulkan (Run 2) | 131 | `0.98` / `1.67 ms` | `12.29` / `16.61` / `40.30 ms` | `11.66` / `15.74 ms` | **80.9%** (`106/131`) |

---

## 3. Technical Analysis

- **Why Impeller Vulkan regressed heavily on this device**:
  - While Impeller's CPU-side `LayerTree::Paint` was faster (`0.10 ms` vs Skia's `0.70–0.90 ms`), Impeller's **`SurfaceFrame::Submit` consistently blocked at `14.98–14.99 ms` p50** on the Galaxy A32's Mali-G52 MC2 Vulkan 1.1 (`v1.r26p0`) driver — causing **85.6%–86.6% of Sell frames** and **75.8%–80.9% of Sales frames** to miss the 90 Hz `11.11 ms` deadline (effectively capping smoothness below 60 FPS).
  - By contrast, **Skia OpenGL** achieved **`6.50–10.27 ms` Raster p50**, **`11.33–12.38 ms` p90**, and **`10.8%–22.5%`** frames > 11.11 ms on the exact same workload, with faster cold startup (`~1.20 s` vs `~1.47 s`) and half the warm Cart p90 latency (`13.4 ms` vs `23–31 ms`).
- **Remaining non-renderer bottleneck identified**:
  - Under **both** Skia and Impeller, `Warm Cart Open/Close ×4` shows `Animator::BeginFrame p50 = 15.5–17.7 ms` (`BUILD` is only `0.65 ms`, meaning the ~15 ms UI work is layout/mount of swapping the full mobile `CartPanel` vs `_SellCatalogPane` in `SellCartWorkspaceScreen`). Keeping both mounted in an `IndexedStack` on mobile (if desired later) would eliminate that single-frame toggle cost.

---

## 4. Final Decision

**Recommendation: Option 3 — Keep Skia OpenGL (do NOT adopt Impeller on Flutter 3.24.5 for Android Mali-G52 devices) and retain Steps 1, 2, and 3.**

Production `AndroidManifest.xml` and renderer configuration remain completely untouched on Skia OpenGL.
