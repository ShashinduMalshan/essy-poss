# Essy POS Flutter — Material 3 UI/UX Design System

## 1. Visual Identity & Color Tokens (`lib/app/theme/`)
Implemented in `essy_colors.dart` and `essy_theme.dart` for both **Light** (default daylight-readable retail mode) and **Dark** themes:

- **Primary — Kade Emerald**:
  - Light: `#0B6E4F` (`onPrimary: #FFFFFF`, `primaryContainer: #C7F2E1`, `onPrimaryContainer: #002114`)
  - Dark: `#5DD6AC` (`onPrimary: #003826`, `primaryContainer: #005139`, `onPrimaryContainer: #C7F2E1`)
- **Secondary — Harvest Amber**:
  - Light: `#B45309` (`onSecondary: #FFFFFF`, `secondaryContainer: #FEF3C7`, `onSecondaryContainer: #451A03`)
  - Dark: `#FBBF24` (`onSecondary: #451A03`, `secondaryContainer: #78350F`, `onSecondaryContainer: #FEF3C7`)
- **Tertiary — Slate Teal**:
  - Light: `#1F4E5F` (`tertiaryContainer: #D2E6EE`) / Dark: `#A6CFD5` (`tertiaryContainer: #284B59`)
- **Canvas & Surfaces**:
  - Light Background `#F4F7F6`, Surface `#FFFFFF`, SurfaceVariant `#E7ECEA`, Primary Ink `#111827`, Secondary Ink `#374151`.
  - Dark Background `#0F1513`, Surface `#171F1C`, SurfaceVariant `#26312D`, Primary Ink `#E5EAE8`.
- **Semantic Extended Tokens (`EssyExtendedColors` `ThemeExtension`)**:
  - `success`: `#15803D` on `#DCFCE7` (Light) / `#4ADE80` on `#064E3B` (Dark)
  - `warning`: `#B45309` on `#FEF3C7` (Light) / `#FBBF24` on `#78350F` (Dark)
  - `error` (`ColorScheme.error`): `#BA1A1A` on `#FFDAD6` (Light) / `#FFB4AB` on `#93000A` (Dark)

## 2. Shapes, Spacing, Buttons & Inputs
- **Corner Radius Scale (`EssyShapes`)**: `extraSmall: 6dp`, `small: 10dp`, `medium: 12dp`, `large: 16dp`, `extraLarge: 20dp`.
- **Touch Target & Spacing Scale (`EssySpacing` `ThemeExtension`)**: `xs: 4dp`, `sm: 8dp`, `md: 12dp`, `lg: 16dp`, `xl: 24dp`, `minTouchTarget: 48dp`, `primaryButtonHeight: 54dp`.
- **Low-End GPU Optimization**: Uses `InkRipple.splashFactory` rather than heavy shader-sparkle ripples, zero card shadow elevation (`elevation: 0` with clean `1dp` `outlineVariant` borders), and `NoTransitionPage` tab switching for immediate 60 Hz response on 2 GB RAM devices.

## 3. Adaptive Navigation & Trilingual Script Resilience (`en`, `si`, `ta`)
- **Responsive Shell (`AdaptivePosScaffold`)**:
  - `width < 720dp` (Phones): Bottom Material 3 `NavigationBar` (`height: 68dp`, labels always shown) with **Sell** (`/sell`, primary route), **Products**, **Stock**, **Sales**, and **More**.
  - `width >= 720dp` (Tablets & Windows/Linux/macOS Desktops): Left Material 3 `NavigationRail` with brand header and live `Offline Ready` indicator.
- **Typography & Overflow Hardening**:
  - `FontFeature.tabularFigures()` (`tnum`) enabled on `displaySmall`, `headlineSmall`, `titleLarge`, `titleMedium`, `titleSmall`, and `label*` styles so LKR currency digits never shift horizontally.
  - Line heights (`1.35`–`1.45`), bounded `AppBar` status pills, and `Wrap`-based action groups prevent vertical clipping or horizontal `RenderFlex` overflow for longer Sinhala (`සිංහල`) and Tamil (`தமிழ்`) strings—verified via automated widget tests across all 5 tabs at `1.3x` accessibility text scale on a narrow `360 x 640` viewport.
