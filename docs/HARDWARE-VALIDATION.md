# Hardware Validation Report

**Date:** 2026-12-30  
**Repository:** `https://github.com/ArgynSys/openjbd`  
**Current Release:** `v2.0.1`  
**Scope:** Documents actual hardware tests recorded in repository history (`62959bc`, `94e7b99`, `f5b9f67`, `33b61d4`). Untested capabilities are explicitly marked `NOT TESTED`.

## 1. Tested BMS Hardware

| BMS Model | Cells | Firmware | Connection |
| --- | --- | --- | --- |
| JBD / XiaoXiang `SP17S005P17S40A` | 16S | SW `3.8` | Bluetooth LE |
| JBD / XiaoXiang `SP17S005P17S50A` | 17S | SW `4.1` | Bluetooth LE |

Other JBD/XiaoXiang board revisions, cell counts, and firmware versions are unverified. **JK BMS hardware/protocol is not supported** (the `Graphite` theme is visual only).

## 2. Host Devices & Platforms

| Host Device | OS / Runtime | Interface |
| --- | --- | --- |
| Google Pixel 7 (`panther`, `arm64-v8a`) | Android 17 (API 37) | Flutter app (`v2.0.1` QA + HIL) |
| Xiaomi Redmi S2 (`ysl`, `arm64-v8a`) | Android 13 (API 33) | Flutter app (HIL) |
| Linux desktop | Python `openjbd-cli` (`bleak`) | Terminal CLI |

## 3. Verification Matrix

| Capability | `SP17S005P17S40A` (16S, SW `3.8`) | `SP17S005P17S50A` (17S, SW `4.1`) | Evidence |
| --- | --- | --- | --- |
| BLE discovery & connect (Android) | **PASS** (Pixel 7, Redmi S2) | **NOT TESTED** | `audit/DEVICE-TEST-MATRIX.md`, `QA-REPORT-ANDROID-v2.0.1.md` |
| Live BLE telemetry (Android) | **PASS** (Pixel 7, Redmi S2) | **NOT TESTED** | `audit/DEVICE-TEST-MATRIX.md`, `QA-REPORT-ANDROID-v2.0.1.md` |
| Live BLE telemetry (Linux CLI) | **PASS** | **PASS** | Commit `f5b9f67` (`docs/COMPATIBILITY.md`) |
| Full EEPROM backup / read (Linux CLI) | **PASS** | **PASS** | Commit `f5b9f67` (`docs/COMPATIBILITY.md`) |
| EEPROM write + readback verification (Linux CLI) | **PASS** | **PASS** | Commit `f5b9f67` (`docs/COMPATIBILITY.md`) |
| EEPROM write (Android Flutter app) | **NOT SEPARATELY LOGGED** *(maintainer confirmed write works; no raw before/after transcript archived in repo)* | **NOT TESTED** | Commit `33b61d4` |
| Android `v2.0.1` UI, themes, persistence | **PASS** (Pixel 7, post-fix regression tests in `flutter test`) | **NOT TESTED** | `QA-REPORT-ANDROID-v2.0.1.md`, `4b65a2e`, `8de8d2f` |
| MOSFET switching (`0xFB`) | **NOT TESTED** | **NOT TESTED** | Excluded from recorded HIL runs |
| Service commands (`0x0A`) | **NOT TESTED** | **NOT TESTED** | Excluded from recorded HIL runs |
| Windows / Linux GUI live BLE | **NOT TESTED** | **NOT TESTED** | Linux GUI screenshot is disconnected |

## 4. Verified EEPROM Write Parameters (Linux `openjbd-cli`)

Per commit `f5b9f67`, the following parameters were backed up, written over BLE via Factory Mode (`56 78` → `0xFA` → `28 28`), and verified via readback:

- **`SP17S005P17S40A` (16S, SW `3.8`):** `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `full_chg_mv`.
- **`SP17S005P17S50A` (17S, SW `4.1`):** `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `chg_lt_c`, `chg_lt_rel_c`, `chg_ot_c`, `chg_ot_rel_c`, `dsg_ot_c`, `dsg_ot_rel_c`, `dsg_lt_c`, `dsg_lt_rel_c`, `chg_oc_a`.

*Note on evidence gap:* Raw CLI before/after JSON dumps are not committed to the repository (intentionally excluded to avoid committing device-specific battery configs).

## 5. Known Limitations

- **Android upgrade from `v2.0.0`:** `v2.0.0` used a temporary debug key; uninstall `v2.0.0` once before installing `v2.0.1`. `v2.0.1` and newer releases use the pinned production certificate (`6C:82:6A:B9:DF:C3:D4:A9:9F:0F:7E:55:B0:03:A7:1F:90:B5:4C:0B:64:91:E3:F2:1C:51:1A:BC:8B:35:95:C2`).
- **Windows SmartScreen:** Release EXE is unsigned; Windows displays a standard warning.
- **No iOS / macOS builds:** Only Android, Linux, and Windows are built and released.
- **Safety:** OpenJBD is not a certified battery protection system. Always export a JSON backup before editing EEPROM values.
