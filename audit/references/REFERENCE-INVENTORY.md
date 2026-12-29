# Reference Applications Inventory & Direct Comparison

**Date:** 2026-12-29  
**Policy:** Read-only inspection. Reference apps were never uninstalled, modified, or cleared. No EEPROM writes or BMS threshold changes were performed.

## Discovery Summary

| Track | Reference App | Package Name | Version | Device | Android | Status |
|---|---|---|---|---|---|---|
| 1 | Overkill Solar | `com.marchingband.overkillsolar` | `2.0.0` (`versionCode=22`) | Google Pixel 7 (`1080×2400`, `420 dpi`) | Android 17 (API 37) | **INSPECTED & COMPARED** |
| 2 | JK BMS | `com.jktech.bmss` | `6.3.01` (`versionCode=275`) | Google Pixel 7 (`1080×2400`) & Xiaomi Redmi S2 (`720×1440`) | Android 17 / 13 | **INSTALLED & LAUNCHED** (privacy gate; incompatible w/ JBD pack) |
| 3 | XiaoXiang Classic | `com.jiabaida.bms` | `3.1.1026` (`versionCode=27`) | Google Pixel 7 (`1080×2400`, `420 dpi`) | Android 17 (API 37) | **INSPECTED & COMPARED** (live connected 16S dashboard) |
| 4 | XiaoXiang Modern | `com.jiabaida.little_elephant` | `3.2.063` (`versionCode=163`) | Xiaomi Redmi S2 (`720×1440`, `280 dpi`) | Android 13 (API 33) | **INSPECTED & COMPARED** (`MainV2Activity` + `DeviceList`) |

---

## Track 1: Overkill Solar (Original vs OpenJBD)

- **Reference screenshots:** `audit/references/overkill/` (`orig_launch.png`, `orig_home.png`, `orig_devices.png`, `orig_settings.png`, `orig_toolbox.png`).
- **Comparison images:** `audit/references/comparisons/` (`overkill_home_overlay.png`, `overkill_home_diff.png`, `overkill_toolbox_overlay.png`, `overkill_toolbox_diff.png`).
- **Objective pixel diff (same device, same `1080×2400` resolution, disconnected state):**
  - `HOME`: **`mean_diff = 5.09%`**
  - `TOOLBOX`: **`mean_diff = 13.65%`**

### Discrepancies (Overkill Solar)
- **Intentional improvements in OpenJBD:**
  - Disconnected `HOME` screen shows a clean dark bordered `"no connected BMS"` pill instead of overlapping raw text on `"max Charge Power"`.
  - Eliminated original Overkill bugs: `"Cells Δ: -Infinity, min[0]: Infinity, max[0]: -Infinity"` and `"Manufact. date: Fri Dec 31 1999"`.
  - Replaced unintuitive top-right pencil icon with a clear `Overkill Solar ▾` skin switcher button.
  - Replaced `CAL` tab with working `RAW` (`0x0A` maintenance commands + live HEX console) and `HELP` tab with `UI / ABOUT` hub.
- **Genuine visual gaps vs original Overkill Solar:**
  - `HOME` places `Charge`/`Discharge` pill switches directly under the arrow chevrons (original places them lower in a row flanking `Power: 0.0 W`).
  - `HOME` omits the `Event counts` section and `max Charge Power` / `max Discharge Power` session rows.
  - `TOOLBOX` lacks the 4-quadrant Ohm's Law formula wheel graphic and the `RESISTOR VALUES` sub-tab.
  - `SETTINGS` hides fields until EEPROM is read (original displays disabled `NA` input boxes immediately).
  - Under Russian system locale, some Overkill labels remain hard-coded in English (`Last Updated`, `Alarms`, `Cells`, `Session Values`, `BMS Info`).

---

## Track 2: JK BMS (`com.jktech.bmss` v6.3.01)

- **Installed on:** Google Pixel 7 (Android 17) & Xiaomi Redmi S2 (Android 13) from owner-supplied `JK-BMS-Android-6.3.01-build-275.apk`.
- **Reference screenshot:** `audit/references/jk_bms/orig_main.png` (initial `SplashActivity` → oversized `User Privacy Policy Summary` dialog).
- **Hardware compatibility:** JK BMS uses its own protocol and is **not compatible** with the owner's JBD `SP17S005P17S40A` pack; used strictly as a visual design reference.
- **APK resource inspection (`jadx --no-src` — read-only, no code copied):**
  - **Main shell (`activity_main.xml`):** `#122029` top bar, `#000000` background, `#333333` bottom bar with 3 tabs (`Status` | `Home` | `Settings`) and a **`#19FF01`** bottom active indicator bar.
  - **Official palette (`colors.xml`):** `#122029` (header), `#212E30` (teal-dark), `#2F2F2F` / `#323234` / `#38383A` (cards), `#19FF01` (neon green), `#47BE50` (green), `#19C689` (teal-green), `#95CDFC` (high cell blue), `#F6A826` (warning amber), `#FF1616` (alert red).
  - **Control/Settings actions seen in `values-en/strings.xml`:** Charge/Discharge MOS toggles, Balancer control, Emergency mode, remote/APP on-off states, password verification/change.
- **Discrepancies vs OpenJBD `JK BMS` skin:** OpenJBD uses `#0E1A1A` top bar (vs `#122029`), `#1A1A1A` bottom bar (vs `#333333`), `#2EE64B` active icon tint (without the `#19FF01` bottom indicator strip), and adds a 4th `UI / About` tab. Live dashboard overlay comparison remains **NOT TESTED** because the app is blocked by the privacy/Bluetooth gate without JK hardware.

---

## Track 3: XiaoXiang Classic (`com.jiabaida.bms` v3.1.1026)

- **Reference screenshots:** `audit/references/xiaoxiang_classic/` (`orig_main.png` splash, `orig_drawer.png` BLE scan screen `"BMS_ка"`, `orig_connected.png` live 16S dashboard).
- **Comparison images:** `audit/references/comparisons/xiaoxiang_classic_overlay.png`, `xiaoxiang_classic_diff.png`.
- **Objective pixel diff (same Pixel 7 `1080×2400`, live 16S BMS connected):** **`mean_diff = 25.64%`** (visual skeleton — `main_board_bg.png`, `GaugeView`, 3 staggered circles, 2×4 table, MOSFET switches, bottom 3-icon toolbar — aligns almost pixel-for-pixel; diff comes mainly from mapped metrics and cell bar style).
- **Genuine discrepancies vs original `com.jiabaida.bms` v3.1.1026:**
  - **Gauge center / needle:** Original shows **Current (`0.0 A`)** in the center with the needle at 0 (bottom-left) and `0% / 100% / 100%` labels inside the thick green bottom capacity arc; OpenJBD shows **SOC (`100%`)** + pack voltage (`66.97 V`) with the needle tracking SOC%.
  - **3 colored circles:** Original displays **Temperature (`°C`)**, **Time remaining (`22:13`)**, and **Pack Voltage (`67.0 V`)**; OpenJBD displays **Temperature (`°C`)**, **Remaining Ah (`40.0 Ah`)**, and **Current (`0.0 A`)**.
  - **Cell list styling:** Original renders framed bright-green battery bars with a white round cap dot on the right; OpenJBD renders translucent dark rows (`#1`–`#16`).
  - **4-column summary rows:** Original includes thin vertical `1px` dividers between columns.

---

## Track 4: XiaoXiang Modern (`com.jiabaida.little_elephant` v3.2.063)

- **Reference screenshots:** `audit/references/xiaoxiang_modern/` (`orig_main.png` `DeviceList`, `orig_connected.png` disconnected `MainV2Activity`, `orig_live_connected.png` live 16S `MainV2Activity`, `orig_control.png`, `orig_parameter.png`).
- **Comparison images:** `audit/references/comparisons/xiaoxiang_modern_overlay.png`, `xiaoxiang_modern_diff.png`, `xiaoxiang_modern_live_overlay.png`, `xiaoxiang_modern_live_diff.png`.
- **Objective pixel diff:** **`mean_diff = 15.38%`** (live 16S connected, `720×1440`).
- **Note:** Tapping `Control` and `Parameter` in the official app displays **`"No operation permission"`** toast — demonstrating why OpenJBD exists.
- **Genuine visual discrepancies vs original `MainV2Activity`:**
  - **Hero header:** Original uses a tall full-width `#00BCE4` cyan hero (~35% height) with a **large centered white SOC arc** (`SOC` + large `%`), left `DeviceList` action, and right icon; OpenJBD uses a compact AppBar + small left-aligned arc inside a white card.
  - **Content sheet:** Original overlays a rounded white sheet (`borderRadius.top ≈ 24`) directly onto the cyan hero with a **2×2 status dot grid** (`ChgMos`, `Balance`, `DisMos`, `Protection`) followed by a **3-column cyan-icon metric grid** (`TotalVolt`, `Current`, `Power`, `VolHigh`, `VolLow`, `VolDiff`, `AveVol`, `Cycle-Index`).
  - **Bottom bar order:** Original uses `History` | `Control` | **`RT`** (center) | `Parameter` | `Mine`; OpenJBD uses `Monitor` | `Control` | `Parameter` | `BLE` | `UI / About`.
  - Original `DeviceList` adds `Battery` / `Screen` tabs, search/QR icons, and `"using wifi"` pill — OpenJBD intentionally focuses on direct BLE without cloud/WiFi clutter.

---

## Prioritized Follow-Up Plan (Optional Polish)

1. **P1 (Quick win):** Complete Russian localization for remaining hard-coded English labels in `Overkill Solar` (`overkill_ui.dart`).
2. **P2 (Visual parity — Overkill):** Add a clean vector **Ohm's Law formula wheel** above the calculator in `TOOLBOX`, and optionally add `Event counts` / `max Power` session rows on `HOME` if desired.
3. **P3 (Reference completion):** Capture connected dashboard screenshots of `XiaoXiang Classic`, `XiaoXiang Modern`, and install/connect a device with original `JK BMS` to complete Tracks 2–4 overlay comparisons.
