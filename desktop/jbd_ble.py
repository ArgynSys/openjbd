"""Async BLE manager for OpenJBD."""

from __future__ import annotations

import asyncio
import struct
from dataclasses import asdict
from typing import Any, Optional

from bleak import BleakClient, BleakScanner

from jbd_protocol import (
    ALT_CHAR_UUID,
    ALT_SERVICE_UUID,
    EEPROM_REGISTERS,
    FUNCTION_BITS,
    JBD_READ_UUID,
    JBD_SERVICE_UUID,
    JBD_WRITE_UUID,
    REGISTER_BY_KEY,
    build_frame,
    decode_register,
    encode_register,
    parse_basic_info,
    parse_cell_voltages,
    register_meta,
    verify_response,
)

EEPROM_BATCHES = [
    (0, 4),
    (6, 2),
    (8, 8),
    (16, 16),
    (34, 6),
    (44, 12),
    (106, 8),
    (121, 2),
]

CONTROL_PAYLOADS = {
    "reset_capacity": b"\x01\x00",
    "clear_record": b"\x02\x00",
    "reboot": b"\x03\x00",
    "clear_protection": b"\x04\x00",
    "sleep": b"\x05\x00",
    "open_balance": b"\x07\x00",
}


class JbdBleManager:
    def __init__(self) -> None:
        self.client: Optional[BleakClient] = None
        self.address: Optional[str] = None
        self.name: Optional[str] = None
        self.hardware: Optional[str] = None
        self.read_uuid = JBD_READ_UUID
        self.write_uuid = JBD_WRITE_UUID
        self._buf = bytearray()
        self._expected_len: Optional[int] = None
        self._future: Optional[asyncio.Future[bytes]] = None
        self._lock = asyncio.Lock()
        self.last_snapshot: Optional[dict[str, Any]] = None
        self.tx_rx_log: list[dict[str, str]] = []

    @property
    def connected(self) -> bool:
        return self.client is not None and self.client.is_connected

    def _log(self, direction: str, data: bytes, note: str = "") -> None:
        self.tx_rx_log.append({"dir": direction, "hex": data.hex(" "), "note": note})
        if len(self.tx_rx_log) > 200:
            self.tx_rx_log = self.tx_rx_log[-200:]

    def _on_notify(self, _sender: object, data: bytearray) -> None:
        if self._future is None or self._future.done():
            return
        if not self._buf:
            if not data or data[0] != 0xDD:
                return
            self._buf.extend(data)
        else:
            self._buf.extend(data)

        if len(self._buf) >= 4 and self._expected_len is None:
            self._expected_len = 7 + self._buf[3]

        if self._expected_len is not None and len(self._buf) >= self._expected_len:
            frame = bytes(self._buf[: self._expected_len])
            self._buf.clear()
            self._expected_len = None
            if not self._future.done():
                self._future.set_result(frame)

    async def scan(self, timeout: float = 5.0) -> list[dict[str, Any]]:
        discovered = await BleakScanner.discover(timeout=timeout, return_adv=True)
        seen: set[str] = set()
        results = []
        for dev, adv in discovered.values():
            seen.add(dev.address.upper())
            uuids = [u.lower() for u in (adv.service_uuids or [])]
            is_jbd = JBD_SERVICE_UUID in uuids or ALT_SERVICE_UUID in uuids
            results.append(
                {
                    "address": dev.address,
                    "name": dev.name or adv.local_name or "(no name)",
                    "rssi": adv.rssi,
                    "uuids": uuids,
                    "is_jbd": is_jbd,
                }
            )

        # Also include already-connected BlueZ devices (they stop advertising while connected)
        try:
            proc = await asyncio.create_subprocess_exec(
                "bluetoothctl", "devices", "Connected",
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.DEVNULL,
            )
            out, _ = await asyncio.wait_for(proc.communicate(), timeout=2.0)
            for line in out.decode("utf-8", errors="ignore").splitlines():
                parts = line.split(maxsplit=2)
                if len(parts) >= 2 and parts[0] == "Device":
                    addr = parts[1].upper()
                    if addr not in seen:
                        name = parts[2] if len(parts) > 2 else addr
                        results.append(
                            {
                                "address": addr,
                                "name": f"{name} [connected]",
                                "rssi": -50,
                                "uuids": [JBD_SERVICE_UUID],
                                "is_jbd": True,
                            }
                        )
        except Exception:
            pass

        results.sort(key=lambda x: (not x["is_jbd"], -(x["rssi"] or -999)))
        return results

    async def connect(self, address: str, name: Optional[str] = None) -> dict[str, Any]:
        await self.disconnect()
        client = BleakClient(address, timeout=15.0)
        await client.connect()

        services = client.services
        if services.get_service(JBD_SERVICE_UUID):
            self.read_uuid = JBD_READ_UUID
            self.write_uuid = JBD_WRITE_UUID
        elif services.get_service(ALT_SERVICE_UUID):
            self.read_uuid = ALT_CHAR_UUID
            self.write_uuid = ALT_CHAR_UUID
        else:
            await client.disconnect()
            avail = [s.uuid for s in services]
            raise RuntimeError(f"JBD GATT service not found. Services: {avail}")

        self.client = client
        self.address = address
        self.name = name or address
        await self.client.start_notify(self.read_uuid, self._on_notify)
        await asyncio.sleep(0.3)

        try:
            hw_raw = await self.request(0xA5, 0x05)
            self.hardware = hw_raw.decode("ascii", errors="replace").strip("\x00 ")
        except Exception:
            self.hardware = None

        return await self.read_snapshot()

    async def disconnect(self) -> None:
        if self.client is not None:
            try:
                if self.client.is_connected:
                    try:
                        await self.client.stop_notify(self.read_uuid)
                    except Exception:
                        pass
                    await self.client.disconnect()
            finally:
                self.client = None
                self.address = None
                self.hardware = None
                self.last_snapshot = None

    async def send_raw_frame(self, frame: bytes, timeout: float = 3.0) -> bytes:
        if not self.connected or self.client is None:
            raise RuntimeError("Not connected to BMS")
        async with self._lock:
            self._buf.clear()
            self._expected_len = None
            loop = asyncio.get_running_loop()
            self._future = loop.create_future()
            self._log("TX", frame)
            await self.client.write_gatt_char(self.write_uuid, frame, response=False)
            raw = await asyncio.wait_for(self._future, timeout=timeout)
            self._log("RX", raw)
            return raw

    async def request(
        self, rw_mode: int, cmd: int, payload: bytes = b"", timeout: float = 3.0
    ) -> bytes:
        frame = build_frame(rw_mode, cmd, payload)
        raw = await self.send_raw_frame(frame, timeout=timeout)
        resp_cmd, status, resp_payload = verify_response(raw)
        if resp_cmd != cmd:
            raise ValueError(f"Unexpected cmd {resp_cmd:#04x} != {cmd:#04x}")
        if status != 0:
            raise RuntimeError(f"BMS error status {status:#04x} for cmd {cmd:#04x}")
        return resp_payload

    async def read_snapshot(self) -> dict[str, Any]:
        basic_raw = await self.request(0xA5, 0x03)
        cells_raw = await self.request(0xA5, 0x04)
        info = parse_basic_info(basic_raw)
        cells = parse_cell_voltages(cells_raw)
        snap = {
            "connected": True,
            "address": self.address,
            "name": self.name,
            "hardware": self.hardware,
            "basic": asdict(info),
            "cells_v": cells,
            "cell_min_v": min(cells) if cells else None,
            "cell_max_v": max(cells) if cells else None,
            "cell_delta_mv": round((max(cells) - min(cells)) * 1000, 1) if cells else None,
        }
        self.last_snapshot = snap
        return snap

    async def read_eeprom(self) -> dict[str, Any]:
        raw_regs: dict[int, int] = {}
        errors: list[str] = []
        for start, count in EEPROM_BATCHES:
            try:
                payload = struct.pack(">HB", start, count)
                resp = await self.request(0xA5, 0xFA, payload, timeout=3.0)
                if len(resp) < 3 + count * 2:
                    errors.append(f"Batch {start}+{count}: short response ({len(resp)}B)")
                    continue
                data = resp[3:]
                for i in range(count):
                    raw_regs[start + i] = struct.unpack(">H", data[i * 2 : i * 2 + 2])[0]
            except Exception as exc:
                errors.append(f"Batch {start}+{count}: {exc}")

        items = []
        for r in EEPROM_REGISTERS:
            raw = raw_regs.get(r.reg)
            items.append(
                {
                    **register_meta(r),
                    "raw": raw,
                    "value": decode_register(r, raw) if raw is not None else None,
                }
            )

        func_raw = raw_regs.get(29, 0)
        ntc_raw = raw_regs.get(30, 0)
        func_flags = [
            {"bit": bit, "key": key, "label": label, "enabled": bool((func_raw >> bit) & 1)}
            for bit, key, label in FUNCTION_BITS
        ]
        ntc_flags = [
            {"bit": i, "key": f"ntc_{i+1}", "label": f"NTC {i+1}", "enabled": bool((ntc_raw >> i) & 1)}
            for i in range(8)
        ]

        return {
            "registers": items,
            "function_flags": func_flags,
            "ntc_flags": ntc_flags,
            "errors": errors,
        }

    async def write_eeprom(self, updates: dict[str, float]) -> dict[str, Any]:
        if not updates:
            return {"written": []}
        to_write: list[tuple[int, str, int]] = []
        for key, val in updates.items():
            r = REGISTER_BY_KEY.get(key)
            if r is None:
                raise ValueError(f"Unknown register key: {key}")
            if float(val) < r.min_val or float(val) > r.max_val:
                raise ValueError(f"{r.label} out of range [{r.min_val}, {r.max_val}]")
            to_write.append((r.reg, key, encode_register(r, float(val))))

        await self.request(0x5A, 0x00, b"\x56\x78")
        try:
            written = []
            for reg, key, raw_u16 in to_write:
                payload = struct.pack(">HBH", reg, 1, raw_u16)
                await self.request(0x5A, 0xFA, payload)
                written.append({"reg": reg, "key": key, "raw": raw_u16})
        finally:
            await self.request(0x5A, 0x01, b"\x28\x28")

        return {"written": written}

    async def set_mosfet(self, target: str, enabled: bool) -> None:
        target_byte = 1 if target == "charge" else 0
        state_byte = 0 if enabled else 1
        await self.request(0x5A, 0xFB, bytes([target_byte, state_byte]))

    async def send_control(self, action: str) -> None:
        payload = CONTROL_PAYLOADS.get(action)
        if payload is None:
            raise ValueError(f"Unknown control action: {action}")
        await self.request(0x5A, 0x0A, payload)
