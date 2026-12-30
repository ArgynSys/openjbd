# Endless Sphere (EN) — Draft Post

> **Before posting:** Post manually in the *Battery Technology* section. Check forum self-promotion guidelines before posting. Keep the focus on technical details and compatibility feedback.

---

## Title

`OpenJBD v2.0.1 — MIT-licensed BLE monitor & EEPROM CLI for JBD / XiaoXiang BMS (Android / Linux / Windows)`

## Body

Sharing a small open-source project I built for my own packs: **OpenJBD** (`v2.0.1`, MIT license). It's a Bluetooth LE client for **JBD / XiaoXiang Smart BMS** units with a Flutter app (Android, Linux, Windows) and a Python CLI/TUI (`openjbd-cli`) for Linux.

I wanted a local tool without vendor accounts or ads that lets me inspect cells, back up EEPROM to JSON, and script checks from a terminal. The Android build does not request the `INTERNET` permission.

### Key features
- Live BLE telemetry: pack V/A, SOC, NTC temperatures, protection status, per-cell voltages.
- EEPROM configuration viewer/editor with JSON export/import and write confirmation.
- Linux CLI/TUI with `--json` output (`scan`, `status`, `tui`, `eeprom read/export`).
- Four UI presets (`Solar Night`, `Graphite`, `Classic Blue`, `Modern Light`) and EN/RU/ZH UI. (`Graphite` is visual only — there is no JK BMS protocol support.)

### Hardware tested so far
- **`SP17S005P17S40A` (16S, SW `3.8`):** Android BLE telemetry on Pixel 7 (Android 17) & Redmi S2 (Android 13); Linux `openjbd-cli` telemetry, full EEPROM backup, and write + readback verification (`pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `full_chg_mv`).
- **`SP17S005P17S50A` (17S, SW `4.1`):** Linux `openjbd-cli` telemetry, full EEPROM backup, and write + readback verification of 13 voltage, temperature, and charge overcurrent parameters.

Not tested in the documented runs: MOSFET switching (`0xFB`), `0x0A` service commands, and live desktop Flutter GUI BLE. Other JBD board revisions/firmware versions are unverified until tested.

### Links
- Repo: https://github.com/ArgynSys/openjbd
- Release `v2.0.1`: https://github.com/ArgynSys/openjbd/releases/tag/v2.0.1
- Hardware validation: https://github.com/ArgynSys/openjbd/blob/main/docs/HARDWARE-VALIDATION.md
- Compatibility report: https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml

*(Android users coming from `v2.0.0` need to uninstall it once before installing `v2.0.1` due to switching from a temporary debug key to the permanent release key.)*

If you run a JBD/XiaoXiang BMS on an e-bike or light EV pack (especially different cell counts or firmware versions), I'd appreciate read-only compatibility reports: model, firmware version, phone/OS, and whether BLE scan/connect and cell readings match what you expect. Please don't experiment with protection thresholds on a pack you rely on.
