# OpenJBD — Hardware-in-the-Loop Device Test Matrix

**Date:** 2026-12-29  
**Tested Build:** `main` @ `62959bc` (`versionName=2.0.0`, `versionCode=2`, CI run `52509663884`)  
**Scope:** Non-destructive Android HIL testing (no EEPROM writes, no BMS config changes, no firmware operations).

## Test Matrix

| Device | Android | Installation | Launch | UI | Navigation | Stability | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Google Pixel 7 (`panther`, `arm64-v8a`, `1080×2400`, `420 dpi`, `7.6 GB RAM`, BLE) | Android 17 (API 37) | **PARTIAL** (clean install PASS; `install -r` over prior CI build FAIL — `INSTALL_FAILED_UPDATE_INCOMPATIBLE`) | **PASS** | **PASS** | **PASS** | **PASS** | **PARTIAL** |
| Xiaomi Redmi S2 (`ysl`, `arm64-v8a`, `720×1440`, `280 dpi`, `3.6 GB RAM`, BLE, 3-button nav, `ru` locale) | Android 13 (API 33) | **PASS** | **PASS** (`1.19s`) | **PARTIAL** (clean layout & 3-button nav; minor mixed EN/RU labels in Overkill skin) | **PASS** | **PASS** | **PARTIAL** |
| Samsung GT-S7500 (`trebon`, `armeabi-v7a`, `320×480`, `150 dpi`, `443 MB RAM`, **no BLE**) | Android 4.4.4 (API 19) | **NOT APPLICABLE** (`API 19 < minSdk 24`) | **NOT APPLICABLE** | **NOT APPLICABLE** | **NOT APPLICABLE** | **NOT APPLICABLE** | **NOT APPLICABLE** |

## Per-Device Findings

### 1. Google Pixel 7 (Android 17, API 37)
- **PASS:** Cold launch, edge-to-edge status bar contrast across all 4 skins, background/resume (`KEYCODE_HOME` → `am start`), Overkill `HOME` / `RAW` / `TOOLBOX` (transparent `leaf.png`) / `UI / ABOUT`, JK BMS live BLE modal (`Disconnect` + JBD-first sorting), `XiaoXiang` wrapped `T1`/`T2`/`T3` temperature pills, `XiaoXiang 3.1` dashboard, live 16S read-only telemetry (`SP17S005P17S40A`, SW `3.8`, `66.97 V`, `100%`).
- **PASS (logcat):** Zero `FATAL`, `AndroidRuntime`, `ANR`, or unhandled Flutter exceptions.
- **PARTIAL (APK upgrade):** `adb install -r` over a prior CI build returned `INSTALL_FAILED_UPDATE_INCOMPATIBLE` because release builds still use a temporary runner debug keystore (`signingConfigs.getByName("debug")` in `flutter_app/android/app/build.gradle.kts`).

### 2. Xiaomi Redmi S2 (Android 13, API 33)
- **PASS:** Clean `adb install -r`, fast cold launch (`1s 188ms`), background/resume, edge-to-edge status bar + **3-button navigation bar** insets cleanly padded by `SafeArea`.
- **PASS (narrow `720×1440` layout):** Zero `RenderFlex` overflows across `DEVICES`, `HOME`, `RAW`, `TOOLBOX`, and `UI / ABOUT` (`Внешний вид`, `Язык`, `OpenJBD`, `Протокол и EEPROM`).
- **PASS (live BLE):** Nearby Devices (`BLUETOOTH_SCAN` / `BLUETOOTH_CONNECT`) granted without Location; connected live to `SP17S005P17S40A` and streamed color-coded `TX`/`RX` HEX frames (`0x03`, `0x04`, `0x05`) in the `RAW` console.
- **PASS (logcat):** Zero `FATAL`, `AndroidRuntime`, `ANR`, or unhandled Flutter exceptions.
- **Minor UI note (PARTIAL):** Under Russian system locale, `Overkill Solar` mixes Russian (`Заряд`, `Разряд`, `Мощность`, `Датчики температуры`) with hard-coded English Overkill labels (`Last Updated`, `Alarms`, `Cells`, `Session Values`, `BMS Info`, `no connected BMS`).

### 3. Samsung GT-S7500 (Android 4.4.4, API 19)
- **NOT APPLICABLE:** Hardware and OS fall below minimum requirements (`API 19 < minSdk 24`, no `android.hardware.bluetooth_le` feature, `443 MB RAM`). Left completely unmodified per device safety rules.

## NOT TESTED
- **EEPROM writes, MOSFET toggling, `0x0A` service commands:** Excluded per non-destructive HIL safety policy.
- **Tablets / landscape orientation / foldables / Samsung OneUI / MIUI 14+:** Not connected during this audit.
- **Windows / Linux physical hardware runtime checks:** Outside Android HIL scope (Linux release build & CI passed).
