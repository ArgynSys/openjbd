# JSON Configuration Profile Compatibility

Format exported/imported by `OpenJbdApp._exportConfig()` / `_importConfig()`:

```json
{
  "hw": "SP17S005P17S40A",
  "sw": "3.8",
  "registers": {
    "cell_ovp_mv": 4180,
    "bal_start_mv": 3950
  }
}
```

- Every imported register is validated against `minVal..maxVal` in `JbdProtocol.eepromRegisters`.
- Values are staged into `_dirtyRegs` only — **never** written automatically.
- User reviews the diff and explicitly confirms inside the pre-write dialog before writing to EEPROM.
