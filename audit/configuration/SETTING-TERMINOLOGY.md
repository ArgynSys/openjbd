# Original BMS Parameter Terminology & Aliases

| Key | Register | Common English / Forum Alias | Russian | Chinese |
|---|---|---|---|---|
| `cell_ovp_mv` | `0x14` | Cell Volt. High Protect / Cell OVP | Защита ячейки от перезаряда | 单体过压保护 |
| `cell_uvp_mv` | `0x16` | Cell Volt. Low Protect / Cell UVP | Защита ячейки от переразряда | 单体欠压保护 |
| `pack_ovp_v` | `0x10` | Pack High Volt. Protect / Pack OVP | Перезаряд сборки | 总压过压保护 |
| `pack_uvp_v` | `0x12` | Pack Low Volt. Protect / Pack UVP | Переразряд сборки | 总压欠压保护 |
| `bal_start_mv` | `0x1A` | Balance Start Voltage | Напряжение начала балансировки | 均衡开启电压 |
| `bal_delta_mv` | `0x1B` | Balance Differential / Bal. Delta | Разброс для балансировки | 均衡压差 |
| `chg_oc_a` | `0x18` | Charge Overcurrent Protect / Chg OCP | Перегрузка по току заряда | 充电过流保护 |
| `dsg_oc_a` | `0x19` | Discharge Overcurrent Protect / Dsg OCP | Перегрузка по току разряда | 放电过流保护 |
| `design_cap_ah` | `0x00` | Nominal / Design Capacity | Номинальная ёмкость | 设计容量 |
| `cell_series` | `0x1F` | Cell Count / Series Cells (S) | Количество ячеек | 电芯串数 |
| `ntc_config` | `0x1E` | NTC Sensor Enable Mask | Включённые датчики NTC | 温控探头开关 |
| `function_config` | `0x1D` | Function Config Bitmask | Флаги функций BMS | 功能配置位 |
