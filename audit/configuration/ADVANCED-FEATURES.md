# Advanced Features & Device Operations

- **`0x0A` Service Commands (`jbd_ble.dart`):**
  - `clear_protection` (`04`), `open_balance` (`07`), `reset_capacity` (`01`), `clear_record` (`02`), `reboot` (`03`), `sleep` (`05`).
- **Factory Mode EEPROM Write:** `5A 00 56 78` → `5A FA [REG_HI REG_LO 01 VAL_HI VAL_LO]` → `5A 01 28 28` (wrapped in `try/finally` so Factory Mode exits even on error).
- **Raw HEX Console:** Direct TX/RX frame transmission with live color-coded log (last 200 entries).
- **Global Register Search:** Instant filtering by English/Russian/Chinese title, protocol key, category, or hex address (`0x14`).
