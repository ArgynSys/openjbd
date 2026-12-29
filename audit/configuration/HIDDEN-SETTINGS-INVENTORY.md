# Hidden & Advanced Settings Discovery Report

**Date:** 2026-12-29

## Visibility Tiers

- **STANDARD:** Voltage/current/temp limits, balancing start/delta, capacity, series count (`cell_series`).
- **ADVANCED:** Level-2 hardware cutoffs (`cell_ovp2_mv`, `cell_uvp2_mv`), shunt resistance (`shunt_mohm`), idle current (`idle_current_ma`), sleep delay (`sleep_time_s`), capacity sampling interval (`cap_interval_s`), bitmask flags (`function_config`, `ntc_config`).
- **SERVICE / FACTORY:** `0x0A` commands (`reset_capacity`, `clear_record`, `reboot`, `clear_protection`, `sleep`, `open_balance`), raw HEX console, Factory Mode EEPROM unlock (`56 78` / `28 28`).

## 4-App Coverage Matrix

| Feature / Parameter Group | XiaoXiang Modern | XiaoXiang Classic | Overkill Solar | JK BMS | OpenJBD Status |
|---|---|---|---|---|---|
| 56 JBD EEPROM registers | Hidden (`No operation permission`) | Visible (password-free old build) | Partial | Incompatible protocol | **IMPLEMENTED (searchable)** |
| `0x0A` maintenance commands | Hidden | Partial | Partial | Incompatible protocol | **IMPLEMENTED** |
| Raw HEX console (`TX`/`RX`) | No | No | No | No | **IMPLEMENTED** |
| JSON config snapshot Export/Import | No | No | Yes | No | **IMPLEMENTED** |
| JK-specific controls (Emergency, Heater) | N/A | N/A | N/A | Yes | **UNSUPPORTED (different protocol)** |
| Firmware OTA | Yes (cloud) | No | No | Yes | **UNSUPPORTED (out of scope)** |
