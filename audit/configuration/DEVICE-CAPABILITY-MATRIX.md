# Device Capability Matrix

| Device / Protocol | Telemetry (`0x03`/`0x04`/`0x05`) | 56 EEPROM Registers (`0xFA`) | MOSFET (`0xFB`) | Service (`0x0A`) | Status |
|---|---|---|---|---|---|
| JBD `SP17S005P17S40A` (SW `3.8`) | **VERIFIED (Pixel 7, Redmi S2)** | **READ & WRITE VERIFIED** (write confirmed by maintainer on live pack) | **NOT HIL-TESTED** | **NOT HIL-TESTED** | Primary supported target |
| Generic JBD / XiaoXiang (`ff00`/`ffe0`) | Supported | Firmware-dependent | Supported | Supported | Expected compatible |
| JK BMS (`com.jktech.bmss`) | **UNSUPPORTED** | **UNSUPPORTED** | **UNSUPPORTED** | **UNSUPPORTED** | Visual skin only |
