# Reddit (EN) — Draft Posts

> **Before posting:** Post manually and space posts out over time. Read each subreddit's rules on self-promotion/projects before submitting (many subreddits allow open-source hobby projects with clear technical context and no monetization links). Do not cross-post identical spam across multiple subs at once.

---

## 1. r/SolarDIY

**Title:** `I built an open-source offline BLE client and CLI for JBD / XiaoXiang Smart BMS (Android, Linux, Windows)`

**Body:**

I got tired of relying on vendor apps and cloud accounts to check my battery packs, so I put together **OpenJBD** (`v2.0.1`, MIT license). It talks to **JBD / XiaoXiang Smart BMS** boards over Bluetooth LE and includes a Flutter app (Android, Linux, Windows) plus a Python CLI/TUI for Linux.

What it covers:
- Live pack and per-cell telemetry, NTC temps, SOC, and protection flags.
- EEPROM viewer/editor with explicit confirmation and local JSON backups.
- Linux CLI/TUI with `--json` output for scripting or quick backups.
- No account, no analytics, and no `INTERNET` permission in the Android manifest.
- Four visual presets (including a `Graphite` preset — visual only, no JK BMS protocol support).

What I've actually tested on hardware:
- `SP17S005P17S40A` (16S, SW `3.8`): Android telemetry (Pixel 7 / Android 17, Redmi S2 / Android 13) + Linux `openjbd-cli` EEPROM backup and write/readback of 5 OVP/full-charge parameters.
- `SP17S005P17S50A` (17S, SW `4.1`): Linux `openjbd-cli` telemetry, full EEPROM backup, and write/readback of 13 voltage, temperature, and charge overcurrent parameters.

MOSFET switching (`0xFB`) and `0x0A` service commands haven't been tested in the recorded runs yet, and I'm not claiming universal compatibility with every JBD-branded board.

- Repo: https://github.com/ArgynSys/openjbd
- Release `v2.0.1`: https://github.com/ArgynSys/openjbd/releases/tag/v2.0.1
- Validation notes: https://github.com/ArgynSys/openjbd/blob/main/docs/HARDWARE-VALIDATION.md

If you're running a 4S/8S/16S JBD pack and feel like doing a quick read-only test, reporting your model, firmware version, and OS via the [compatibility form](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml) would be really helpful. *(If you previously installed Android `v2.0.0`, uninstall it once before installing `v2.0.1`.)*

---

## 2. r/ebikes

**Title:** `OpenJBD v2.0.1 — open-source offline app & Linux CLI for JBD / XiaoXiang Smart BMS`

**Body:**

Sharing a personal open-source tool I've been building for checking JBD / XiaoXiang BMS packs without using the vendor apps: **OpenJBD** (`v2.0.1`, MIT license).

It runs on Android, Linux, and Windows (Flutter), and includes a Linux Python CLI/TUI for terminal monitoring and JSON EEPROM backups. The Android app requests Bluetooth permissions only — no internet access or accounts.

Tested so far on two real packs:
- `SP17S005P17S40A` (16S, SW `3.8`): live BLE telemetry on Pixel 7 (Android 17) and Redmi S2 (Android 13), plus Linux CLI EEPROM backup and write+readback verification.
- `SP17S005P17S50A` (17S, SW `4.1`): Linux CLI telemetry, full backup, and write+readback verification of 13 protection parameters.

I haven't tested MOSFET toggling (`0xFB`) or `0x0A` service commands in the documented runs, and the `Graphite` theme is purely visual (JBD/XiaoXiang protocol only, no JK BMS support).

- Source: https://github.com/ArgynSys/openjbd
- Downloads (`v2.0.1`): https://github.com/ArgynSys/openjbd/releases/tag/v2.0.1

Would love to hear how it behaves (read-only is plenty!) on other JBD e-bike pack revisions and firmware versions. What cell counts and firmware numbers are people running here?

---

## 3. r/batteries

**Title:** `OpenJBD: MIT-licensed BLE telemetry & EEPROM backup tool for JBD / XiaoXiang BMS`

**Body:**

For anyone using **JBD / XiaoXiang Smart BMS** boards on DIY packs, I just cleaned up the `v2.0.1` release of **OpenJBD** (MIT license) — an offline Bluetooth LE client for Android, Linux, and Windows, plus a Python CLI/TUI for Linux.

Features:
- Per-cell voltage, pack voltage/current, SOC, NTC temperature, and protection status monitoring.
- EEPROM read/edit with explicit confirmation and JSON export/import.
- Offline-first (no cloud, no account, no `INTERNET` permission on Android).
- Note: the `Graphite` theme is visual only; JK BMS hardware/protocol is not supported.

Hardware tested to date:
- `SP17S005P17S40A` (16S, SW `3.8`): Android telemetry + Linux CLI EEPROM backup and write/readback (5 voltage parameters).
- `SP17S005P17S50A` (17S, SW `4.1`): Linux CLI telemetry, backup, and write/readback (13 voltage/temp/charge-OC parameters).

MOSFET switching (`0xFB`) and `0x0A` service commands are currently untested in the recorded runs. Always back up EEPROM before changing parameters and don't treat it as a certified safety device.

- Repo: https://github.com/ArgynSys/openjbd
- Release `v2.0.1`: https://github.com/ArgynSys/openjbd/releases/tag/v2.0.1
- Hardware validation: https://github.com/ArgynSys/openjbd/blob/main/docs/HARDWARE-VALIDATION.md
- Compatibility form: https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml

If you test it read-only on another JBD model or firmware revision, I'd appreciate hearing what worked and what didn't.
