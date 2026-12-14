# OpenJBD

100% FOSS native desktop (Linux & Windows) and Android utility for JBD / XiaoXiang Smart BMS over Bluetooth Low Energy (BLE).

No accounts, no cloud, no dealer approval, no telemetry.

## Features

- **Native Qt6 Desktop App (`desktop/`)** — runs on Linux and Windows (`.exe` built via PyInstaller).
  - **Live Dashboard:** Pack voltage, current, power, SOC, cycles, NTC temperatures, active protection flags, Charge/Discharge MOSFET switches, live voltage/current sparkline chart, and per-cell voltage bars with min/max/delta and `[BAL]` indicators.
  - **Full EEPROM Editor (56 registers):** Protection voltages & delays, current limits, temperature thresholds, balance settings, capacity & SOC voltage curve, system settings, and `Function` / `NTC 1..8` bitmask toggles.
  - **Safe Writes & Backups:** Enters Factory Mode (`0x56 0x78`), writes only modified registers, saves (`0x28 0x28`), and supports JSON config Export / Import.
  - **Controls & Raw Console:** `Clear Protection`, `Trigger Balance`, `Reset Capacity`, `Reboot BMS`, `Sleep`, plus live TX/RX hex frame console.
- **Native Android App (`android/`)** — Kotlin BLE GATT client (`minSdk 26`, `targetSdk 35`) for live telemetry, cell voltages, and MOSFET switching.
- **Automated CI Builds (`.github/workflows/build.yml`)** — runs unit tests and builds `OpenJBD-Linux`, `OpenJBD-Windows.exe`, and `OpenJBD-Android-APK` on every push.

## Quick Start (Desktop)

```sh
./openjbd.sh
```

## CLI, TUI & AI Agent Usage (`openjbd-cli`)

`openjbd-cli` provides both a live terminal UI (`tui`) and structured `--json` commands so AI agents or scripts can safely inspect and configure the BMS:

```sh
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli tui
./openjbd-cli eeprom read --json
./openjbd-cli eeprom get cell_ovp_mv --json
./openjbd-cli eeprom set cell_ovp_mv=4180 --yes --json
./openjbd-cli eeprom export backup.json
./openjbd-cli mosfet charge on --json
./openjbd-cli control clear_protection --yes --json
```

## Tests

```sh
pytest -v
```

## License

MIT
