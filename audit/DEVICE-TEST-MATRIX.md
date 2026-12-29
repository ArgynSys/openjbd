# OpenJBD — Hardware-in-the-Loop Device Test Matrix

**Date:** 2026-12-29  
**Tested Build:** `main` @ `62959bc` (`versionName=2.0.0`, `versionCode=2`, CI run `52509663884`)  
**Scope:** Non-destructive Android HIL testing (no EEPROM writes, no BMS config changes, no firmware operations).

## Test Matrix

| Device | Android | Installation | Launch | UI | Navigation | Stability | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Google Pixel 7 (`panther`, `arm64-v8a`, `1080×2400`, `420 dpi`, `7.6 GB RAM`) | Android 17 (API 37) | **PARTIAL** (clean install PASS; `install -r` over prior CI build FAIL — `INSTALL_FAILED_UPDATE_INCOMPATIBLE`) | **PASS** | **PASS** | **PASS** | **PASS** | **PARTIAL** |

## Detailed Findings (Pixel 7)

### PASS
- **Cold launch & status bar:** Launches cleanly into `org.openjbd.openjbd_app/.MainActivity`. Edge-to-edge status bar icons remain visible and correctly contrasted on Overkill Solar (`#000000`), JK BMS (`#0E1A1A`), XiaoXiang 3.1 Classic (`#0D4A8C` / light subpages), and XiaoXiang (`#00BCE4`).
- **Lifecycle (background / resume):** Sending app to background (`KEYCODE_HOME`) and bringing it back to front preserves state with zero crashes or restarts.
- **Overkill Solar tabs:** `HOME` (clean `"no connected BMS"` pill), `RAW` (disabled service and HEX buttons clearly legible on OLED black), `TOOLBOX` (transparent `leaf.png` with no white background box), `UI / ABOUT` (compact one-line skin cards, readable `Русский` / `English` / `简体中文` chips, concise `OpenJBD` block and `Protocol & EEPROM` panel).
- **JK BMS:** Header displays `OpenJBD`, status banner shows `No BMS connected`, dual-ring gauge labels (`0` / `100`) clear the center pills cleanly.
- **Android 17 BLE permissions & live scan:** Tapping Bluetooth in JK BMS triggers Nearby Devices (`BLUETOOTH_SCAN` / `BLUETOOTH_CONNECT`) without requesting GPS/Location (`usesPermissionFlags="neverForLocation"` verified). After granting permission, `BLUETOOTH_SCAN=true` and `BLUETOOTH_CONNECT=true`, live BLE scan discovers nearby devices in real time inside the open JK modal, sorts the JBD battery first, and exposes a working `Disconnect` row.
- **Live read-only 16S telemetry (`SP17S005P17S40A`, SW `3.8`):** Verified live rendering across all 4 skins (`66.97 V`, `100%`, `16S`, `Δ 9–10 mV`, `Normal`, NTC temperatures). Confirmed `XiaoXiang` `Temperature Sensors` wrapped chips (`T1`, `T2`, `T3`) render with zero overflow.
- **Logcat / crashes:** Zero `FATAL`, `AndroidRuntime`, `ANR`, or unhandled Flutter exceptions observed during the session.

### PARTIAL / Known Issues
- **In-place APK upgrades (`adb install -r`):** Returned `Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE: Existing package org.openjbd.openjbd_app signatures do not match newer version]`. Root cause: `flutter_app/android/app/build.gradle.kts` signs release builds with a temporary runner debug keystore (`signingConfigs.getByName("debug")`).  
  **Remediation before public distribution:** Configure a persistent release keystore in GitHub Secrets so users can upgrade without uninstalling.

### NOT TESTED
- **Multi-device matrix (Android 8–16, non-Pixel OEM skins, compact/tablet displays):** Only one physical device (Pixel 7, Android 17) was connected during this audit.
- **EEPROM writes, MOSFET toggling, `0x0A` service commands:** Explicitly excluded per non-destructive HIL safety policy.
- **Windows / Linux physical hardware runtime checks:** Outside Android HIL scope (Linux release build & CI passed).
