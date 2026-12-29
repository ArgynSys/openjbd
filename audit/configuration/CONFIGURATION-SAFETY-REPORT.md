# Configuration Safety Report

- **Pre-write confirmation:** `_writeEeprom()` displays an explicit `AlertDialog` listing every changed register (`0xXX key: old → new unit`) before sending Factory Mode unlock (`56 78`).
- **Serialized BLE queue:** `JbdBleClient.sendRaw()` chains every request through `_queue` to prevent overlapping commands.
- **Write-with-response fallback:** Automatically retries `withoutResponse: false` if a BLE stack rejects write-without-response.
- **Mandatory Factory Mode exit:** `writeEeprom()` exits with `5A 01 28 28` inside a `finally` block.
- **Post-write verification:** `_writeEeprom()` automatically calls `_readEeprom()` to read back actual stored values.
- **Input validation:** Imported JSON values are checked against `minVal..maxVal` before staging into `_dirtyRegs`.
- **No JK commands on JBD:** UI skin is completely decoupled from `JbdBleClient`.
