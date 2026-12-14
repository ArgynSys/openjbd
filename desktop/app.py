#!/usr/bin/env python3
"""OpenJBD — Native Qt6 Desktop Application for JBD / XiaoXiang BMS."""

from __future__ import annotations

import asyncio
import json
import sys
import threading
from collections import deque
from pathlib import Path
from typing import Any, Coroutine, Optional

from PySide6.QtCore import QObject, Qt, QTimer, Signal
from PySide6.QtGui import QColor, QFont, QIcon, QPainter, QPainterPath, QPen
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QComboBox,
    QDoubleSpinBox,
    QFileDialog,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QHeaderView,
    QLabel,
    QLineEdit,
    QMainWindow,
    QMessageBox,
    QPlainTextEdit,
    QProgressBar,
    QPushButton,
    QScrollArea,
    QSpinBox,
    QStatusBar,
    QTableWidget,
    QTableWidgetItem,
    QTabWidget,
    QVBoxLayout,
    QWidget,
)

from i18n import LANGUAGES, tr
from jbd_ble import JbdBleManager

DARK_STYLESHEET = """
QMainWindow, QWidget {
    background-color: #0d1117;
    color: #e6edf3;
    font-family: "Inter", "Segoe UI", "Noto Sans", sans-serif;
    font-size: 13px;
}
QFrame#Card {
    background-color: #161b22;
    border: 1px solid #30363d;
    border-radius: 10px;
}
QLabel#CardTitle {
    color: #8b949e;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
}
QLabel#Metric {
    font-family: "JetBrains Mono", "Consolas", monospace;
    font-size: 24px;
    font-weight: 700;
    color: #f0f6fc;
}
QLabel#SubMetric {
    color: #8b949e;
    font-size: 12px;
}
QPushButton {
    background-color: #21262d;
    color: #e6edf3;
    border: 1px solid #30363d;
    border-radius: 6px;
    padding: 6px 14px;
    font-weight: 600;
}
QPushButton:hover:enabled {
    border-color: #58a6ff;
    background-color: #292e36;
}
QPushButton:disabled {
    color: #484f58;
    border-color: #21262d;
}
QPushButton#Primary {
    background-color: #1f6feb;
    border-color: #388bfd;
    color: #ffffff;
}
QPushButton#Primary:hover:enabled {
    background-color: #388bfd;
}
QPushButton#Danger {
    background-color: #3d1c1e;
    border-color: #f85149;
    color: #ff7b72;
}
QPushButton#Danger:hover:enabled {
    background-color: #5a2225;
}
QPushButton#MosOn {
    background-color: #163322;
    border-color: #3fb950;
    color: #56d364;
}
QPushButton#MosOff {
    background-color: #21262d;
    border-color: #30363d;
    color: #8b949e;
}
QComboBox, QLineEdit, QSpinBox, QDoubleSpinBox {
    background-color: #0d1117;
    border: 1px solid #30363d;
    border-radius: 6px;
    padding: 5px 8px;
    color: #e6edf3;
}
QTabWidget::pane {
    border: 1px solid #30363d;
    border-radius: 8px;
    background-color: #0d1117;
}
QTabBar::tab {
    background-color: #161b22;
    color: #8b949e;
    padding: 8px 16px;
    border-top-left-radius: 6px;
    border-top-right-radius: 6px;
    margin-right: 4px;
}
QTabBar::tab:selected {
    background-color: #1f2630;
    color: #e6edf3;
    border-bottom: 2px solid #58a6ff;
}
QTableWidget {
    background-color: #161b22;
    gridline-color: #21262d;
    border: none;
}
QHeaderView::section {
    background-color: #1f2630;
    color: #8b949e;
    padding: 6px;
    border: none;
    border-bottom: 1px solid #30363d;
    font-weight: 600;
}
QProgressBar {
    background-color: #0d1117;
    border: 1px solid #30363d;
    border-radius: 4px;
    text-align: center;
    height: 12px;
}
QProgressBar::chunk {
    background-color: #3fb950;
    border-radius: 3px;
}
QPlainTextEdit {
    background-color: #090c10;
    border: 1px solid #30363d;
    border-radius: 8px;
    font-family: "JetBrains Mono", "Consolas", monospace;
    font-size: 12px;
}
"""


class AsyncBridge(QObject):
    """Runs bleak coroutines on a dedicated asyncio thread and delivers results via Qt Signals."""

    task_done = Signal(str, object)
    task_error = Signal(str, str)

    def __init__(self) -> None:
        super().__init__()
        self._loop = asyncio.new_event_loop()
        self._thread = threading.Thread(target=self._run, daemon=True)
        self._thread.start()

    def _run(self) -> None:
        asyncio.set_event_loop(self._loop)
        self._loop.run_forever()

    def submit(self, tag: str, coro: Coroutine[Any, Any, Any]) -> None:
        fut = asyncio.run_coroutine_threadsafe(coro, self._loop)

        def _done(f: Any) -> None:
            try:
                res = f.result()
                self.task_done.emit(tag, res)
            except Exception as exc:
                self.task_error.emit(tag, str(exc))

        fut.add_done_callback(_done)

    def stop(self) -> None:
        self._loop.call_soon_threadsafe(self._loop.stop)


class SparklineChart(QFrame):
    """Lightweight vector sparkline for live Pack Voltage & Current."""

    def __init__(self) -> None:
        super().__init__()
        self.setObjectName("Card")
        self.setMinimumHeight(130)
        self.voltages: deque[float] = deque(maxlen=90)
        self.currents: deque[float] = deque(maxlen=90)

    def push(self, v: float, a: float) -> None:
        self.voltages.append(v)
        self.currents.append(a)
        self.update()

    def clear_data(self) -> None:
        self.voltages.clear()
        self.currents.clear()
        self.update()

    def paintEvent(self, event: Any) -> None:
        super().paintEvent(event)
        painter = QPainter(self)
        painter.setRenderHint(QPainter.RenderHint.Antialiasing)
        w = self.width()
        h = self.height()
        pad_x, pad_y = 14, 24

        painter.setPen(QColor("#8b949e"))
        painter.setFont(QFont("Inter", 9, QFont.Weight.Bold))
        painter.drawText(pad_x, 18, "LIVE TELEMETRY HISTORY (VOLTAGE / CURRENT)")

        if len(self.voltages) < 2:
            painter.setPen(QColor("#484f58"))
            painter.drawText(pad_x, h // 2 + 6, "Waiting for live samples...")
            return

        self._draw_series(painter, list(self.voltages), w, h, pad_x, pad_y, QColor("#58a6ff"))
        self._draw_series(painter, list(self.currents), w, h, pad_x, pad_y, QColor("#3fb950"))

    def _draw_series(
        self, painter: QPainter, data: list[float], w: int, h: int, px: int, py: int, color: QColor
    ) -> None:
        lo, hi = min(data), max(data)
        span = max(hi - lo, 0.05)
        usable_w = max(w - 2 * px, 10)
        usable_h = max(h - py - 14, 10)

        path = QPainterPath()
        for idx, val in enumerate(data):
            x = px + (idx / max(len(data) - 1, 1)) * usable_w
            y = py + usable_h - ((val - lo) / span) * usable_h
            if idx == 0:
                path.moveTo(x, y)
            else:
                path.lineTo(x, y)
        painter.setPen(QPen(color, 2.0))
        painter.drawPath(path)


class CellCard(QFrame):
    def __init__(self, idx: int) -> None:
        super().__init__()
        self.setObjectName("Card")
        lay = QVBoxLayout(self)
        lay.setContentsMargins(10, 8, 10, 8)
        lay.setSpacing(4)

        top = QHBoxLayout()
        self.lbl_num = QLabel(f"C{idx:02d}")
        self.lbl_num.setStyleSheet("color:#8b949e; font-size:11px; font-weight:700;")
        self.lbl_tag = QLabel("")
        self.lbl_tag.setStyleSheet("color:#58a6ff; font-size:10px; font-weight:700;")
        top.addWidget(self.lbl_num)
        top.addStretch()
        top.addWidget(self.lbl_tag)

        self.lbl_v = QLabel("-- V")
        self.lbl_v.setStyleSheet("font-family:monospace; font-size:15px; font-weight:700;")

        self.bar = QProgressBar()
        self.bar.setRange(0, 1000)
        self.bar.setTextVisible(False)
        self.bar.setFixedHeight(7)

        lay.addLayout(top)
        lay.addWidget(self.lbl_v)
        lay.addWidget(self.bar)

    def update_cell(self, v: float, is_min: bool, is_max: bool, is_bal: bool) -> None:
        self.lbl_v.setText(f"{v:.3f} V")
        pct = int(max(0.0, min(1000.0, ((v - 2.8) / (4.25 - 2.8)) * 1000.0)))
        self.bar.setValue(pct)
        tags = []
        if is_bal:
            tags.append("BAL")
        if is_min:
            tags.append("MIN")
        if is_max:
            tags.append("MAX")
        self.lbl_tag.setText(" ".join(tags))
        if is_min:
            self.setStyleSheet("QFrame#Card { border: 1px solid #d29922; }")
        elif is_max:
            self.setStyleSheet("QFrame#Card { border: 1px solid #58a6ff; }")
        else:
            self.setStyleSheet("")


class OpenJbdWindow(QMainWindow):
    def __init__(self) -> None:
        super().__init__()
        self.setWindowTitle("OpenJBD — FOSS BMS Utility")
        self.resize(1160, 780)
        self.bms = JbdBleManager()
        self.lang = "en"
        self.bridge = AsyncBridge()
        self.bridge.task_done.connect(self._on_task_done)
        self.bridge.task_error.connect(self._on_task_error)

        self.last_snap: Optional[dict[str, Any]] = None
        self.eeprom_data: Optional[dict[str, Any]] = None
        self.dirty_updates: dict[str, float] = {}
        self.cell_cards: list[CellCard] = []
        self._busy = False

        self._build_ui()

        self.poll_timer = QTimer(self)
        self.poll_timer.setInterval(1500)
        self.poll_timer.timeout.connect(self._poll_once)

        QTimer.singleShot(250, self.on_scan)

    def closeEvent(self, event: Any) -> None:
        self.poll_timer.stop()
        self.bridge.submit("disconnect", self.bms.disconnect())
        self.bridge.stop()
        super().closeEvent(event)

    def _make_card(self, title: str) -> tuple[QFrame, QVBoxLayout, QLabel, QLabel, QLabel]:
        card = QFrame()
        card.setObjectName("Card")
        lay = QVBoxLayout(card)
        lay.setContentsMargins(14, 12, 14, 12)
        t = QLabel(title)
        t.setObjectName("CardTitle")
        m = QLabel("--")
        m.setObjectName("Metric")
        s = QLabel("")
        s.setObjectName("SubMetric")
        lay.addWidget(t)
        lay.addWidget(m)
        lay.addWidget(s)
        return card, lay, t, m, s

    def _build_ui(self) -> None:
        root = QWidget()
        self.setCentralWidget(root)
        main_lay = QVBoxLayout(root)
        main_lay.setContentsMargins(14, 12, 14, 12)
        main_lay.setSpacing(10)

        top = QHBoxLayout()
        title = QLabel("⚡ OpenJBD")
        title.setStyleSheet("font-size:17px; font-weight:700;")
        self.lbl_conn = QLabel("Disconnected")
        self.lbl_conn.setStyleSheet(
            "padding:3px 10px; border-radius:10px; background:#2d1618; color:#ff7b72; font-weight:600;"
        )
        self.lbl_hw = QLabel("")
        self.lbl_hw.setStyleSheet("color:#8b949e;")

        self.btn_scan = QPushButton("Scan BLE")
        self.btn_scan.clicked.connect(self.on_scan)
        self.combo_dev = QComboBox()
        self.combo_dev.setMinimumWidth(300)
        self.btn_connect = QPushButton("Connect")
        self.btn_connect.setObjectName("Primary")
        self.btn_connect.clicked.connect(self.on_connect)
        self.btn_disconnect = QPushButton("Disconnect")
        self.btn_disconnect.setEnabled(False)
        self.btn_disconnect.clicked.connect(self.on_disconnect)

        self.combo_lang = QComboBox()
        for code, label in LANGUAGES.items():
            self.combo_lang.addItem(label, userData=code)
        self.combo_lang.currentIndexChanged.connect(self._on_lang_changed)

        top.addWidget(title)
        top.addWidget(self.lbl_conn)
        top.addWidget(self.lbl_hw)
        top.addStretch()
        top.addWidget(self.combo_lang)
        top.addWidget(self.btn_scan)
        top.addWidget(self.combo_dev)
        top.addWidget(self.btn_connect)
        top.addWidget(self.btn_disconnect)
        main_lay.addLayout(top)

        self.tabs = QTabWidget()
        main_lay.addWidget(self.tabs, 1)

        self._build_dashboard_tab()
        self._build_params_tab()
        self._build_controls_tab()

        self.status = QStatusBar()
        self.setStatusBar(self.status)
        self.status.showMessage("Ready. Scanning for BLE BMS...")

    def _build_dashboard_tab(self) -> None:
        tab = QWidget()
        lay = QVBoxLayout(tab)
        lay.setContentsMargins(12, 12, 12, 12)
        lay.setSpacing(10)

        kpis = QHBoxLayout()
        c1, _, self.t_voltage, self.m_voltage, self.s_cells = self._make_card("Pack Voltage")
        c2, _, self.t_current, self.m_current, self.s_power = self._make_card("Current / Power")
        c3, _, self.t_soc, self.m_soc, self.s_cap = self._make_card("State of Charge")
        c4, _, self.t_cycles, self.m_cycles, self.s_date = self._make_card("Cycles & Mfg Date")
        for c in (c1, c2, c3, c4):
            kpis.addWidget(c)
        lay.addLayout(kpis)

        row2 = QHBoxLayout()
        mos_card = QFrame()
        mos_card.setObjectName("Card")
        mos_lay = QVBoxLayout(mos_card)
        self.t_mos = QLabel("MOSFET SWITCHES")
        self.t_mos.setObjectName("CardTitle")
        mos_btns = QHBoxLayout()
        self.btn_chg_mos = QPushButton("CHG: --")
        self.btn_chg_mos.clicked.connect(lambda: self.on_toggle_mos("charge"))
        self.btn_dsg_mos = QPushButton("DSG: --")
        self.btn_dsg_mos.clicked.connect(lambda: self.on_toggle_mos("discharge"))
        mos_btns.addWidget(self.btn_chg_mos)
        mos_btns.addWidget(self.btn_dsg_mos)
        mos_lay.addWidget(self.t_mos)
        mos_lay.addLayout(mos_btns)

        temp_card, _, self.t_temps, self.m_temps, self.s_temps = self._make_card("Temperatures (NTC)")
        self.m_temps.setStyleSheet("font-size:17px; font-weight:700; font-family:monospace;")
        prot_card, _, self.t_prot, self.m_prot, self.s_prot = self._make_card("Protection Status")
        self.m_prot.setStyleSheet("font-size:15px; font-weight:700;")

        row2.addWidget(mos_card)
        row2.addWidget(temp_card)
        row2.addWidget(prot_card)
        lay.addLayout(row2)

        self.chart = SparklineChart()
        lay.addWidget(self.chart)

        cells_card = QFrame()
        cells_card.setObjectName("Card")
        cells_outer = QVBoxLayout(cells_card)
        self.t_cells_box = QLabel("CELL VOLTAGES")
        self.t_cells_box.setObjectName("CardTitle")
        cells_outer.addWidget(self.t_cells_box)

        scroll = QScrollArea()
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)
        self.cells_host = QWidget()
        self.cells_grid = QGridLayout(self.cells_host)
        self.cells_grid.setSpacing(8)
        scroll.setWidget(self.cells_host)
        cells_outer.addWidget(scroll)
        lay.addWidget(cells_card, 1)

        self.tabs.addTab(tab, "Dashboard")

    def _build_params_tab(self) -> None:
        tab = QWidget()
        lay = QVBoxLayout(tab)
        lay.setContentsMargins(12, 12, 12, 12)
        lay.setSpacing(10)

        bar = QHBoxLayout()
        self.btn_read_eeprom = QPushButton("Read All from BMS")
        self.btn_read_eeprom.setObjectName("Primary")
        self.btn_read_eeprom.clicked.connect(self.on_read_eeprom)

        self.btn_write_eeprom = QPushButton("Write Changed to EEPROM")
        self.btn_write_eeprom.setObjectName("Danger")
        self.btn_write_eeprom.setEnabled(False)
        self.btn_write_eeprom.clicked.connect(self.on_write_eeprom)

        self.btn_export = QPushButton("Export JSON")
        self.btn_export.clicked.connect(self.on_export_json)
        self.btn_import = QPushButton("Import JSON")
        self.btn_import.clicked.connect(self.on_import_json)

        bar.addWidget(self.btn_read_eeprom)
        bar.addWidget(self.btn_write_eeprom)
        bar.addStretch()
        bar.addWidget(self.btn_export)
        bar.addWidget(self.btn_import)
        lay.addLayout(bar)

        self.param_tabs = QTabWidget()
        lay.addWidget(self.param_tabs, 1)
        self.tabs.addTab(tab, "EEPROM Parameters")

    def _build_controls_tab(self) -> None:
        tab = QWidget()
        lay = QVBoxLayout(tab)
        lay.setContentsMargins(12, 12, 12, 12)
        lay.setSpacing(10)

        ctrl_card = QFrame()
        ctrl_card.setObjectName("Card")
        cl = QVBoxLayout(ctrl_card)
        self.t_bms_cmds = QLabel("BMS MAINTENANCE COMMANDS (0x0A)")
        self.t_bms_cmds.setObjectName("CardTitle")
        cl.addWidget(self.t_bms_cmds)
        btns = QHBoxLayout()
        self.ctrl_btns: dict[str, QPushButton] = {}
        for key, action, danger in [
            ("clear_protection", "clear_protection", False),
            ("open_balance", "open_balance", False),
            ("reset_capacity", "reset_capacity", False),
            ("reboot", "reboot", True),
            ("sleep", "sleep", True),
        ]:
            b = QPushButton(tr(self.lang, key))
            if danger:
                b.setObjectName("Danger")
            b.clicked.connect(lambda _=False, a=action: self.on_control(a))
            self.ctrl_btns[key] = b
            btns.addWidget(b)
        btns.addStretch()
        cl.addLayout(btns)
        lay.addWidget(ctrl_card)

        raw_card = QFrame()
        raw_card.setObjectName("Card")
        rl = QVBoxLayout(raw_card)
        self.t_raw_console = QLabel("RAW HEX FRAME CONSOLE")
        self.t_raw_console.setObjectName("CardTitle")
        rl.addWidget(self.t_raw_console)
        send_row = QHBoxLayout()
        self.txt_raw = QLineEdit()
        self.txt_raw.setPlaceholderText("e.g. dd a5 03 00 ff fd 77")
        self.btn_send_raw = QPushButton("Send Raw Hex")
        self.btn_send_raw.clicked.connect(self.on_send_raw)
        send_row.addWidget(self.txt_raw, 1)
        send_row.addWidget(self.btn_send_raw)
        rl.addLayout(send_row)

        self.log_box = QPlainTextEdit()
        self.log_box.setReadOnly(True)
        rl.addWidget(self.log_box, 1)
        lay.addWidget(raw_card, 1)

        self.tabs.addTab(tab, "Controls & Console")

    def _on_lang_changed(self) -> None:
        self.lang = self.combo_lang.currentData() or "en"
        self._apply_lang()

    def _apply_lang(self) -> None:
        L = self.lang
        self.btn_scan.setText(tr(L, "scan_ble"))
        self.btn_connect.setText(tr(L, "connect"))
        self.btn_disconnect.setText(tr(L, "disconnect"))
        self.lbl_conn.setText(tr(L, "connected" if self.bms.connected else "disconnected"))
        self.tabs.setTabText(0, tr(L, "tab_dashboard"))
        self.tabs.setTabText(1, tr(L, "tab_params"))
        self.tabs.setTabText(2, tr(L, "tab_controls"))
        self.t_voltage.setText(tr(L, "pack_voltage"))
        self.t_current.setText(tr(L, "current_power"))
        self.t_soc.setText(tr(L, "soc"))
        self.t_cycles.setText(tr(L, "cycles_date"))
        self.t_mos.setText(tr(L, "mosfet_switches"))
        self.t_temps.setText(tr(L, "temps_ntc"))
        self.t_prot.setText(tr(L, "protection_status"))
        self.t_cells_box.setText(tr(L, "cell_voltages"))
        self.btn_read_eeprom.setText(tr(L, "read_eeprom"))
        self.btn_write_eeprom.setText(tr(L, "write_eeprom"))
        self.btn_export.setText(tr(L, "export_json"))
        self.btn_import.setText(tr(L, "import_json"))
        self.t_bms_cmds.setText(tr(L, "bms_commands"))
        for k, b in self.ctrl_btns.items():
            b.setText(tr(L, k))
        self.t_raw_console.setText(tr(L, "raw_console"))
        self.btn_send_raw.setText(tr(L, "send_raw"))
        if self.eeprom_data:
            self._render_eeprom(self.eeprom_data)

    def on_scan(self) -> None:
        self.btn_scan.setEnabled(False)
        self.status.showMessage("Scanning BLE devices (5s)...")
        self.bridge.submit("scan", self.bms.scan(timeout=5.0))

    def on_connect(self) -> None:
        dev = self.combo_dev.currentData()
        if not dev:
            QMessageBox.information(self, "OpenJBD", "Scan and select a BMS device first.")
            return
        self.btn_connect.setEnabled(False)
        self.chart.clear_data()
        self.status.showMessage(f"Connecting to {dev['address']}...")
        self.bridge.submit("connect", self.bms.connect(dev["address"], name=dev["name"]))

    def on_disconnect(self) -> None:
        self.poll_timer.stop()
        self.bridge.submit("disconnect", self.bms.disconnect())

    def _poll_once(self) -> None:
        if self._busy or not self.bms.connected:
            return
        self._busy = True
        self.bridge.submit("poll", self.bms.read_snapshot())

    def on_toggle_mos(self, target: str) -> None:
        if not self.last_snap or not self.bms.connected:
            return
        b = self.last_snap["basic"]
        cur = b["charge_mos_on"] if target == "charge" else b["discharge_mos_on"]
        self._busy = True

        async def _do() -> dict[str, Any]:
            await self.bms.set_mosfet(target, not cur)
            return await self.bms.read_snapshot()

        self.bridge.submit("mos", _do())

    def on_read_eeprom(self) -> None:
        if not self.bms.connected:
            QMessageBox.information(self, "OpenJBD", "Connect to a BMS first.")
            return
        self._busy = True
        self.btn_read_eeprom.setEnabled(False)
        self.status.showMessage("Reading all EEPROM registers...")
        self.bridge.submit("eeprom_read", self.bms.read_eeprom())

    def on_write_eeprom(self) -> None:
        if not self.dirty_updates:
            return
        summary = "\n".join(f"• {k} = {v}" for k, v in self.dirty_updates.items())
        ans = QMessageBox.question(
            self,
            "Confirm EEPROM Write",
            f"Write {len(self.dirty_updates)} modified parameter(s) to BMS EEPROM?\n\n{summary}",
        )
        if ans != QMessageBox.StandardButton.Yes:
            return
        self._busy = True
        updates = dict(self.dirty_updates)
        self.bridge.submit("eeprom_write", self.bms.write_eeprom(updates))

    def on_control(self, action: str) -> None:
        if not self.bms.connected:
            return
        ans = QMessageBox.question(self, "Confirm Command", f"Send BMS command '{action}'?")
        if ans != QMessageBox.StandardButton.Yes:
            return
        self._busy = True

        async def _do() -> dict[str, Any]:
            await self.bms.send_control(action)
            return await self.bms.read_snapshot()

        self.bridge.submit("control", _do())

    def on_send_raw(self) -> None:
        if not self.bms.connected:
            return
        raw_hex = self.txt_raw.text().strip()
        if not raw_hex:
            return
        self._busy = True
        frame = bytes.fromhex(raw_hex)
        self.bridge.submit("raw", self.bms.send_raw_frame(frame))

    def _on_task_done(self, tag: str, res: Any) -> None:
        if tag == "scan":
            self.btn_scan.setEnabled(True)
            self.combo_dev.clear()
            for d in res:
                tag_str = "[JBD] " if d["is_jbd"] else ""
                self.combo_dev.addItem(
                    f"{tag_str}{d['name']} ({d['address']}) {d['rssi']} dBm",
                    userData=d,
                )
            self.status.showMessage(f"Found {len(res)} BLE devices.")
        elif tag == "connect":
            self.btn_connect.setEnabled(True)
            self._apply_snapshot(res)
            self.poll_timer.start()
            self.status.showMessage(f"Connected to {res['name']} ({res['address']})")
        elif tag == "disconnect":
            self.lbl_conn.setText("Disconnected")
            self.lbl_conn.setStyleSheet(
                "padding:3px 10px; border-radius:10px; background:#2d1618; color:#ff7b72; font-weight:600;"
            )
            self.lbl_hw.setText("")
            self.btn_disconnect.setEnabled(False)
            self.status.showMessage("Disconnected.")
        elif tag in ("poll", "mos", "control"):
            self._busy = False
            self._apply_snapshot(res)
        elif tag == "eeprom_read":
            self._busy = False
            self.btn_read_eeprom.setEnabled(True)
            self.eeprom_data = res
            self.dirty_updates.clear()
            self.btn_write_eeprom.setEnabled(False)
            self._render_eeprom(res)
            self.status.showMessage(
                f"Loaded {len(res['registers'])} EEPROM registers ({len(res['errors'])} warnings)."
            )
        elif tag == "eeprom_write":
            self._busy = False
            QMessageBox.information(
                self, "Success", f"Written {len(res['written'])} parameter(s) to EEPROM."
            )
            self.on_read_eeprom()
        elif tag == "raw":
            self._busy = False
            self.status.showMessage(f"RX: {res.hex(' ')}")
            self._refresh_log()

    def _on_task_error(self, tag: str, err: str) -> None:
        self._busy = False
        if tag == "scan":
            self.btn_scan.setEnabled(True)
        elif tag == "connect":
            self.btn_connect.setEnabled(True)
            QMessageBox.critical(self, "Connection failed", err)
        elif tag == "eeprom_read":
            self.btn_read_eeprom.setEnabled(True)
            QMessageBox.critical(self, "EEPROM read failed", err)
        elif tag == "eeprom_write":
            QMessageBox.critical(self, "EEPROM write failed", err)
        elif tag != "poll":
            QMessageBox.warning(self, f"{tag} error", err)
        self.status.showMessage(f"{tag} error: {err}")

    def _apply_snapshot(self, snap: dict[str, Any]) -> None:
        self.last_snap = snap
        b = snap["basic"]
        self.lbl_conn.setText("Connected")
        self.lbl_conn.setStyleSheet(
            "padding:3px 10px; border-radius:10px; background:#163322; color:#56d364; font-weight:600;"
        )
        self.lbl_hw.setText(f"{snap.get('hardware') or snap['name']} • SW {b['software_version']}")
        self.btn_disconnect.setEnabled(True)

        self.m_voltage.setText(f"{b['voltage_v']:.2f} V")
        self.s_cells.setText(
            f"{b['cell_count']}S • min {snap['cell_min_v']:.3f}V • max {snap['cell_max_v']:.3f}V • Δ {snap['cell_delta_mv']} mV"
        )
        self.m_current.setText(f"{b['current_a']:+.2f} A")
        self.s_power.setText(f"{b['power_w']:+.1f} W")
        self.m_soc.setText(f"{b['rsoc_percent']} %")
        self.s_cap.setText(f"{b['remaining_ah']:.2f} / {b['nominal_ah']:.2f} Ah")
        self.m_cycles.setText(str(b["cycles"]))
        self.s_date.setText(f"Mfg: {b['production_date']}")

        self.btn_chg_mos.setText(f"CHG: {'ON' if b['charge_mos_on'] else 'OFF'}")
        self.btn_chg_mos.setObjectName("MosOn" if b["charge_mos_on"] else "MosOff")
        self.btn_chg_mos.style().unpolish(self.btn_chg_mos)
        self.btn_chg_mos.style().polish(self.btn_chg_mos)

        self.btn_dsg_mos.setText(f"DSG: {'ON' if b['discharge_mos_on'] else 'OFF'}")
        self.btn_dsg_mos.setObjectName("MosOn" if b["discharge_mos_on"] else "MosOff")
        self.btn_dsg_mos.style().unpolish(self.btn_dsg_mos)
        self.btn_dsg_mos.style().polish(self.btn_dsg_mos)

        self.m_temps.setText("  •  ".join(f"{t:.1f}°C" for t in b["temps_c"]) or "n/a")
        if b["protection_flags"]:
            self.m_prot.setText(", ".join(b["protection_flags"]))
            self.m_prot.setStyleSheet("font-size:15px; font-weight:700; color:#ff7b72;")
        else:
            self.m_prot.setText("OK (No active protections)")
            self.m_prot.setStyleSheet("font-size:15px; font-weight:700; color:#56d364;")

        self.chart.push(b["voltage_v"], b["current_a"])

        cells = snap.get("cells_v", [])
        if len(self.cell_cards) != len(cells):
            for c in self.cell_cards:
                c.setParent(None)
            self.cell_cards.clear()
            cols = 6
            for i in range(len(cells)):
                card = CellCard(i + 1)
                self.cell_cards.append(card)
                self.cells_grid.addWidget(card, i // cols, i % cols)

        for idx, v in enumerate(cells):
            self.cell_cards[idx].update_cell(
                v,
                is_min=(v == snap["cell_min_v"]),
                is_max=(v == snap["cell_max_v"]),
                is_bal=((idx + 1) in b["balance_cells"]),
            )
        self._refresh_log()

    def _render_eeprom(self, data: dict[str, Any]) -> None:
        self.param_tabs.clear()
        groups: dict[str, list[dict[str, Any]]] = {}
        for r in data["registers"]:
            if r["section"] == "Flags":
                continue
            groups.setdefault(r["section"], []).append(r)

        for section, regs in groups.items():
            tbl = QTableWidget(len(regs), 5)
            tbl.setHorizontalHeaderLabels([
                tr(self.lang, "col_reg"),
                tr(self.lang, "col_param"),
                tr(self.lang, "col_value"),
                tr(self.lang, "col_unit"),
                tr(self.lang, "col_range"),
            ])
            tbl.horizontalHeader().setSectionResizeMode(1, QHeaderView.ResizeMode.Stretch)
            tbl.verticalHeader().setVisible(False)
            for row, r in enumerate(regs):
                for col, text in [
                    (0, f"0x{r['reg']:02X}"),
                    (1, r["label"]),
                    (3, r["unit"]),
                    (4, f"{r['min_val']} .. {r['max_val']}"),
                ]:
                    item = QTableWidgetItem(text)
                    item.setFlags(Qt.ItemFlag.ItemIsEnabled)
                    tbl.setItem(row, col, item)

                if r["value"] is not None:
                    if r["step"] >= 1 and r["codec"] in ("u16", "s16", "bitmask16"):
                        spin: QSpinBox | QDoubleSpinBox = QSpinBox()
                        spin.setRange(int(r["min_val"]), int(r["max_val"]))
                        spin.setValue(int(r["value"]))
                    else:
                        spin = QDoubleSpinBox()
                        spin.setDecimals(2 if r["step"] < 0.1 else 1)
                        spin.setSingleStep(r["step"])
                        spin.setRange(float(r["min_val"]), float(r["max_val"]))
                        spin.setValue(float(r["value"]))

                    orig = r["value"]
                    key = r["key"]

                    def on_changed(val: float, k: str = key, o: Any = orig, w: Any = spin) -> None:
                        if float(val) != float(o):
                            self.dirty_updates[k] = float(val)
                            w.setStyleSheet("border: 1px solid #d29922;")
                        else:
                            self.dirty_updates.pop(k, None)
                            w.setStyleSheet("")
                        self.btn_write_eeprom.setEnabled(bool(self.dirty_updates))

                    spin.valueChanged.connect(on_changed)
                    tbl.setCellWidget(row, 2, spin)
            self.param_tabs.addTab(tbl, tr(self.lang, f"sec_{section}"))

        flags_page = QWidget()
        fl = QVBoxLayout(flags_page)
        grid = QGridLayout()
        func_reg = next((r for r in data["registers"] if r["key"] == "function_config"), None)
        ntc_reg = next((r for r in data["registers"] if r["key"] == "ntc_config"), None)
        self._func_mask = int(func_reg["raw"] or 0) if func_reg else 0
        self._ntc_mask = int(ntc_reg["raw"] or 0) if ntc_reg else 0

        all_toggles = [("func", f) for f in data["function_flags"]] + [
            ("ntc", n) for n in data["ntc_flags"]
        ]
        for idx, (kind, item) in enumerate(all_toggles):
            cb = QCheckBox(item["label"])
            cb.setChecked(item["enabled"])
            bit = item["bit"]

            def on_toggle(state: int, k: str = kind, b: int = bit) -> None:
                checked = state == Qt.CheckState.Checked.value
                if k == "func":
                    if checked:
                        self._func_mask |= 1 << b
                    else:
                        self._func_mask &= ~(1 << b)
                    self.dirty_updates["function_config"] = float(self._func_mask)
                else:
                    if checked:
                        self._ntc_mask |= 1 << b
                    else:
                        self._ntc_mask &= ~(1 << b)
                    self.dirty_updates["ntc_config"] = float(self._ntc_mask)
                self.btn_write_eeprom.setEnabled(True)

            cb.stateChanged.connect(on_toggle)
            grid.addWidget(cb, idx // 4, idx % 4)
        fl.addLayout(grid)
        fl.addStretch()
        self.param_tabs.addTab(flags_page, tr(self.lang, "sec_Flags"))

    def on_export_json(self) -> None:
        if not self.eeprom_data:
            QMessageBox.information(self, "OpenJBD", "Read EEPROM from BMS first.")
            return
        path, _ = QFileDialog.getSaveFileName(
            self, "Export EEPROM JSON", "jbd-eeprom-backup.json", "JSON (*.json)"
        )
        if not path:
            return
        out = {r["key"]: r["value"] for r in self.eeprom_data["registers"] if r["value"] is not None}
        Path(path).write_text(json.dumps(out, indent=2), encoding="utf-8")
        self.status.showMessage(f"Exported EEPROM config to {path}")

    def on_import_json(self) -> None:
        if not self.eeprom_data:
            QMessageBox.information(self, "OpenJBD", "Read EEPROM from BMS first.")
            return
        path, _ = QFileDialog.getOpenFileName(self, "Import EEPROM JSON", "", "JSON (*.json)")
        if not path:
            return
        cfg = json.loads(Path(path).read_text(encoding="utf-8"))
        self.dirty_updates.update({k: float(v) for k, v in cfg.items() if isinstance(v, (int, float))})
        self.btn_write_eeprom.setEnabled(bool(self.dirty_updates))
        self.status.showMessage(f"Staged {len(self.dirty_updates)} values from {path}. Click Write to apply.")

    def _refresh_log(self) -> None:
        lines = [f"{item['dir']}  {item['hex']}" for item in self.bms.tx_rx_log[-80:]]
        self.log_box.setPlainText("\n".join(lines))


def _find_icon() -> Optional[Path]:
    base = Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent.parent))
    for candidate in (base / "assets" / "openjbd.png", base / "assets" / "openjbd.svg"):
        if candidate.exists():
            return candidate
    return None


def main() -> int:
    app = QApplication(sys.argv)
    app.setDesktopFileName("openjbd")
    icon_path = _find_icon()
    if icon_path is not None:
        app.setWindowIcon(QIcon(str(icon_path)))
    app.setStyleSheet(DARK_STYLESHEET)
    win = OpenJbdWindow()
    win.show()
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
