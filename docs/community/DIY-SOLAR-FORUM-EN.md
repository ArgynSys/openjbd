# DIY Solar Forum (EN) — Draft Post

> **Before posting:** Post manually in the *BMS / Battery Management* or *Show and Tell* section. Check current forum rules regarding links to your own open-source repositories. Avoid affiliate/donation links in the post body.

---

## Title

`OpenJBD v2.0.1: open-source BLE client & CLI for JBD / XiaoXiang Smart BMS (Android, Linux, Windows)`

## Body

I've been working on an open-source (MIT) utility called **OpenJBD** for monitoring and configuring **JBD / XiaoXiang Smart BMS** boards over Bluetooth LE. I just cleaned up the `v2.0.1` release and figured it might be useful to folks here who prefer local tools over vendor cloud apps.

### What it does
- Live BLE telemetry on Android, Linux, and Windows (Flutter app): pack voltage/current, SOC, temperature probes, protection flags, and individual cell voltages.
- EEPROM viewer/editor with explicit confirmation and local JSON export/import for backups.
- Linux Python CLI/TUI (`openjbd-cli`) with JSON output for scripting and quick backups (`scan`, `status`, `tui`, `eeprom read/export`).
- Offline-only on Android (no `INTERNET` permission in the manifest, no vendor account required).
- Four visual presets (`Solar Night`, `Graphite`, `Classic Blue`, `Modern Light`) and EN/RU/ZH localization. *Note: `Graphite` is only a visual theme — JK BMS hardware/protocol is not supported.*

### What has actually been tested on hardware
I don't want to claim universal compatibility across every board sold as JBD-compatible. Here is what has been verified so far:

- **`SP17S005P17S40A` (16S, SW `3.8`):**
  - Android live BLE telemetry on Google Pixel 7 (Android 17) and Xiaomi Redmi S2 (Android 13).
  - Linux `openjbd-cli`: live telemetry, full EEPROM backup, and write + readback verification of `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, and `full_chg_mv`.
- **`SP17S005P17S50A` (17S, SW `4.1`):**
  - Linux `openjbd-cli`: live telemetry, full EEPROM backup, and write + readback verification of 13 parameters (pack/cell OVP, charge/discharge temp limits, and charge overcurrent).

**Not yet tested in the recorded HIL runs:** MOSFET switching (`0xFB`), `0x0A` service commands, and live desktop GUI BLE (desktop CLI was used for the Linux hardware tests).

### Links
- Source: https://github.com/ArgynSys/openjbd
- Release `v2.0.1` (APK, Linux tar.gz, Windows zip): https://github.com/ArgynSys/openjbd/releases/tag/v2.0.1
- Hardware validation report: https://github.com/ArgynSys/openjbd/blob/main/docs/HARDWARE-VALIDATION.md
- Compatibility report form: https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml

*Note if upgrading from Android `v2.0.0`: that build used a temporary debug key, so uninstall it once before installing `v2.0.1`.*

### Looking for feedback
If you have other JBD/XiaoXiang board revisions or firmware versions (4S, 8S, 12S, 16S, etc.), read-only feedback is very welcome — no need to touch protection thresholds or MOSFETs on a live pack. Letting me know your BMS model, firmware version, OS, and whether BLE discovery and cell readings work would help build out the compatibility matrix.
