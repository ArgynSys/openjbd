# Community Testing Checklist

Thank you for helping verify **OpenJBD** on additional devices and JBD/XiaoXiang BMS revisions. Ordinary testing should stay **read-only**.

> **Safety rule:** Do not experiment with protection thresholds, MOSFET switching, or unknown service/raw HEX commands on a battery you depend on.

## A. Installation and UI (no BMS needed)

- [ ] Install the release for your platform from [Releases](https://github.com/ArgynSys/openjbd/releases/latest) *(on Android, uninstall `v2.0.0` once if upgrading to `v2.0.1+`)*.
- [ ] Launch the app and confirm no crash or clipped UI.
- [ ] Switch between all 4 themes (`Solar Night`, `Graphite`, `Classic Blue`, `Modern Light`).
- [ ] Switch language (`English`, `Русский`, `简体中文`) and verify labels stay readable.
- [ ] Restart the app and confirm theme and language persisted.
- [ ] On Android, verify Back closes the `Classic Blue` drawer, returns to Home from secondary tabs, and shows the exit prompt on Home.
- [ ] Test **Import JSON** with invalid text (`not_valid_json`) and confirm a visible inline error appears without crashing.

## B. Read-only BLE telemetry (real JBD / XiaoXiang BMS)

- [ ] Grant Bluetooth permission (Android 12+: **Nearby devices** only).
- [ ] Scan and confirm your BMS appears with name and RSSI.
- [ ] Connect and verify: pack voltage, current, power, SOC, remaining/nominal Ah, NTC temperatures, protection status, and all individual cell voltages (`min`/`max`/`Δ`).
- [ ] Disconnect and reconnect manually; check auto-reconnect after restarting the app.

## C. Configuration and EEPROM (test bench only)

- [ ] Open **Settings / Parameter** → **Read Settings** and verify registers load cleanly.
- [ ] Immediately export a JSON backup (**Export JSON** or `./openjbd-cli eeprom export backup.json`).
- [ ] Test global search by name, key (`cell_ovp_mv`), or hex address (`0x14`).
- [ ] Only on an isolated spare pack: modify a single understood parameter, verify the pre-write diff (`old → new`), confirm, and check read-back matches. Restore the backup afterward.

## D. Bug & compatibility reporting

Submit reports using the [Hardware Compatibility form](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml) or [Bug Report form](https://github.com/ArgynSys/openjbd/issues/new?template=bug_report.yml).

```text
OpenJBD version: v2.0.1
BMS model & cell count: (e.g. SP17S005P17S40A, 16S)
BMS firmware: (e.g. 3.8)
Host device & OS: (e.g. Pixel 7, Android 17 / Linux Ubuntu 24.04)
BLE scan/connect: PASS / FAIL
Live telemetry: PASS / FAIL
EEPROM read: PASS / FAIL / NOT TESTED
Notes / errors (no serial numbers or MAC addresses):
```
