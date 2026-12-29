# Phase 5 — Screen-to-Resource Map

**Date:** 2026-12-29  
Verified mapping from original Android packages to OpenJBD Flutter implementations.

## Track 1 — Overkill Solar (`com.marchingband.overkillsolar` v2.0.0)

| Screen | Original activity / source | Key resources / evidence | OpenJBD implementation | Status |
|---|---|---|---|---|
| Devices | React Native `DEVICES` tab | `orig_devices.png`, gold-bordered cards, RSSI bars, bottom scan switch | `overkill_ui.dart` (`_buildDevicesPage`) | **MATCHED** |
| Home | React Native `HOME` tab | `orig_home.png`, `mean_diff = 5.09%`, OLED `#000`, blue fill box, cell bars | `overkill_ui.dart` (`_buildHomePage`) | **MATCHED** (cleaner disconnected pill & no `-Infinity` bug) |
| Settings | React Native `SETTINGS` tab | `orig_settings.png`, 4 top icon actions (`BMS read`, `Open`, `Save`, `Write`) | `overkill_ui.dart` (`_buildSettingsPage`) | **PARTIAL** (fields show after EEPROM read) |
| Raw / Cal | React Native `CAL` tab | Replaced by OpenJBD `RAW` (`0x0A` commands + HEX log) | `overkill_ui.dart` (`_buildServicePage`) | **INTENTIONAL DIVERGENCE** |
| Toolbox | React Native `TOOLBOX` tab | `orig_toolbox.png`, `mean_diff = 13.65%`, transparent `leaf.png` | `overkill_ui.dart` (`_buildToolboxPage`) | **PARTIAL** (formula wheel omitted) |
| Help / About | React Native `HELP` tab | Replaced by `UI / ABOUT` hub | `inside_about_sheet.dart` | **INTENTIONAL DIVERGENCE** |

## Track 2 — JK BMS (`com.jktech.bmss` v6.3.01)

| Screen | Original activity / layout | Key resources / evidence | OpenJBD implementation | Status |
|---|---|---|---|---|
| Main shell | `com.jktech.bms.activity.MainActivity` / `activity_main.xml` | `#122029` top bar, `#000000` bg, `#333333` bottom bar, `#19FF01` active strip | `jk_bms_ui.dart` (`JkBmsShell`) | **MATCHED** (synced in `f245ac2`) |
| Status | `ll_home1` (`two_string_477 = Status`) | `item_cellvol_viewmodel.xml`, `#95CDFC` / `#19FF01` / `#FF1616` | `jk_bms_ui.dart` (`_buildStatusPage`) | **STATIC ONLY** (no JK hardware) |
| Home | `ll_home2` (`two_string_585 = Home`) | Dual-ring gauge, 4-col metric cards, amber status banner | `jk_bms_ui.dart` (`_buildHomePage`) | **STATIC ONLY** (no JK hardware) |
| Settings | `ll_home3` (`two_string_478 = Settings`) / `fragment_three.xml` | `item_three_*.xml`, `values-en/strings.xml` toggles & password strings | `jk_bms_ui.dart` (`_buildSettingsPage`) | **STATIC ONLY** (no JK hardware) |
| Privacy Gate | `SplashActivity` → `dialog_agreement.xml` | `orig_main.png` | Not replicated (OpenJBD has no privacy tracking/cloud) | **NOT APPLICABLE** |

## Track 3 — XiaoXiang Classic (`com.jiabaida.bms` v3.1.1026)

| Screen | Original activity / layout | Key resources / evidence | OpenJBD implementation | Status |
|---|---|---|---|---|
| Dashboard | `com.jiabaida.bms.MainActivity` | `orig_connected.png`, `main_board_bg.png`, `GaugeView`, 3 circles, 2×4 table with vertical dividers | `xiaoxiang_classic_ui.dart` (`_buildDashboard`) | **MATCHED** (dividers synced in `f245ac2`; gauge metric mapping differs) |
| Drawer Menu | `MainActivity` left drawer | `menu_connected_bg.png`, `dashboard.png`, `battery_state_ico.png`, etc. | `xiaoxiang_classic_ui.dart` (`_buildDrawer`) | **MATCHED** |
| Cells | Sub-screen (`battery_state_ico.png`) | Green cell bars with progress & delta mV | `xiaoxiang_classic_ui.dart` (`_buildCellsPage`) | **MATCHED** |
| Params | Sub-screen (`param_setting_ico.png`) | Drill-down menu with `list_icon_enter_normal.png` | `xiaoxiang_classic_ui.dart` (`_buildParamsPage`) | **MATCHED** |
| Device Scan | `orig_drawer.png` (`BMS_ка`) | BLE scan list | `xiaoxiang_classic_ui.dart` (`_buildDevicesPage`) | **MATCHED** |

## Track 4 — XiaoXiang Modern (`com.jiabaida.little_elephant` v3.2.063)

| Screen | Original activity / layout | Key resources / evidence | OpenJBD implementation | Status |
|---|---|---|---|---|
| Device List | `ScanBleDevicesActivity` / `orig_main.png` | Cyan header, `Battery` / `Screen` tabs, `Adil's u5 battery` | `xiaoxiang_ui.dart` (`_buildDevicesPage`) | **PARTIAL** (direct BLE only, no cloud/WiFi) |
| RT Dashboard | `MainV2Activity` / `orig_live_connected.png` | `#00BCE4` hero + centered white SOC arc, overlapping white sheet, 2×2 status dots, 3-col metrics | `xiaoxiang_ui.dart` (`_buildRtPage`) | **PARTIAL** (`mean_diff = 15.38%`, wrapped `T1`/`T2`/`T3` pills) |
| Control | `MainV2Activity` Control tab (`orig_control.png`) | Blocked by `"No operation permission"` in official app | `xiaoxiang_ui.dart` (`_buildControlPage`) | **MATCHED / UNLOCKED** |
| Parameter | `MainV2Activity` Parameter tab (`orig_parameter.png`) | Blocked by `"No operation permission"` in official app; 10 categories | `xiaoxiang_ui.dart` (`_buildParameterPage`) | **MATCHED / UNLOCKED** |
| Mine / About | `MainV2Activity` Mine tab | Account/cloud menu in official app | `inside_about_sheet.dart` | **INTENTIONAL DIVERGENCE** (no account/cloud) |
