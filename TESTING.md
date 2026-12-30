# External Testing Guide

This guide describes how to test **OpenJBD** safely across three levels. Stop at the level appropriate for your hardware and experience.

> **Safety notice:** Do not change protection thresholds, current limits, MOSFET states, or send unknown service/raw HEX commands on a battery you rely on or cannot safely isolate.

---

## Level A — Without a BMS

No battery or Bluetooth hardware is required.

1. **Install & launch:**
   - Android: install `OpenJBD-Android.apk` from [Releases](https://github.com/ArgynSys/openjbd/releases/latest). *(If upgrading from `v2.0.0`, uninstall `v2.0.0` once because it used a temporary debug key; `v2.0.1` and newer share the pinned production signing certificate.)*
   - Linux: extract `OpenJBD-Linux.tar.gz` and run `./openjbd_app`.
   - Windows: extract the entire `OpenJBD-Windows.zip` folder and run `openjbd_app.exe`.
2. **Appearance (all 4 themes):** open **UI / About** and switch between **Solar Night**, **Graphite**, **Classic Blue**, and **Modern Light**. Verify no overlapping or clipped text.
3. **Languages:** switch between **English**, **Русский**, and **简体中文**. Confirm theme labels, bottom navigation tabs, and dialog buttons translate properly without truncation.
4. **Persistence:** close and reopen the app (or force-stop on Android). Verify the selected theme and language are preserved.
5. **Navigation & Back button (Android):**
   - Switch to a secondary tab, press Back → should return to Home.
   - In **Classic Blue**, open the navigation drawer and press Back → should close the drawer without exiting the app.
   - On Home, pressing Back should show the exit prompt.
6. **JSON export/import & invalid input:**
   - Open **Export JSON** and copy/close.
   - Open **Import JSON**, enter invalid text (e.g. `not_valid_json`), tap **Apply** → the dialog must show a visible inline error message and must not crash.

---

## Level B — Read-only with a real JBD / XiaoXiang BMS

No configuration changes are performed in this level.

1. **Permissions & BLE discovery:**
   - Grant Bluetooth permissions when prompted (on Android 12+, **Nearby devices** only; location permission is not required).
   - Start BLE scan and confirm the BMS appears with name and RSSI.
2. **Connection & telemetry:**
   - Connect to the BMS and verify:
     - Pack voltage (`V`), current (`A`), power (`W`)
     - State of charge (`%`) and remaining/nominal capacity (`Ah`)
     - All NTC temperature sensors
     - Individual cell voltages and min/max/delta (`mV`)
     - Protection status (`Normal` or active protection)
3. **Disconnect & reconnect:**
   - Disconnect and verify the UI clears stale telemetry cleanly.
   - Reconnect manually, and test auto-reconnect / last-device memory on restart.
4. **Report compatibility:** submit your result with the [Hardware Compatibility form](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml). Include exact BMS model, firmware version, phone/OS, and observed results. **Do not include serial numbers, Bluetooth MAC addresses, or unredacted logs.**

---

## Level C — Advanced testing (dedicated test bench only)

Only perform this level on a spare or isolated test battery where you understand JBD EEPROM parameters.

1. **EEPROM read:** open **Settings / Parameter**, tap **Read Settings**, and confirm all readable registers load without timeouts or decoding errors.
2. **Backup before anything else:** use **Export JSON** (or `./openjbd-cli eeprom export backup.json`) and verify the file contains the expected values.
3. **Global search:** verify searching by English/Russian/Chinese name, protocol key (e.g. `cell_ovp_mv`), or hex register (`0x14`) returns the correct entry.
4. **Write verification (test bench only):** change a single non-critical value, review the pre-write confirmation diff (`old → new`), confirm, and verify the post-write read-back matches the intended value. Restore the original backup afterward.

---

## What to report if something fails

Use the [Bug Report form](https://github.com/ArgynSys/openjbd/issues/new?template=bug_report.yml) and attach:
- OpenJBD version (e.g. `v2.0.1`)
- OS / device model / screen resolution
- BMS model and firmware version (if connected)
- Steps to reproduce, expected vs. actual result
- Redacted screenshot or short log excerpt (if relevant)
