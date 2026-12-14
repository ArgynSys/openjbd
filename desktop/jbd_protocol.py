"""JBD / XiaoXiang BMS protocol codec and EEPROM register definitions.

Register addresses and scaling factors extracted from the decompiled
XiaoXiang Electric (com.jiabaida.little_elephant) application.
"""

from __future__ import annotations

import struct
from dataclasses import dataclass, asdict
from typing import Any

JBD_SERVICE_UUID = "0000ff00-0000-1000-8000-00805f9b34fb"
JBD_READ_UUID = "0000ff01-0000-1000-8000-00805f9b34fb"
JBD_WRITE_UUID = "0000ff02-0000-1000-8000-00805f9b34fb"

ALT_SERVICE_UUID = "0000ffe0-0000-1000-8000-00805f9b34fb"
ALT_CHAR_UUID = "0000ffe1-0000-1000-8000-00805f9b34fb"

PROTECTION_NAMES = [
    "Cell Overvoltage",
    "Cell Undervoltage",
    "Pack Overvoltage",
    "Pack Undervoltage",
    "Charge Overtemp",
    "Charge Lowtemp",
    "Discharge Overtemp",
    "Discharge Lowtemp",
    "Charge Overcurrent",
    "Discharge Overcurrent",
    "Short Circuit",
    "IC Error",
    "Software Lock MOS",
]


def calc_request_crc(cmd: int, payload: bytes) -> int:
    return (~(sum(payload) + len(payload) + cmd) + 1) & 0xFFFF


def calc_response_crc(status: int, payload: bytes) -> int:
    return (~(sum(payload) + len(payload) + status) + 1) & 0xFFFF


def build_frame(rw_mode: int, cmd: int, payload: bytes = b"") -> bytes:
    crc = calc_request_crc(cmd, payload)
    return bytes([0xDD, rw_mode, cmd, len(payload)]) + payload + struct.pack(">H", crc) + b"\x77"


def verify_response(frame: bytes) -> tuple[int, int, bytes]:
    if len(frame) < 7 or frame[0] != 0xDD or frame[-1] != 0x77:
        raise ValueError(f"Invalid frame framing: {frame.hex(' ')}")
    cmd = frame[1]
    status = frame[2]
    length = frame[3]
    if len(frame) != 7 + length:
        raise ValueError(f"Length mismatch: expected {7 + length}, got {len(frame)}")
    payload = frame[4 : 4 + length]
    expected_crc = calc_response_crc(status, payload)
    actual_crc = struct.unpack(">H", frame[4 + length : 6 + length])[0]
    if expected_crc != actual_crc:
        raise ValueError(f"CRC mismatch: expected {expected_crc:#06x}, got {actual_crc:#06x}")
    return cmd, status, payload


@dataclass
class BasicInfo:
    voltage_v: float
    current_a: float
    power_w: float
    remaining_ah: float
    nominal_ah: float
    cycles: int
    production_date: str
    balance_cells: list[int]
    protection_flags: list[str]
    software_version: str
    rsoc_percent: int
    charge_mos_on: bool
    discharge_mos_on: bool
    cell_count: int
    temps_c: list[float]


def parse_basic_info(payload: bytes) -> BasicInfo:
    if len(payload) < 23:
        raise ValueError(f"Basic info payload too short: {len(payload)} bytes")

    voltage_raw, current_raw, rem_raw, nom_raw, cycles, date_raw = struct.unpack(
        ">HhHHHH", payload[0:12]
    )
    bal_low, bal_high, prot_raw = struct.unpack(">HHH", payload[12:18])
    sw_ver_raw, rsoc, fet_state, cell_count, ntc_count = struct.unpack(
        "BBBBB", payload[18:23]
    )

    temps_c: list[float] = []
    for i in range(ntc_count):
        offset = 23 + i * 2
        if offset + 2 <= len(payload):
            raw_t = struct.unpack(">H", payload[offset : offset + 2])[0]
            temps_c.append(round((raw_t - 2731) / 10.0, 1))

    balance_mask = (bal_high << 16) | bal_low
    balance_cells = [i + 1 for i in range(cell_count) if (balance_mask >> i) & 1]
    protection_flags = [
        name for i, name in enumerate(PROTECTION_NAMES) if (prot_raw >> i) & 1
    ]

    year = (date_raw >> 9) + 2000
    month = (date_raw >> 5) & 0x0F
    day = date_raw & 0x1F
    sw_hex = f"{sw_ver_raw:02x}"
    sw_ver = f"{sw_hex[0]}.{sw_hex[1:]}" if len(sw_hex) > 1 else sw_hex

    voltage_v = round(voltage_raw / 100.0, 2)
    current_a = round(current_raw / 100.0, 2)

    return BasicInfo(
        voltage_v=voltage_v,
        current_a=current_a,
        power_w=round(voltage_v * current_a, 1),
        remaining_ah=round(rem_raw / 100.0, 2),
        nominal_ah=round(nom_raw / 100.0, 2),
        cycles=cycles,
        production_date=f"{year:04d}-{month:02d}-{day:02d}",
        balance_cells=balance_cells,
        protection_flags=protection_flags,
        software_version=sw_ver,
        rsoc_percent=rsoc,
        charge_mos_on=bool(fet_state & 0x01),
        discharge_mos_on=bool(fet_state & 0x02),
        cell_count=cell_count,
        temps_c=temps_c,
    )


def parse_cell_voltages(payload: bytes) -> list[float]:
    count = len(payload) // 2
    return [
        round(struct.unpack(">H", payload[i * 2 : i * 2 + 2])[0] / 1000.0, 3)
        for i in range(count)
    ]


@dataclass(frozen=True)
class RegisterDef:
    reg: int
    key: str
    label: str
    section: str
    unit: str
    codec: str  # "u16", "s16", "mv10", "ca10", "sca10", "temp_k10", "tenths", "bitmask16"
    min_val: float
    max_val: float
    step: float = 1.0


EEPROM_REGISTERS: list[RegisterDef] = [
    # Protection - Voltage
    RegisterDef(16, "pack_ovp_v", "Pack Overvoltage", "Protection", "V", "mv10", 10.0, 120.0, 0.01),
    RegisterDef(17, "pack_ovp_rel_v", "Pack OVP Release", "Protection", "V", "mv10", 10.0, 120.0, 0.01),
    RegisterDef(18, "pack_uvp_v", "Pack Undervoltage", "Protection", "V", "mv10", 5.0, 120.0, 0.01),
    RegisterDef(19, "pack_uvp_rel_v", "Pack UVP Release", "Protection", "V", "mv10", 5.0, 120.0, 0.01),
    RegisterDef(20, "cell_ovp_mv", "Cell Overvoltage", "Protection", "mV", "u16", 2000, 4500, 1),
    RegisterDef(21, "cell_ovp_rel_mv", "Cell OVP Release", "Protection", "mV", "u16", 2000, 4500, 1),
    RegisterDef(22, "cell_uvp_mv", "Cell Undervoltage", "Protection", "mV", "u16", 1500, 4000, 1),
    RegisterDef(23, "cell_uvp_rel_mv", "Cell UVP Release", "Protection", "mV", "u16", 1500, 4000, 1),
    RegisterDef(38, "cell_ovp2_mv", "Secondary Cell OVP", "Protection", "mV", "u16", 2000, 4600, 1),
    RegisterDef(39, "cell_uvp2_mv", "Secondary Cell UVP", "Protection", "mV", "u16", 1500, 4000, 1),
    RegisterDef(48, "pack_uvp_delay_s", "Pack UVP Delay", "Protection", "s", "u16", 0, 255, 1),
    RegisterDef(49, "pack_ovp_delay_s", "Pack OVP Delay", "Protection", "s", "u16", 0, 255, 1),
    RegisterDef(50, "cell_uvp_delay_s", "Cell UVP Delay", "Protection", "s", "u16", 0, 255, 1),
    RegisterDef(51, "cell_ovp_delay_s", "Cell OVP Delay", "Protection", "s", "u16", 0, 255, 1),

    # Current
    RegisterDef(24, "chg_oc_a", "Charge Overcurrent", "Current", "A", "ca10", 0.1, 500.0, 0.1),
    RegisterDef(52, "chg_oc_delay_s", "Charge OC Delay", "Current", "s", "u16", 0, 255, 1),
    RegisterDef(53, "chg_oc_rel_s", "Charge OC Release", "Current", "s", "u16", 0, 255, 1),
    RegisterDef(25, "dsg_oc_a", "Discharge Overcurrent", "Current", "A", "sca10", -500.0, 500.0, 0.1),
    RegisterDef(54, "dsg_oc_delay_s", "Discharge OC Delay", "Current", "s", "u16", 0, 255, 1),
    RegisterDef(55, "dsg_oc_rel_s", "Discharge OC Release", "Current", "s", "u16", 0, 255, 1),

    # Temperature
    RegisterDef(8, "chg_ot_c", "Charge Overtemp", "Temperature", "°C", "temp_k10", -40.0, 120.0, 0.5),
    RegisterDef(9, "chg_ot_rel_c", "Charge OT Release", "Temperature", "°C", "temp_k10", -40.0, 120.0, 0.5),
    RegisterDef(45, "chg_ot_delay_s", "Charge OT Delay", "Temperature", "s", "u16", 0, 255, 1),
    RegisterDef(10, "chg_lt_c", "Charge Lowtemp", "Temperature", "°C", "temp_k10", -40.0, 80.0, 0.5),
    RegisterDef(11, "chg_lt_rel_c", "Charge LT Release", "Temperature", "°C", "temp_k10", -40.0, 80.0, 0.5),
    RegisterDef(44, "chg_lt_delay_s", "Charge LT Delay", "Temperature", "s", "u16", 0, 255, 1),
    RegisterDef(12, "dsg_ot_c", "Discharge Overtemp", "Temperature", "°C", "temp_k10", -40.0, 120.0, 0.5),
    RegisterDef(13, "dsg_ot_rel_c", "Discharge OT Release", "Temperature", "°C", "temp_k10", -40.0, 120.0, 0.5),
    RegisterDef(47, "dsg_ot_delay_s", "Discharge OT Delay", "Temperature", "s", "u16", 0, 255, 1),
    RegisterDef(14, "dsg_lt_c", "Discharge Lowtemp", "Temperature", "°C", "temp_k10", -40.0, 80.0, 0.5),
    RegisterDef(15, "dsg_lt_rel_c", "Discharge LT Release", "Temperature", "°C", "temp_k10", -40.0, 80.0, 0.5),
    RegisterDef(46, "dsg_lt_delay_s", "Discharge LT Delay", "Temperature", "s", "u16", 0, 255, 1),

    # Balance
    RegisterDef(26, "bal_start_mv", "Balance Start Voltage", "Balance", "mV", "u16", 2000, 4500, 1),
    RegisterDef(27, "bal_delta_mv", "Balance Precision (Delta)", "Balance", "mV", "u16", 1, 500, 1),

    # Capacity & Voltage Curve
    RegisterDef(0, "design_cap_ah", "Design Capacity", "Capacity", "Ah", "ca10", 0.1, 650.0, 0.1),
    RegisterDef(1, "cycle_cap_ah", "Cycle Capacity", "Capacity", "Ah", "ca10", 0.1, 650.0, 0.1),
    RegisterDef(2, "full_chg_mv", "Full Charge Voltage", "Capacity", "mV", "u16", 2500, 4500, 1),
    RegisterDef(3, "eod_mv", "End of Discharge Voltage", "Capacity", "mV", "u16", 2000, 4000, 1),
    RegisterDef(34, "cap_80_mv", "80% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(35, "cap_60_mv", "60% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(36, "cap_40_mv", "40% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(37, "cap_20_mv", "20% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(106, "cap_90_mv", "90% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(107, "cap_70_mv", "70% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(108, "cap_50_mv", "50% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(109, "cap_30_mv", "30% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),
    RegisterDef(110, "cap_10_mv", "10% SOC Cell Voltage", "Capacity", "mV", "u16", 2000, 4500, 1),

    # System
    RegisterDef(31, "cell_series", "Cell Count (Series)", "System", "S", "u16", 3, 30, 1),
    RegisterDef(28, "shunt_mohm", "Shunt Resistance", "System", "mΩ", "tenths", 0.1, 5.0, 0.1),
    RegisterDef(121, "idle_current_ma", "Idle Current Threshold", "System", "mA", "u16", 50, 5000, 10),
    RegisterDef(122, "sleep_time_s", "Sleep Time", "System", "s", "u16", 10, 255, 1),
    RegisterDef(113, "cap_interval_s", "Capacity Reset Interval", "System", "s", "u16", 600, 65535, 10),
    RegisterDef(7, "cycle_count", "Cycle Count", "System", "cycles", "u16", 0, 65535, 1),
    RegisterDef(6, "serial_number", "Serial Number", "System", "", "u16", 0, 65535, 1),

    # Function & NTC raw bitmasks
    RegisterDef(29, "function_config", "Function Config Bitmask", "Flags", "hex", "bitmask16", 0, 65535, 1),
    RegisterDef(30, "ntc_config", "NTC Enable Bitmask", "Flags", "hex", "bitmask16", 0, 65535, 1),
]

REGISTER_BY_KEY: dict[str, RegisterDef] = {r.key: r for r in EEPROM_REGISTERS}

FUNCTION_BITS = [
    (0, "switch_en", "Hardware Switch"),
    (1, "load_en", "Load Detect"),
    (2, "balance_en", "Balancer Enabled"),
    (3, "chg_balance", "Charge-Only Balance"),
    (4, "led_en", "LED Indicator"),
    (5, "led_num_en", "LED SOC Count"),
    (6, "fcc_en", "FCC Learning"),
    (7, "rtc_en", "RTC Clock"),
    (8, "shake_en", "Shake Wakeup"),
    (9, "gps_en", "GPS Module"),
    (10, "beep_en", "Buzzer"),
]


def decode_register(r: RegisterDef, raw_u16: int) -> Any:
    if r.codec in ("u16", "bitmask16"):
        return raw_u16
    if r.codec == "s16":
        return struct.unpack(">h", struct.pack(">H", raw_u16))[0]
    if r.codec in ("mv10", "ca10"):
        return round(raw_u16 / 100.0, 2)
    if r.codec == "sca10":
        signed = struct.unpack(">h", struct.pack(">H", raw_u16))[0]
        return round(signed / 100.0, 2)
    if r.codec == "temp_k10":
        return round((raw_u16 - 2731) / 10.0, 1)
    if r.codec == "tenths":
        return round(raw_u16 / 10.0, 1)
    return raw_u16


def encode_register(r: RegisterDef, value: float) -> int:
    if r.codec in ("u16", "bitmask16"):
        return int(round(value)) & 0xFFFF
    if r.codec == "s16":
        return struct.unpack(">H", struct.pack(">h", int(round(value))))[0]
    if r.codec in ("mv10", "ca10"):
        return int(round(value * 100.0)) & 0xFFFF
    if r.codec == "sca10":
        signed = int(round(value * 100.0))
        return struct.unpack(">H", struct.pack(">h", signed))[0]
    if r.codec == "temp_k10":
        return int(round(value * 10.0 + 2731)) & 0xFFFF
    if r.codec == "tenths":
        return int(round(value * 10.0)) & 0xFFFF
    return int(round(value)) & 0xFFFF


def register_meta(r: RegisterDef) -> dict[str, Any]:
    return asdict(r)
