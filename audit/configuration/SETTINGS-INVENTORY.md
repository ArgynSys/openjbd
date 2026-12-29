# OpenJBD — Complete Verified Settings Inventory (JBD / XiaoXiang)

**Date:** 2026-12-29  
**Total verified EEPROM registers:** 56 (`flutter_app/lib/jbd_protocol.dart`)  
**Protocol:** JBD `0xDD [A5/5A] [CMD] [LEN] [DATA] [CRC16] 0x77` — Factory Mode write `56 78` → `0xFA` → `28 28`.

| Reg | Hex | Key | Category | Unit | Codec | Min | Max | Step | Visibility | Risk | Status |
|---:|---|---|---|---|---|---:|---:|---:|---|---|---|
| 16 | `0x10` | `pack_ovp_v` | Protection | V | `mv10` | 10.0 | 120.0 | 0.01 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 17 | `0x11` | `pack_ovp_rel_v` | Protection | V | `mv10` | 10.0 | 120.0 | 0.01 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 18 | `0x12` | `pack_uvp_v` | Protection | V | `mv10` | 5.0 | 120.0 | 0.01 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 19 | `0x13` | `pack_uvp_rel_v` | Protection | V | `mv10` | 5.0 | 120.0 | 0.01 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 20 | `0x14` | `cell_ovp_mv` | Protection | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 21 | `0x15` | `cell_ovp_rel_mv` | Protection | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 22 | `0x16` | `cell_uvp_mv` | Protection | mV | `u16` | 1500 | 4000 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 23 | `0x17` | `cell_uvp_rel_mv` | Protection | mV | `u16` | 1500 | 4000 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 38 | `0x26` | `cell_ovp2_mv` | Protection | mV | `u16` | 2000 | 4600 | 1 | ADVANCED | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 39 | `0x27` | `cell_uvp2_mv` | Protection | mV | `u16` | 1500 | 4000 | 1 | ADVANCED | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 48 | `0x30` | `pack_uvp_delay_s` | Protection | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 49 | `0x31` | `pack_ovp_delay_s` | Protection | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 50 | `0x32` | `cell_uvp_delay_s` | Protection | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 51 | `0x33` | `cell_ovp_delay_s` | Protection | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 24 | `0x18` | `chg_oc_a` | Current | A | `ca10` | 0.1 | 500.0 | 0.1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 52 | `0x34` | `chg_oc_delay_s` | Current | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 53 | `0x35` | `chg_oc_rel_s` | Current | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 25 | `0x19` | `dsg_oc_a` | Current | A | `sca10` | -500.0 | 500.0 | 0.1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 54 | `0x36` | `dsg_oc_delay_s` | Current | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 55 | `0x37` | `dsg_oc_rel_s` | Current | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 8 | `0x08` | `chg_ot_c` | Temperature | °C | `tempK10` | -40.0 | 120.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 9 | `0x09` | `chg_ot_rel_c` | Temperature | °C | `tempK10` | -40.0 | 120.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 45 | `0x2D` | `chg_ot_delay_s` | Temperature | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 10 | `0x0A` | `chg_lt_c` | Temperature | °C | `tempK10` | -40.0 | 80.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 11 | `0x0B` | `chg_lt_rel_c` | Temperature | °C | `tempK10` | -40.0 | 80.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 44 | `0x2C` | `chg_lt_delay_s` | Temperature | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 12 | `0x0C` | `dsg_ot_c` | Temperature | °C | `tempK10` | -40.0 | 120.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 13 | `0x0D` | `dsg_ot_rel_c` | Temperature | °C | `tempK10` | -40.0 | 120.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 47 | `0x2F` | `dsg_ot_delay_s` | Temperature | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 14 | `0x0E` | `dsg_lt_c` | Temperature | °C | `tempK10` | -40.0 | 80.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 15 | `0x0F` | `dsg_lt_rel_c` | Temperature | °C | `tempK10` | -40.0 | 80.0 | 0.5 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 46 | `0x2E` | `dsg_lt_delay_s` | Temperature | s | `u16` | 0 | 255 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 26 | `0x1A` | `bal_start_mv` | Balance | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 27 | `0x1B` | `bal_delta_mv` | Balance | mV | `u16` | 1 | 500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 0 | `0x00` | `design_cap_ah` | Capacity | Ah | `ca10` | 0.1 | 650.0 | 0.1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 1 | `0x01` | `cycle_cap_ah` | Capacity | Ah | `ca10` | 0.1 | 650.0 | 0.1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 2 | `0x02` | `full_chg_mv` | Capacity | mV | `u16` | 2500 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 3 | `0x03` | `eod_mv` | Capacity | mV | `u16` | 2000 | 4000 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 106 | `0x6A` | `cap_90_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 34 | `0x22` | `cap_80_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 107 | `0x6B` | `cap_70_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 35 | `0x23` | `cap_60_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 108 | `0x6C` | `cap_50_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 36 | `0x24` | `cap_40_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 109 | `0x6D` | `cap_30_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 37 | `0x25` | `cap_20_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 110 | `0x6E` | `cap_10_mv` | Capacity | mV | `u16` | 2000 | 4500 | 1 | STANDARD | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 31 | `0x1F` | `cell_series` | System | S | `u16` | 3 | 30 | 1 | STANDARD | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 28 | `0x1C` | `shunt_mohm` | System | mΩ | `tenths` | 0.1 | 5.0 | 0.1 | ADVANCED | **HIGH** | IMPLEMENTED, READ VERIFIED |
| 121 | `0x79` | `idle_current_ma` | System | mA | `u16` | 50 | 5000 | 10 | ADVANCED | **LOW** | IMPLEMENTED, READ VERIFIED |
| 122 | `0x7A` | `sleep_time_s` | System | s | `u16` | 10 | 255 | 1 | ADVANCED | **LOW** | IMPLEMENTED, READ VERIFIED |
| 113 | `0x71` | `cap_interval_s` | System | s | `u16` | 600 | 65535 | 10 | ADVANCED | **LOW** | IMPLEMENTED, READ VERIFIED |
| 7 | `0x07` | `cycle_count` | System | cycles | `u16` | 0 | 65535 | 1 | STANDARD | **LOW** | IMPLEMENTED, READ VERIFIED |
| 6 | `0x06` | `serial_number` | System | — | `u16` | 0 | 65535 | 1 | ADVANCED | **LOW** | IMPLEMENTED, READ VERIFIED |
| 29 | `0x1D` | `function_config` | Flags | hex | `bitmask16` | 0 | 65535 | 1 | ADVANCED | **MODERATE** | IMPLEMENTED, READ VERIFIED |
| 30 | `0x1E` | `ntc_config` | Flags | hex | `bitmask16` | 0 | 65535 | 1 | ADVANCED | **MODERATE** | IMPLEMENTED, READ VERIFIED |
