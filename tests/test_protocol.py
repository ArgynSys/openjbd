"""Unit tests for OpenJBD protocol codec."""

import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "desktop"))

from jbd_protocol import (
    EEPROM_REGISTERS,
    build_frame,
    decode_register,
    encode_register,
    parse_basic_info,
    parse_cell_voltages,
    verify_response,
)


def test_build_frame_basic_info():
    assert build_frame(0xA5, 0x03) == bytes.fromhex("dd a5 03 00 ff fd 77")
    assert build_frame(0xA5, 0x04) == bytes.fromhex("dd a5 04 00 ff fc 77")
    assert build_frame(0x5A, 0x00, b"\x56\x78") == bytes.fromhex("dd 5a 00 02 56 78 ff 30 77")


def test_verify_response_roundtrip():
    payload = b"\x19\xc0\x00\x00\x0f\xa0\x0f\xa0\x00\xf8\x30\xa2\x00\x00\x00\x00\x00\x01\x38\x64\x02\x10\x02\x0b\xa5\x0b\xa0"
    status = 0x00
    crc = (~(sum(payload) + len(payload) + status) + 1) & 0xFFFF
    frame = bytes([0xDD, 0x03, status, len(payload)]) + payload + struct.pack(">H", crc) + b"\x77"
    cmd, st, out = verify_response(frame)
    assert cmd == 0x03
    assert st == 0
    assert out == payload

    info = parse_basic_info(out)
    assert info.voltage_v == 65.92
    assert info.current_a == 0.0
    assert info.rsoc_percent == 100
    assert info.cell_count == 16
    assert info.charge_mos_on is False
    assert info.discharge_mos_on is True
    assert info.protection_flags == ["Cell Overvoltage"]
    assert info.temps_c == [25.0, 24.5]


def test_parse_cell_voltages():
    payload = struct.pack(">HHHH", 4117, 4120, 4122, 4119)
    assert parse_cell_voltages(payload) == [4.117, 4.12, 4.122, 4.119]


def test_register_encode_decode_roundtrip():
    for reg in EEPROM_REGISTERS:
        mid = round((reg.min_val + reg.max_val) / 2, 2)
        if reg.codec in ("u16", "bitmask16"):
            mid = int(mid)
        elif reg.codec == "temp_k10":
            mid = 25.5
        elif reg.codec == "tenths":
            mid = 1.5
        raw = encode_register(reg, mid)
        dec = decode_register(reg, raw)
        assert abs(dec - mid) < 0.05, f"Mismatch for {reg.key}: {mid} -> {raw} -> {dec}"
