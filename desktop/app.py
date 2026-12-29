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

from i18n import LANGUAGES, tr, tr_func, tr_prot, tr_reg
from jbd_ble import JbdBleManager

DARK_STYLESHEET = """
QMainWindow, QWidget {
    background-color: #000000;
    color: #e0e0e0;
    font-family: "Segoe UI", "Inter", "Noto Sans", sans-serif;
    font-size: 13px;
}
QFrame#Card {
    background-color: #080808;
    border: 1px solid #3a3a3a;
    border-radius: 4px;
}
QLabel#CardTitle {
    color: #9e9e9e;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
}
QLabel#SectionBar {
    background-color: #2c2c2c;
    color: #b8b8b8;
    font-size: 12px;
    font-weight: 700;
    padding: 5px 10px;
}
QLabel#Metric {
    font-family: "JetBrains Mono", "Consolas", monospace;
    font-size: 24px;
    font-weight: 700;
    color: #ffffff;
}
QLabel#SubMetric {
    color: #8c8c8c;
    font-size: 12px;
}
QPushButton {
    background-color: #121212;
    color: #e0e0e0;
    border: 1px solid #3a3a3a;
    border-radius: 4px;
    padding: 6px 14px;
    font-weight: 600;
}
QPushButton:hover:enabled {
    border-color: #d4b800;
    color: #ffffff;
}
QPushButton:disabled {
    color: #555555;
    border-color: #222222;
}
QPushButton#Primary {
    background-color: #d4b800;
    border-color: #d4b800;
    color: #000000;
    font-weight: 700;
}
QPushButton#Primary:hover:enabled {
    background-color: #e6c900;
}
QPushButton#Danger {
    background-color: #1f0a0a;
    border-color: #cc0100;
    color: #ff5555;
}
QPushButton#Danger:hover:enabled {
    background-color: #361010;
}
QPushButton#MosOn {
    background-color: #0e2412;
    border-color: #478a41;
    color: #6fd966;
}
QPushButton#MosOff {
    background-color: #141414;
    border-color: #3a3a3a;
    color: #888888;
}
QComboBox, QLineEdit, QSpinBox, QDoubleSpinBox {
    background-color: #000000;
    border: 1px solid #3a3a3a;
    border-radius: 2px;
    padding: 4px 8px;
    color: #ffffff;
}
QComboBox:focus, QLineEdit:focus, QSpinBox:focus, QDoubleSpinBox:focus {
    border-color: #d4b800;
}
QTabWidget::pane {
    border: 1px solid #2c2c2c;
    background-color: #000000;
}
QTabBar::tab {
    background-color: #0a0a0a;
    color: #888888;
    padding: 8px 18px;
    border-top: 1px solid #222222;
    border-right: 1px solid #222222;
    font-weight: 600;
}
QTabBar::tab:selected {
    background-color: #000000;
    color: #ffffff;
    border-bottom: 2px solid #d4b800;
}
QProgressBar {
    background-color: #141414;
    border: 1px solid #3a3a3a;
    border-radius: 2px;
    text-align: center;
    height: 10px;
}
QProgressBar::chunk {
    background-color: #d4b800;
}
QPlainTextEdit {
    background-color: #050505;
    border: 1px solid #2c2c2c;
    color: #d4d4d4;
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

        painter.setPen(QColor("#8c8c8c"))
        painter.setFont(QFont("Segoe UI", 9, QFont.Weight.Bold))
        painter.drawText(pad_x, 18, "LIVE TELEMETRY (VOLTAGE / CURRENT)")

        if len(self.voltages) < 2:
            painter.setPen(QColor("#555555"))
            painter.drawText(pad_x, h // 2 + 6, "Waiting for live samples...")
            return

        self._draw_series(painter, list(self.voltages), w, h, pad_x, pad_y, QColor("#d4b800"))
        self._draw_series(painter, list(self.currents), w, h, pad_x, pad_y, QColor("#6fd966"))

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
        self.lbl_num.setStyleSheet("color:#8c8c8c; font-size:11px; font-weight:700;")
        self.lbl_tag = QLabel("")
        self.lbl_tag.setStyleSheet("color:#d4b800; font-size:10px; font-weight:700;")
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
            self.setStyleSheet("QFrame#Card { border: 1px solid #d4b800; }")
        elif is_max:
            self.setStyleSheet("QFrame#Card { border: 1px solid #6fd966; }")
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
        self._apply_lang()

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
        title = QLabel("OpenJBD")
        title.setStyleSheet("font-size:18px; font-weight:800; color:#d4b800;")
        self.lbl_conn = QLabel("Disconnected")
        self.lbl_conn.setStyleSheet(
            "padding:3px 10px; border-radius:3px; background:#141414; color:#888888; border:1px solid #3a3a3a; font-weight:600;"
        )
        self.lbl_hw = QLabel("")
        self.lbl_hw.setStyleSheet("color:#8c8c8c;")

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
        lay.setContentsMargins(8, 8, 8, 8)
        lay.setSpacing(6)

        # Overkill Solar Home hero strip: Charge | Center Box (SOC / V / Ah + Power) | Discharge
        hero = QWidget()
        hlay = QHBoxLayout(hero)
        hlay.setContentsMargins(8, 6, 8, 6)
        hlay.setSpacing(16)

        # Left: Charge
        chg_col = QVBoxLayout()
        chg_col.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.t_chg_lbl = QLabel("Charge  >>>")
        self.t_chg_lbl.setStyleSheet("color:#8c8c8c; font-size:13px; font-weight:600;")
        self.t_chg_lbl.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.btn_chg_mos = QPushButton("CHG: --")
        self.btn_chg_mos.setMinimumWidth(130)
        self.btn_chg_mos.clicked.connect(lambda: self.on_toggle_mos("charge"))
        self.m_current = QLabel("+0.00 A")
        self.m_current.setStyleSheet("font-family:monospace; font-size:16px; font-weight:700; color:#e0e0e0;")
        self.m_current.setAlignment(Qt.AlignmentFlag.AlignCenter)
        chg_col.addWidget(self.t_chg_lbl)
        chg_col.addWidget(self.btn_chg_mos)
        chg_col.addWidget(self.m_current)

        # Center: SOC / Voltage / Ah box + Power
        center_col = QVBoxLayout()
        center_col.setAlignment(Qt.AlignmentFlag.AlignCenter)
        center_box = QFrame()
        center_box.setStyleSheet("QFrame { background:#000000; border:1px solid #3a3a3a; border-radius:4px; }")
        cblay = QVBoxLayout(center_box)
        cblay.setContentsMargins(28, 10, 28, 10)
        cblay.setSpacing(2)
        self.m_soc = QLabel("-- %")
        self.m_soc.setStyleSheet("font-size:24px; font-weight:700; color:#ffffff; border:none;")
        self.m_soc.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.m_voltage = QLabel("-- V")
        self.m_voltage.setStyleSheet("font-family:monospace; font-size:22px; font-weight:700; color:#d4b800; border:none;")
        self.m_voltage.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.s_cap = QLabel("-- / -- Ah")
        self.s_cap.setStyleSheet("font-size:12px; color:#8c8c8c; border:none;")
        self.s_cap.setAlignment(Qt.AlignmentFlag.AlignCenter)
        cblay.addWidget(self.m_soc)
        cblay.addWidget(self.m_voltage)
        cblay.addWidget(self.s_cap)

        self.s_power = QLabel("Power: -- W")
        self.s_power.setStyleSheet("font-size:16px; font-weight:600; color:#b8b8b8; padding-top:4px;")
        self.s_power.setAlignment(Qt.AlignmentFlag.AlignCenter)
        center_col.addWidget(center_box)
        center_col.addWidget(self.s_power)

        # Right: Discharge & Cycles/Date
        dsg_col = QVBoxLayout()
        dsg_col.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.t_dsg_lbl = QLabel("<<<  Discharge")
        self.t_dsg_lbl.setStyleSheet("color:#8c8c8c; font-size:13px; font-weight:600;")
        self.t_dsg_lbl.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.btn_dsg_mos = QPushButton("DSG: --")
        self.btn_dsg_mos.setMinimumWidth(130)
        self.btn_dsg_mos.clicked.connect(lambda: self.on_toggle_mos("discharge"))
        self.m_cycles = QLabel("Cycles: --")
        self.m_cycles.setStyleSheet("font-size:12px; color:#8c8c8c;")
        self.m_cycles.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.s_date = QLabel("")
        self.s_date.setStyleSheet("font-size:11px; color:#666666;")
        self.s_date.setAlignment(Qt.AlignmentFlag.AlignCenter)
        dsg_col.addWidget(self.t_dsg_lbl)
        dsg_col.addWidget(self.btn_dsg_mos)
        dsg_col.addWidget(self.m_cycles)
        dsg_col.addWidget(self.s_date)

        hlay.addLayout(chg_col, 1)
        hlay.addLayout(center_col, 2)
        hlay.addLayout(dsg_col, 1)
        lay.addWidget(hero)

        # Section: Alarms / Protection Status
        self.t_prot = QLabel("Protection Status")
        self.t_prot.setObjectName("SectionBar")
        lay.addWidget(self.t_prot)
        self.m_prot = QLabel("--")
        self.m_prot.setStyleSheet("font-size:13px; font-weight:600; padding:4px 10px; color:#6fd966;")
        lay.addWidget(self.m_prot)

        # Section: Temperature
        self.t_temps = QLabel("Temperature")
        self.t_temps.setObjectName("SectionBar")
        lay.addWidget(self.t_temps)
        self.m_temps = QLabel("--")
        self.m_temps.setStyleSheet("font-size:14px; font-family:monospace; font-weight:700; padding:4px 10px; color:#e0e0e0;")
        lay.addWidget(self.m_temps)

        # Section: Cells
        self.t_cells_box = QLabel("Cells")
        self.t_cells_box.setObjectName("SectionBar")
        lay.addWidget(self.t_cells_box)

        scroll = QScrollArea()
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)
        self.cells_host = QWidget()
        self.cells_grid = QGridLayout(self.cells_host)
        self.cells_grid.setContentsMargins(4, 4, 4, 4)
        self.cells_grid.setSpacing(6)
        scroll.setWidget(self.cells_host)
        lay.addWidget(scroll, 1)

        self.chart = SparklineChart()
        self.chart.setMaximumHeight(110)
        lay.addWidget(self.chart)

        self.tabs.addTab(tab, "Monitor")

    def _build_params_tab(self) -> None:
        tab = QWidget()
        lay = QVBoxLayout(tab)
        lay.setContentsMargins(10, 10, 10, 10)
        lay.setSpacing(8)

        bar = QHBoxLayout()
        self.btn_read_eeprom = QPushButton("Read Settings")
        self.btn_read_eeprom.setObjectName("Primary")
        self.btn_read_eeprom.clicked.connect(self.on_read_eeprom)

        self.btn_write_eeprom = QPushButton("Save to BMS")
        self.btn_write_eeprom.setObjectName("Danger")
        self.btn_write_eeprom.setEnabled(False)
        self.btn_write_eeprom.clicked.connect(self.on_write_eeprom)

        self.btn_export = QPushButton("Export Backup")
        self.btn_export.clicked.connect(self.on_export_json)
        self.btn_import = QPushButton("Import Backup")
        self.btn_import.clicked.connect(self.on_import_json)

        bar.addWidget(self.btn_read_eeprom)
        bar.addWidget(self.btn_write_eeprom)
        bar.addStretch()
        bar.addWidget(self.btn_export)
        bar.addWidget(self.btn_import)
        lay.addLayout(bar)

        self.param_tabs = QTabWidget()
        lay.addWidget(self.param_tabs, 1)
        self.tabs.addTab(tab, "BMS Settings")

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
        self.tabs.setTabText(2, tr(L, "tab_controls").replace("&", "&&"))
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
        self.status.showMessage(tr(self.lang, "scanning"))
        self.bridge.submit("scan", self.bms.scan(timeout=5.0))

    def on_connect(self) -> None:
        dev = self.combo_dev.currentData()
        if not dev:
            QMessageBox.information(self, "OpenJBD", tr(self.lang, "scan_first"))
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
        summary = "\n".join(
            f"• {tr_reg(self.lang, k)[0]} = {v}" for k, v in self.dirty_updates.items()
        )
        ans = QMessageBox.question(
            self,
            tr(self.lang, "confirm_write_title"),
            tr(self.lang, "confirm_write_body").format(count=len(self.dirty_updates))
            + f"\n\n{summary}",
        )
        if ans != QMessageBox.StandardButton.Yes:
            return
        self._busy = True
        updates = dict(self.dirty_updates)
        self.bridge.submit("eeprom_write", self.bms.write_eeprom(updates))

    def on_control(self, action: str) -> None:
        if not self.bms.connected:
            return
        label = tr(self.lang, action)
        ans = QMessageBox.question(
            self,
            tr(self.lang, "confirm_action_title"),
            tr(self.lang, "confirm_action_body").format(action=label),
        )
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
            self.lbl_conn.setText(tr(self.lang, "disconnected"))
            self.lbl_conn.setStyleSheet(
                "padding:3px 10px; border-radius:3px; background:#141414; color:#888888; border:1px solid #3a3a3a; font-weight:600;"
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
            QMessageBox.information(self, "OpenJBD", tr(self.lang, "saved_ok"))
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
        self.lbl_conn.setText(tr(self.lang, "connected"))
        self.lbl_conn.setStyleSheet(
            "padding:3px 10px; border-radius:3px; background:#0e2412; color:#6fd966; border:1px solid #478a41; font-weight:600;"
        )
        self.lbl_hw.setText(f"{snap.get('hardware') or snap['name']} • SW {b['software_version']}")
        self.btn_disconnect.setEnabled(True)

        self.m_voltage.setText(f"{b['voltage_v']:.2f} V")
        self.t_cells_box.setText(
            f"{tr(self.lang, 'cell_voltages')}  ({b['cell_count']}S)  •  Δ {snap['cell_delta_mv']} mV  •  min {snap['cell_min_v']:.3f}V  •  max {snap['cell_max_v']:.3f}V"
        )
        self.m_current.setText(f"{b['current_a']:+.2f} A")
        self.s_power.setText(f"Power: {b['power_w']:+.1f} W")
        self.m_soc.setText(f"{b['rsoc_percent']} %")
        self.s_cap.setText(f"{b['remaining_ah']:.2f} / {b['nominal_ah']:.2f} Ah")
        self.m_cycles.setText(f"Cycles: {b['cycles']}")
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
            self.m_prot.setText(", ".join(tr_prot(self.lang, p) for p in b["protection_flags"]))
            self.m_prot.setStyleSheet("font-size:15px; font-weight:700; color:#ff5555;")
        else:
            self.m_prot.setText(tr(self.lang, "no_protections"))
            self.m_prot.setStyleSheet("font-size:15px; font-weight:700; color:#6fd966;")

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
            scroll = QScrollArea()
            scroll.setWidgetResizable(True)
            scroll.setFrameShape(QFrame.Shape.NoFrame)
            host = QWidget()
            vlay = QVBoxLayout(host)
            vlay.setContentsMargins(0, 4, 0, 8)
            vlay.setSpacing(0)

            sec_bar = QLabel(tr(self.lang, f"sec_{section}"))
            sec_bar.setObjectName("SectionBar")
            vlay.addWidget(sec_bar)

            for r in regs:
                reg_label, reg_hint = tr_reg(self.lang, r["key"], r["label"])
                row = QWidget()
                row.setStyleSheet("border-bottom: 1px solid #161616;")
                rlay = QHBoxLayout(row)
                rlay.setContentsMargins(12, 4, 12, 4)
                rlay.setSpacing(8)

                lbl_name = QLabel(reg_label)
                lbl_name.setStyleSheet("font-size:13px; color:#b8b8b8; border:none;")
                if reg_hint:
                    lbl_name.setToolTip(reg_hint)
                rlay.addWidget(lbl_name, 1)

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
                    spin.setButtonSymbols(QSpinBox.ButtonSymbols.NoButtons)
                    spin.setFixedWidth(100)
                    if reg_hint:
                        spin.setToolTip(reg_hint)

                    orig = r["value"]
                    key = r["key"]

                    def on_changed(val: float, k: str = key, o: Any = orig, w: Any = spin) -> None:
                        if float(val) != float(o):
                            self.dirty_updates[k] = float(val)
                            w.setStyleSheet("border: 1px solid #d4b800; color:#ffd700;")
                        else:
                            self.dirty_updates.pop(k, None)
                            w.setStyleSheet("")
                        self.btn_write_eeprom.setEnabled(bool(self.dirty_updates))

                    spin.valueChanged.connect(on_changed)
                    rlay.addWidget(spin)

                unit_txt = r["unit"] or ""
                meta_lbl = QLabel(unit_txt)
                meta_lbl.setStyleSheet("font-size:12px; color:#888888; min-width:36px; border:none;")
                rlay.addWidget(meta_lbl)
                vlay.addWidget(row)

            vlay.addStretch()
            scroll.setWidget(host)
            self.param_tabs.addTab(scroll, tr(self.lang, f"sec_{section}"))

        flags_page = QWidget()
        fl = QVBoxLayout(flags_page)
        fl.setContentsMargins(0, 4, 0, 8)
        func_bar = QLabel(tr(self.lang, "sec_Flags"))
        func_bar.setObjectName("SectionBar")
        fl.addWidget(func_bar)

        grid = QGridLayout()
        grid.setContentsMargins(12, 8, 12, 8)
        func_reg = next((r for r in data["registers"] if r["key"] == "function_config"), None)
        ntc_reg = next((r for r in data["registers"] if r["key"] == "ntc_config"), None)
        self._func_mask = int(func_reg["raw"] or 0) if func_reg else 0
        self._ntc_mask = int(ntc_reg["raw"] or 0) if ntc_reg else 0

        all_toggles = [("func", f) for f in data["function_flags"]] + [
            ("ntc", n) for n in data["ntc_flags"]
        ]
        for idx, (kind, item) in enumerate(all_toggles):
            if kind == "func":
                cb_label, cb_hint = tr_func(self.lang, item["key"], item["label"])
            else:
                cb_label, cb_hint = item["label"], tr(self.lang, "ntc_note")
            cb = QCheckBox(cb_label)
            if cb_hint:
                cb.setToolTip(cb_hint)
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
        ntc_info = QLabel(tr(self.lang, "ntc_note"))
        ntc_info.setWordWrap(True)
        ntc_info.setStyleSheet("color: #888888; font-size: 12px; padding: 8px 12px;")
        fl.addWidget(ntc_info)
        fl.addStretch()
        self.param_tabs.addTab(flags_page, tr(self.lang, "sec_Flags"))

    def on_export_json(self) -> None:
        if not self.eeprom_data:
            QMessageBox.information(self, "OpenJBD", tr(self.lang, "read_first"))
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
