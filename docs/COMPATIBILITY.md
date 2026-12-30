# Hardware compatibility

OpenJBD is a JBD / XiaoXiang Smart BMS client that communicates over Bluetooth LE. Similar branding, connector shape, or advertised app compatibility does not prove that a device uses the same protocol. **Universal JBD compatibility is not claimed.**

## Confirmed in repository test records

| BMS | Firmware | Host/device | Recorded scope |
| --- | --- | --- | --- |
| JBD / XiaoXiang `SP17S005P17S40A`, 16-series pack | SW 3.8 | Google Pixel 7, Android 17 (API 37) | Live BLE telemetry, UI checks, and owner-reported EEPROM write verification |
| JBD / XiaoXiang `SP17S005P17S40A`, 16-series pack | SW 3.8 | Xiaomi Redmi S2, Android 13 (API 33) | Live BLE telemetry, scan/connect, and UI checks |
| JBD / XiaoXiang `SP17S005P17S40A`, 16-series pack | SW 3.8 | Linux (`openjbd-cli`, `bleak`) | Live BLE telemetry, full EEPROM backup/read, and EEPROM write + readback verification (`pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `full_chg_mv`) |
| JBD / XiaoXiang `SP17S005P17S50A`, 17-series pack | SW 4.1 | Linux (`openjbd-cli`, `bleak`) | Live BLE telemetry, full EEPROM backup/read, and EEPROM write + readback verification (`pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `chg_lt_c`, `chg_lt_rel_c`, `chg_ot_c`, `chg_ot_rel_c`, `dsg_ot_c`, `dsg_ot_rel_c`, `dsg_lt_c`, `dsg_lt_rel_c`, `chg_oc_a`) |

The repository's [device test matrix](../audit/DEVICE-TEST-MATRIX.md) records the non-destructive HIL tests against build `62959bc`. EEPROM writes were separately confirmed working by the maintainer on `SP17S005P17S40A` (SW 3.8); MOSFET toggling and `0x0A` service commands remain outside the recorded HIL matrix.

## Community-reported

No separate community-reported hardware models are documented in this repository at the time of writing. A successful report should include the exact model and firmware, app version, host OS/device, connection type, and the behavior observed. Use the [hardware compatibility issue form](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml).

## Untested or unsupported

- Other JBD / XiaoXiang model numbers, board revisions, firmware versions, cell counts, and rebranded devices are unverified unless a report is added here.
- JK BMS devices are not supported. The **Graphite preset is visual only** and does not implement JK's protocol.
- Other BMS brands/protocols, iOS, and macOS are not supported release targets.
- EEPROM writes, MOSFET changes, raw commands, and service operations were not covered by the cited hardware-in-the-loop run.

Compatibility reports are device- and firmware-specific. Do not infer safety from a successful BLE connection or telemetry read. Follow the [battery safety guidance](INSTALLATION.md#safety) before making any change.
