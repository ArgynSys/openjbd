#!/usr/bin/env python3
"""OpenJBD CLI & TUI — Agent-friendly and terminal-native JBD BMS tool."""

from __future__ import annotations

import argparse
import asyncio
import curses
import json
import sys
from pathlib import Path
from typing import Any, Optional

from jbd_ble import JbdBleManager
from jbd_protocol import REGISTER_BY_KEY


async def resolve_address(bms: JbdBleManager, address: Optional[str]) -> tuple[str, Optional[str]]:
    if address:
        return address, None
    devices = await bms.scan(timeout=5.0)
    jbd = [d for d in devices if d["is_jbd"]]
    if not jbd:
        raise RuntimeError("No JBD BMS found. Pass --address MAC or wake the BMS.")
    return jbd[0]["address"], jbd[0]["name"]


def print_status_human(snap: dict[str, Any]) -> None:
    b = snap["basic"]
    cells = snap.get("cells_v", [])
    print(f"=== OpenJBD ({snap['address']}) ===")
    print(f"Hardware:  {snap.get('hardware') or snap.get('name')} (SW {b['software_version']})")
    print(f"Voltage:   {b['voltage_v']:.2f} V | Current: {b['current_a']:+.2f} A ({b['power_w']:+.1f} W)")
    print(f"SOC:       {b['rsoc_percent']}% ({b['remaining_ah']:.2f} / {b['nominal_ah']:.2f} Ah) | Cycles: {b['cycles']}")
    print(f"MOSFETs:   CHG={'ON' if b['charge_mos_on'] else 'OFF'}  DSG={'ON' if b['discharge_mos_on'] else 'OFF'}")
    print(f"Temps:     {', '.join(f'{t:.1f}°C' for t in b['temps_c']) or 'n/a'}")
    print(f"Protect:   {', '.join(b['protection_flags']) or 'OK'}")
    if cells:
        print(
            f"Cells ({len(cells)}S): min={snap['cell_min_v']:.3f}V max={snap['cell_max_v']:.3f}V delta={snap['cell_delta_mv']:.1f}mV"
        )
        for i, v in enumerate(cells, 1):
            bal = " [BAL]" if i in b["balance_cells"] else ""
            print(f"  C{i:02d}: {v:.3f} V{bal}")


async def run_tui(bms: JbdBleManager, addr: str, name: Optional[str]) -> None:
    await bms.connect(addr, name=name)

    def _draw(stdscr: Any) -> None:
        curses.curs_set(0)
        stdscr.nodelay(True)
        curses.start_color()
        curses.use_default_colors()
        curses.init_pair(1, curses.COLOR_GREEN, -1)
        curses.init_pair(2, curses.COLOR_YELLOW, -1)
        curses.init_pair(3, curses.COLOR_RED, -1)
        curses.init_pair(4, curses.COLOR_CYAN, -1)

    async def _loop(stdscr: Any) -> None:
        _draw(stdscr)
        msg = "Keys: [c] Toggle CHG  [d] Toggle DSG  [p] Clear Prot  [q] Quit"
        while True:
            snap = await bms.read_snapshot()
            b = snap["basic"]
            stdscr.erase()
            stdscr.addstr(0, 0, f"OpenJBD TUI — {snap.get('hardware') or snap['address']} (SW {b['software_version']})", curses.A_BOLD | curses.color_pair(4))
            stdscr.addstr(2, 0, f"Voltage: {b['voltage_v']:.2f} V   Current: {b['current_a']:+.2f} A ({b['power_w']:+.1f} W)   SOC: {b['rsoc_percent']}% ({b['remaining_ah']:.2f}/{b['nominal_ah']:.2f} Ah)")
            stdscr.addstr(3, 0, f"Cycles:  {b['cycles']}   Temps: {', '.join(f'{t:.1f}C' for t in b['temps_c'])}")
            chg_c = curses.color_pair(1) if b["charge_mos_on"] else curses.color_pair(3)
            dsg_c = curses.color_pair(1) if b["discharge_mos_on"] else curses.color_pair(3)
            stdscr.addstr(4, 0, "MOSFETs: ")
            stdscr.addstr(f"CHG={'ON ' if b['charge_mos_on'] else 'OFF'} ", chg_c | curses.A_BOLD)
            stdscr.addstr(f"DSG={'ON ' if b['discharge_mos_on'] else 'OFF'}", dsg_c | curses.A_BOLD)
            prot = ", ".join(b["protection_flags"]) or "OK"
            stdscr.addstr(5, 0, f"Protect: {prot}", curses.color_pair(3 if b["protection_flags"] else 1))

            cells = snap.get("cells_v", [])
            stdscr.addstr(7, 0, f"Cells ({len(cells)}S): min={snap['cell_min_v']:.3f}V  max={snap['cell_max_v']:.3f}V  delta={snap['cell_delta_mv']:.1f}mV", curses.A_BOLD)
            for idx, v in enumerate(cells):
                row = 8 + (idx // 4)
                col = (idx % 4) * 18
                bal = "*" if (idx + 1) in b["balance_cells"] else " "
                color = curses.color_pair(2 if v == snap["cell_min_v"] else 4 if v == snap["cell_max_v"] else 0)
                stdscr.addstr(row, col, f"C{idx+1:02d}:{v:.3f}V{bal}", color)

            stdscr.addstr(14, 0, msg, curses.A_DIM)
            stdscr.refresh()

            for _ in range(15):
                ch = stdscr.getch()
                if ch in (ord("q"), ord("Q")):
                    return
                if ch == ord("c"):
                    await bms.set_mosfet("charge", not b["charge_mos_on"])
                elif ch == ord("d"):
                    await bms.set_mosfet("discharge", not b["discharge_mos_on"])
                elif ch == ord("p"):
                    await bms.send_control("clear_protection")
                await asyncio.sleep(0.1)

    stdscr = curses.initscr()
    try:
        curses.noecho()
        curses.cbreak()
        await _loop(stdscr)
    finally:
        curses.nocbreak()
        curses.echo()
        curses.endwin()
        await bms.disconnect()


async def async_main() -> int:
    common = argparse.ArgumentParser(add_help=False)
    common.add_argument("--address", "-a", help="BMS BLE MAC address (auto-detects if omitted)")
    common.add_argument("--json", action="store_true", help="Output machine-readable JSON")

    parser = argparse.ArgumentParser(
        prog="openjbd-cli",
        description="OpenJBD CLI & TUI for terminal users and AI agents",
        parents=[common],
    )
    sub = parser.add_subparsers(dest="cmd", required=True)

    sub.add_parser("scan", parents=[common], help="Scan nearby BLE devices")

    p_stat = sub.add_parser("status", parents=[common], help="Read live telemetry and cell voltages")
    p_stat.add_argument("--watch", type=float, default=0.0, help="Poll interval in seconds")

    sub.add_parser("tui", parents=[common], help="Launch live terminal UI (curses)")

    p_ee = sub.add_parser("eeprom", parents=[common], help="Read, write, export, or import EEPROM parameters")
    ee_sub = p_ee.add_subparsers(dest="ee_cmd", required=True)
    ee_sub.add_parser("read", parents=[common], help="Read all EEPROM registers")
    p_ee_get = ee_sub.add_parser("get", parents=[common], help="Get one register by key")
    p_ee_get.add_argument("key", choices=sorted(REGISTER_BY_KEY.keys()))
    p_ee_set = ee_sub.add_parser("set", parents=[common], help="Write one or more registers (key=value)")
    p_ee_set.add_argument("pairs", nargs="+", help="e.g. cell_ovp_mv=4180 bal_start_mv=3450")
    p_ee_set.add_argument("--yes", action="store_true", help="Skip confirmation prompt")
    p_ee_exp = ee_sub.add_parser("export", parents=[common], help="Export EEPROM to JSON file")
    p_ee_exp.add_argument("file")
    p_ee_imp = ee_sub.add_parser("import", parents=[common], help="Import EEPROM from JSON file")
    p_ee_imp.add_argument("file")
    p_ee_imp.add_argument("--yes", action="store_true", help="Skip confirmation prompt")

    p_mos = sub.add_parser("mosfet", parents=[common], help="Toggle charge/discharge MOSFET")
    p_mos.add_argument("target", choices=["charge", "discharge"])
    p_mos.add_argument("state", choices=["on", "off"])

    p_ctrl = sub.add_parser("control", parents=[common], help="Send BMS maintenance command (0x0A)")
    p_ctrl.add_argument(
        "action",
        choices=["clear_protection", "open_balance", "reset_capacity", "reboot", "sleep"],
    )
    p_ctrl.add_argument("--yes", action="store_true", help="Skip confirmation prompt")

    p_raw = sub.add_parser("raw", parents=[common], help="Send raw hex frame")
    p_raw.add_argument("hex_frame", help="Hex bytes, e.g. 'dd a5 03 00 ff fd 77'")

    args = parser.parse_args()
    bms = JbdBleManager()

    if args.cmd == "scan":
        devs = await bms.scan()
        if args.json:
            print(json.dumps({"devices": devs}, indent=2))
        else:
            for d in devs:
                tag = "[JBD]" if d["is_jbd"] else "     "
                print(f"{tag} {d['address']}  RSSI={d['rssi']:>4}  {d['name']}")
        return 0

    addr, name = await resolve_address(bms, args.address)
    if args.cmd == "tui":
        await run_tui(bms, addr, name)
        return 0

    await bms.connect(addr, name=name)
    try:
        if args.cmd == "status":
            while True:
                snap = await bms.read_snapshot()
                if args.json:
                    print(json.dumps(snap, indent=2), flush=True)
                else:
                    print_status_human(snap)
                if args.watch <= 0:
                    break
                await asyncio.sleep(args.watch)

        elif args.cmd == "eeprom":
            if args.ee_cmd == "read":
                data = await bms.read_eeprom()
                if args.json:
                    print(json.dumps(data, indent=2))
                else:
                    for r in data["registers"]:
                        print(f"0x{r['reg']:02x} {r['key']:20s} = {r['value']} {r['unit']}")
            elif args.ee_cmd == "get":
                data = await bms.read_eeprom()
                reg = next(r for r in data["registers"] if r["key"] == args.key)
                if args.json:
                    print(json.dumps(reg, indent=2))
                else:
                    print(f"{reg['key']} = {reg['value']} {reg['unit']}")
            elif args.ee_cmd == "set":
                updates: dict[str, float] = {}
                for pair in args.pairs:
                    k, v = pair.split("=", 1)
                    updates[k] = float(v)
                if not args.yes:
                    ans = input(f"Write {updates} to EEPROM? [y/N] ")
                    if ans.strip().lower() != "y":
                        print("Aborted.")
                        return 1
                res = await bms.write_eeprom(updates)
                print(json.dumps(res, indent=2) if args.json else f"Written: {res['written']}")
            elif args.ee_cmd == "export":
                data = await bms.read_eeprom()
                out = {r["key"]: r["value"] for r in data["registers"] if r["value"] is not None}
                Path(args.file).write_text(json.dumps(out, indent=2), encoding="utf-8")
                print(f"Exported {len(out)} registers to {args.file}")
            elif args.ee_cmd == "import":
                cfg = json.loads(Path(args.file).read_text(encoding="utf-8"))
                updates = {k: float(v) for k, v in cfg.items() if k in REGISTER_BY_KEY}
                if not args.yes:
                    ans = input(f"Write {len(updates)} registers from {args.file}? [y/N] ")
                    if ans.strip().lower() != "y":
                        print("Aborted.")
                        return 1
                res = await bms.write_eeprom(updates)
                print(json.dumps(res, indent=2) if args.json else f"Imported {len(res['written'])} registers")

        elif args.cmd == "mosfet":
            await bms.set_mosfet(args.target, args.state == "on")
            snap = await bms.read_snapshot()
            print(json.dumps(snap, indent=2) if args.json else f"{args.target} -> {args.state}")

        elif args.cmd == "control":
            if not args.yes:
                ans = input(f"Send BMS control '{args.action}'? [y/N] ")
                if ans.strip().lower() != "y":
                    print("Aborted.")
                    return 1
            await bms.send_control(args.action)
            print(json.dumps({"ok": True, "action": args.action}) if args.json else f"Sent {args.action}")

        elif args.cmd == "raw":
            resp = await bms.send_raw_frame(bytes.fromhex(args.hex_frame))
            print(json.dumps({"rx_hex": resp.hex(" ")}) if args.json else resp.hex(" "))
    finally:
        await bms.disconnect()
    return 0


def main() -> int:
    return asyncio.run(async_main())


if __name__ == "__main__":
    raise SystemExit(main())
