# Essy POS — UI/UX Design System & Trilingual Localization

## 1. Design Principles for Sri Lankan Small Grocery Shops (*Kades*)
- **Daylight & Fluorescent Readability**: High-contrast ink (`#111827`) on neutral surfaces (`#F4F7F6` / `#FFFFFF`) with Kade Emerald primary (`#0B6E4F`). Dark theme tokens are also provided in `EssyTheme.kt`.
- **One-Handed Rush-Hour Ergonomics**:
  - Minimum touch target: **`48dp x 48dp`** across all chips, icon buttons, steppers, and actions.
  - Primary billing actions: `ProductBillingRow` (`minHeight = 64.dp`), `TouchNumericKeypad` (`minHeight = 52.dp`), and primary **Charge / Complete Cash Sale** buttons (`minHeight = 54.dp–56.dp` pinned above the bottom edge so compact 720p screens never scroll to confirm payment).
- **Zero Decorative Lag**: No blurred backgrounds, heavy image loaders, or transition animations. Custom vector icons (`EssyIcons.kt`) keep DEX overhead minimal.

---

## 2. Trilingual Localization (`English`, `සිංහල`, `தமிழ்`)
- **Complete Resource Externalization**:
  - `app/src/main/res/values/strings.xml` (English default)
  - `app/src/main/res/values-si/strings.xml` (Sinhala — `සිංහල`)
  - `app/src/main/res/values-ta/strings.xml` (Tamil — `தமிழ்`)
- **Script & Expansion Resilience**:
  - Sinhala and Tamil glyphs require taller vertical ascenders/descenders and ~20–35% wider horizontal phrase length than English.
  - Every interactive component uses `heightIn(min = ...)` instead of fixed `height(...)`, `FlowRow` for wrapping chips (`Language`, `Category`, `UnitType`), `weight(1f)` on text columns paired with `TextOverflow.Ellipsis` where single-line constraints apply, and `FontFamily.SansSerif` (native Android Noto Sans Sinhala / Noto Sans Tamil fallback with zero bundled font bloat).
- **Currency & Time Formatting**:
  - Currency: `LKR` formatted consistently with `tnum` tabular numerals (`Rs. 1,250.00`).
  - Timezone: `Asia/Colombo` (`UTC+05:30`).
