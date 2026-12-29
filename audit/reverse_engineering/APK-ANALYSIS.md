# Phase 5 — Deep APK Reverse Engineering & Resource Analysis

**Date:** 2026-12-29  
**Baseline HEAD:** `f245ac2`  
**Policy:** Pulled APKs and decoded resource dumps remain strictly in local scratch storage. No proprietary executable code or copyrighted APK binaries are redistributed in this repository. No original apps were uninstalled or modified. No BMS EEPROM writes were performed.

## 1. Pulled APK Inventory

| App | Package | Version | Source | Size | SHA-256 |
|---|---|---|---|---|---|
| Overkill Solar | `com.marchingband.overkillsolar` | `2.0.0` (`22`) | Pixel 7 (`pm path`) | 69,191,182 B | `7c995dc6babf80f6d955aaafa14952917f14ac8397fd17b713f782238164458b` |
| XiaoXiang Classic | `com.jiabaida.bms` | `3.1.1026` (`27`) | Pixel 7 (`pm path`) | 4,687,216 B | `95f5f4df25bdd3bf3d0cbf42d572d051c88805f2c26f357439c988c2ff883dc6` |
| XiaoXiang Modern | `com.jiabaida.little_elephant` | `3.2.063` (`163`) | Redmi S2 (`base.apk` split) | 16,619,996 B | `d2aebdd8e90ea1878a919cdd6ceece388e7ff24dfd0139c373e827ce21b9d84a` |
| JK BMS | `com.jktech.bmss` | `6.3.01` (`275`) | Local `~/Downloads` | 28,372,311 B | `f45795e2e5bde66c031ab116de5f7c70dc043c15d4179fd3cd9f26b2380df81c` |

*Note:* `com.jiabaida.little_elephant` is installed as a split bundle (`base.apk` + `arm64_v8a`, `kk`, `ru`, `xhdpi` splits).

## 2. Technology Stack & Manifest Comparison

| App | UI Framework | `minSdk` / `targetSdk` | Activities | Permissions | Notable Permissions / Libraries |
|---|---|---|---|---|---|
| Overkill Solar | React Native + Expo + Hermes (`libhermes.so`, `libfabricjni.so`, `libexpo-modules-core.so`) | `23` / `34` | React Native single-activity | — | 4 DEX files, `arm64-v8a` |
| XiaoXiang Classic | Native Android XML/Java | `21` / `29` | 1 (`MainActivity`) | 10 | `BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION`, `INTERNET`, `WAKE_LOCK` |
| XiaoXiang Modern | Native Android XML/Java | `21` / `36` | 37 | 22 | `CAMERA`, `FLASHLIGHT`, `BLUETOOTH_PRIVILEGED`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, `INTERNET` |
| JK BMS | Native Android XML/Kotlin | `29` / `36` | 29 | 37 | `ACCESS_BACKGROUND_LOCATION`, `REQUEST_INSTALL_PACKAGES`, `WRITE_SETTINGS`, `CAMERA`, launcher badge permissions |
| **OpenJBD** | **Flutter (`universal_ble`)** | **`24` / `36`** | **1 (`MainActivity`)** | **2 runtime (API 31+)** | `BLUETOOTH_SCAN` (`neverForLocation`) + `BLUETOOTH_CONNECT` — **no internet, no camera, no location, no cloud** |

## 3. Resource Statistics (`jadx --no-src`)

| App | `layout/` | `drawable/` | `drawable-xhdpi/` | `drawable-xxhdpi/` |
|---|---|---|---|---|
| XiaoXiang Classic (`3.1.1026`) | 98 | 77 | 105 | 50 |
| XiaoXiang Modern (`3.2.063`) | 119 | 147 | 23 | 3 |
| JK BMS (`6.3.01`) | 253 | 343 | 47 | 78 |

*(Overkill Solar renders its UI through React Native/Hermes JS bundle rather than Android XML layouts.)*

## 4. Extracted Color Palettes (Verified Facts)

- **JK BMS (`colors.xml` / `activity_main.xml`):**
  - Header bar: `#122029` | Content bg: `#000000` | Bottom bar: `#333333` with **`#19FF01`** active strip
  - Card surfaces: `#2F2F2F`, `#323234`, `#38383A`
  - Accents: `#19FF01` (neon green), `#47BE50` (green), `#19C689` (teal-green), `#95CDFC` (high cell blue), `#F6A826` (warning amber), `#FF1616` (alert red)
- **XiaoXiang Modern (`colors.xml`):**
  - Primary cyan: `#00BCE4` (runtime header), `#67DAF5` (`line_blue`), `#41A8FD` (`blue_63`)
  - Light surfaces: `#FFFFFF`, `#FAFAFA`, `#F4F6F6`, `#F5F5F5`
  - Status accents: `#75B640` (`battery_green`), `#7CCD7C` (`green_7c`), `#E12328` (`battery_gred`), `#F24539` (`btn_red`)
- **XiaoXiang Classic (`3.1.1026`):**
  - Gradient background (`main_board_bg.png`), `#41A8FD` (temp circle), `#FFA500` (time/capacity circle), `#7CCD7C` (voltage/current circle), `#75B640` (green cells/switches), `#E12328` (red alert)
- **Overkill Solar (`2.0.0`):**
  - Pure OLED `#000000` background, `#333333` section bars, `#E0C200`/`#D4B800` gold accents, `#0038CC` blue cell/battery bars, `#666666` borders

## 5. Limitations & Safety Notes

- **JK BMS (`com.jktech.bmss`):** Consent/privacy dialog was **not** bypassed or auto-accepted. Interactive control testing (`Charge OFF`, `Discharge OFF`, `Auto Balance`, `Emergency Mode`) was **NOT TESTED** because the connected battery is a JBD pack (incompatible protocol).
- **Overkill Solar:** Hermes bytecode JS bundle is not Android XML; UI structure was verified through live runtime captures on Pixel 7 (`mean_diff = 5.09%` on `HOME`) and prior Hermes bundle analysis.
- **XiaoXiang Modern:** Split APK resources contain `base.apk` layouts/values; localized string tables live partly in `split_config.ru.apk` / `split_config.kk.apk`.
- **EEPROM writes:** Excluded across all apps per non-destructive HIL policy.

## 6. Prioritized Next Replication Plan

| Priority | Skin | Evidence | OpenJBD File | Proposed Change | Risk |
|---|---|---|---|---|---|
| P2 | XiaoXiang Modern | `orig_live_connected.png` (`MainV2Activity`) | `xiaoxiang_ui.dart` | Optional tall `#00BCE4` hero header with centered white SOC arc + overlapping rounded white sheet (`24px`) & 3-column metric grid | Low (layout-only) |
| P2 | Overkill Solar | `orig_toolbox.png` | `overkill_ui.dart` | Add vector 4-quadrant Ohm's Law formula wheel above calculator in `TOOLBOX` | Low (isolated widget) |
| P3 | XiaoXiang Classic | `orig_connected.png` | `xiaoxiang_classic_ui.dart` | Optional classic cell bar styling (green framed pills + right white dot) and toggleable Current/SOC gauge mode | Low |
| P0 (Release) | Android CI | `DEVICE-TEST-MATRIX.md` | `android/app/build.gradle.kts` | Configure persistent release keystore in GitHub Secrets so future APK updates install cleanly via `adb install -r` | Low |
