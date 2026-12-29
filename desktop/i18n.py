"""Human-friendly i18n dictionary and parameter hints for OpenJBD (EN / RU / ZH)."""

from __future__ import annotations

LANGUAGES = {
    "en": "English",
    "ru": "Русский",
    "zh": "简体中文",
}

STRINGS: dict[str, dict[str, str]] = {
    "en": {
        "disconnected": "Disconnected",
        "connected": "Connected",
        "scan_ble": "Scan",
        "connect": "Connect",
        "disconnect": "Disconnect",
        "tab_dashboard": "Monitor",
        "tab_params": "BMS Settings",
        "tab_controls": "Service & Console",
        "pack_voltage": "Pack Voltage",
        "current_power": "Current / Power",
        "soc": "State of Charge",
        "cycles_date": "Cycles & Build Date",
        "mosfet_switches": "CHARGE / DISCHARGE",
        "temps_ntc": "Temperature Sensors",
        "protection_status": "Protection Status",
        "cell_voltages": "CELL VOLTAGES",
        "read_eeprom": "Read Settings",
        "write_eeprom": "Save to BMS",
        "export_json": "Export Backup",
        "import_json": "Import Backup",
        "bms_commands": "SERVICE ACTIONS",
        "clear_protection": "Clear Protections",
        "open_balance": "Start Balancing",
        "reset_capacity": "Reset Capacity",
        "reboot": "Reboot BMS",
        "sleep": "Put to Sleep",
        "raw_console": "RAW COMMAND CONSOLE (HEX)",
        "send_raw": "Send Hex",
        "ready_scan": "Ready. Click Scan to find your BMS.",
        "scanning": "Scanning for BLE devices (5s)...",
        "scan_first": "Scan and select a BMS device first.",
        "read_first": "Read settings from the BMS first.",
        "no_protections": "Normal (no active protections)",
        "col_reg": "Reg",
        "col_param": "Setting",
        "col_value": "Value",
        "col_unit": "Unit",
        "col_range": "Range",
        "sec_Protection": "Voltage Protections",
        "sec_Current": "Current Limits",
        "sec_Temperature": "Temperature",
        "sec_Balance": "Balancer",
        "sec_Capacity": "Capacity & SOC",
        "sec_System": "General",
        "sec_Flags": "Functions & Sensors",
        "ntc_note": (
            "Uncheck unused temperature sensors. An open/missing sensor reads -30 °C "
            "and triggers low-temp cutoff; a shorted sensor reads +150 °C and triggers overtemp cutoff."
        ),
        "confirm_write_title": "Save Settings to BMS",
        "confirm_write_body": "Write {count} changed setting(s) to BMS memory (EEPROM)?",
        "confirm_action_title": "Confirm Action",
        "confirm_action_body": "Send '{action}' command to the BMS?",
        "saved_ok": "Settings saved to BMS.",
    },
    "ru": {
        "disconnected": "Не подключено",
        "connected": "Подключено",
        "scan_ble": "Найти BMS",
        "connect": "Подключить",
        "disconnect": "Отключить",
        "tab_dashboard": "Монитор",
        "tab_params": "Настройки BMS",
        "tab_controls": "Сервис и консоль",
        "pack_voltage": "Напряжение батареи",
        "current_power": "Ток и мощность",
        "soc": "Заряд (SOC)",
        "cycles_date": "Циклы и дата выпуска",
        "mosfet_switches": "ЗАРЯД И РАЗРЯД (MOSFET)",
        "temps_ntc": "Датчики температуры",
        "protection_status": "Состояние защиты",
        "cell_voltages": "НАПРЯЖЕНИЕ ЯЧЕЕК",
        "read_eeprom": "Прочитать настройки",
        "write_eeprom": "Сохранить в BMS",
        "export_json": "Экспорт профиля",
        "import_json": "Импорт профиля",
        "bms_commands": "СЕРВИСНЫЕ ДЕЙСТВИЯ",
        "clear_protection": "Сбросить защиты",
        "open_balance": "Включить балансировку",
        "reset_capacity": "Сбросить счётчик ёмкости",
        "reboot": "Перезагрузить BMS",
        "sleep": "Перевести в сон",
        "raw_console": "РУЧНАЯ ОТПРАВКА КОМАНД (HEX)",
        "send_raw": "Отправить Hex",
        "ready_scan": "Готово. Нажмите «Найти BMS» для поиска по Bluetooth.",
        "scanning": "Поиск BMS по Bluetooth (5 сек)...",
        "scan_first": "Сначала найдите и выберите BMS в списке.",
        "read_first": "Сначала прочитайте текущие настройки из BMS.",
        "no_protections": "Всё в норме (защиты не сработали)",
        "col_reg": "Рег.",
        "col_param": "Настройка",
        "col_value": "Значение",
        "col_unit": "Ед.",
        "col_range": "Пределы",
        "sec_Protection": "Защита по напряжению",
        "sec_Current": "Защита по току",
        "sec_Temperature": "Температура",
        "sec_Balance": "Балансир",
        "sec_Capacity": "Ёмкость и шкала заряда",
        "sec_System": "Основные",
        "sec_Flags": "Функции и датчики",
        "ntc_note": (
            "Отключите неиспользуемые датчики температуры. Обрыв датчика показывает -30 °C "
            "и блокирует заряд; короткое замыкание даёт +150 °C и включает защиту от перегрева."
        ),
        "confirm_write_title": "Запись в память BMS",
        "confirm_write_body": "Записать изменённые настройки ({count} шт.) в память BMS (EEPROM)?",
        "confirm_action_title": "Подтверждение",
        "confirm_action_body": "Отправить команду «{action}» в BMS?",
        "saved_ok": "Настройки сохранены в BMS.",
    },
    "zh": {
        "disconnected": "未连接",
        "connected": "已连接",
        "scan_ble": "扫描",
        "connect": "连接",
        "disconnect": "断开",
        "tab_dashboard": "实时监控",
        "tab_params": "BMS 设置",
        "tab_controls": "维护与控制台",
        "pack_voltage": "总电压",
        "current_power": "电流与功率",
        "soc": "剩余电量 (SOC)",
        "cycles_date": "循环次数与生产日期",
        "mosfet_switches": "充放电开关 (MOSFET)",
        "temps_ntc": "温度传感器",
        "protection_status": "保护状态",
        "cell_voltages": "电芯电压",
        "read_eeprom": "读取设置",
        "write_eeprom": "保存到 BMS",
        "export_json": "导出备份",
        "import_json": "导入备份",
        "bms_commands": "维护操作",
        "clear_protection": "清除保护状态",
        "open_balance": "手动开启均衡",
        "reset_capacity": "重置容量计数",
        "reboot": "重启 BMS",
        "sleep": "进入休眠",
        "raw_console": "原始指令控制台 (HEX)",
        "send_raw": "发送 Hex",
        "ready_scan": "就绪，点击“扫描”查找 BMS 设备。",
        "scanning": "正在扫描蓝牙设备 (5秒)...",
        "scan_first": "请先扫描并选择一个 BMS 设备。",
        "read_first": "请先从 BMS 读取当前设置。",
        "no_protections": "正常（无保护触发）",
        "col_reg": "寄存器",
        "col_param": "设置项",
        "col_value": "数值",
        "col_unit": "单位",
        "col_range": "范围",
        "sec_Protection": "电压保护",
        "sec_Current": "电流保护",
        "sec_Temperature": "温度保护",
        "sec_Balance": "均衡设置",
        "sec_Capacity": "容量与电量曲线",
        "sec_System": "基本参数",
        "sec_Flags": "功能与温控探头",
        "ntc_note": (
            "请取消勾选未接的温控探头。探头开路会显示 -30 °C 并触发低温保护；"
            "探头短路会显示 +150 °C 并触发高温保护。"
        ),
        "confirm_write_title": "保存到 BMS",
        "confirm_write_body": "确定将 {count} 项修改写入 BMS 存储器 (EEPROM) 吗？",
        "confirm_action_title": "确认操作",
        "confirm_action_body": "确定向 BMS 发送“{action}”指令吗？",
        "saved_ok": "设置已保存到 BMS。",
    },
}

# (label, hint) per register key and language
REGISTER_TEXTS: dict[str, dict[str, tuple[str, str]]] = {
    "pack_ovp_v": {
        "en": ("Pack Overvoltage Cutoff", "Stops charging if total pack voltage reaches this limit."),
        "ru": ("Отключение при перезаряде сборки", "Останавливает заряд, когда общее напряжение батареи доходит до этого порога."),
        "zh": ("整组过压保护", "总电压达到该值时停止充电。"),
    },
    "pack_ovp_rel_v": {
        "en": ("Pack Overvoltage Recovery", "Resumes charging once pack voltage drops back to this value."),
        "ru": ("Возврат после перезаряда сборки", "Снова разрешает заряд, когда напряжение сборки опустится до этого уровня."),
        "zh": ("整组过压恢复", "总电压回落到此值时恢复充电。"),
    },
    "pack_uvp_v": {
        "en": ("Pack Undervoltage Cutoff", "Stops discharging if total pack voltage drops below this limit."),
        "ru": ("Отключение при разряде сборки", "Отключает нагрузку, если общее напряжение батареи падает ниже этого порога."),
        "zh": ("整组欠压保护", "总电压低于该值时停止放电。"),
    },
    "pack_uvp_rel_v": {
        "en": ("Pack Undervoltage Recovery", "Resumes discharging once pack voltage rises back to this value."),
        "ru": ("Возврат после разряда сборки", "Снова разрешает разряд, когда напряжение сборки поднимется до этого уровня."),
        "zh": ("整组欠压恢复", "总电压回升到此值时恢复放电。"),
    },
    "cell_ovp_mv": {
        "en": ("Cell Overvoltage Cutoff", "Stops charging as soon as any single cell reaches this voltage."),
        "ru": ("Порог перезаряда ячейки", "Останавливает заряд, как только любая из ячеек достигнет этого напряжения."),
        "zh": ("单体过压保护", "任意电芯电压达到该值时停止充电。"),
    },
    "cell_ovp_rel_mv": {
        "en": ("Cell Overvoltage Recovery", "Resumes charging when the highest cell drops to this voltage."),
        "ru": ("Возврат ячейки после перезаряда", "Снова разрешает заряд, когда напряжение самой заряженной ячейки снизится до этого уровня."),
        "zh": ("单体过压恢复", "最高电芯电压回落到此值时恢复充电。"),
    },
    "cell_uvp_mv": {
        "en": ("Cell Undervoltage Cutoff", "Stops discharging as soon as any single cell drops to this voltage."),
        "ru": ("Порог разряда ячейки", "Отключает нагрузку, как только любая ячейка просядет до этого напряжения."),
        "zh": ("单体欠压保护", "任意电芯电压低于该值时停止放电。"),
    },
    "cell_uvp_rel_mv": {
        "en": ("Cell Undervoltage Recovery", "Resumes discharging once all cells recover above this voltage."),
        "ru": ("Возврат ячейки после разряда", "Снова разрешает разряд, когда все ячейки поднимутся выше этого напряжения."),
        "zh": ("单体欠压恢复", "所有电芯电压回升到此值时恢复放电。"),
    },
    "cell_ovp2_mv": {
        "en": ("Level 2 Cell Overvoltage", "Backup hardware cutoff. Set higher than Cell Overvoltage Cutoff, or it will trip first."),
        "ru": ("Аварийный перезаряд ячейки (ур. 2)", "Резервный порог второго уровня. Ставьте выше обычного порога перезаряда ячейки, иначе сработает раньше."),
        "zh": ("二级单体过压保护", "二级备用保护，需高于一级单体过压阈值，否则会提前触发。"),
    },
    "cell_uvp2_mv": {
        "en": ("Level 2 Cell Undervoltage", "Backup hardware cutoff. Set lower than Cell Undervoltage Cutoff."),
        "ru": ("Аварийный разряд ячейки (ур. 2)", "Резервный порог второго уровня. Ставьте ниже обычного порога разряда ячейки."),
        "zh": ("二级单体欠压保护", "二级备用保护，需低于一级单体欠压阈值。"),
    },
    "pack_uvp_delay_s": {
        "en": ("Pack Undervoltage Delay", "How long pack voltage must stay below cutoff before tripping."),
        "ru": ("Задержка отключения при разряде сборки", "Сколько секунд напряжение должно держаться ниже порога перед отключением."),
        "zh": ("整组欠压延时", "总电压低于保护阈值后触发保护的延时。"),
    },
    "pack_ovp_delay_s": {
        "en": ("Pack Overvoltage Delay", "How long pack voltage must stay above cutoff before tripping."),
        "ru": ("Задержка отключения при перезаряде сборки", "Сколько секунд напряжение должно держаться выше порога перед отключением."),
        "zh": ("整组过压延时", "总电压高于保护阈值后触发保护的延时。"),
    },
    "cell_uvp_delay_s": {
        "en": ("Cell Undervoltage Delay", "Delay before cell undervoltage protection trips (avoids false trips on load spikes)."),
        "ru": ("Задержка защиты от разряда ячейки", "Пауза перед срабатыванием, чтобы не отключаться на коротких просадках под нагрузкой."),
        "zh": ("单体欠压延时", "避免短时大负载压降误触发的延时。"),
    },
    "cell_ovp_delay_s": {
        "en": ("Cell Overvoltage Delay", "Delay before cell overvoltage protection trips."),
        "ru": ("Задержка защиты от перезаряда ячейки", "Сколько секунд перенапряжение на ячейке должно держаться перед отключением заряда."),
        "zh": ("单体过压延时", "单体过压触发保护前的延时。"),
    },
    "chg_oc_a": {
        "en": ("Charge Overcurrent", "Maximum allowed charging current before the BMS cuts off charge."),
        "ru": ("Макс. ток заряда", "Если ток заряда превысит это значение, BMS отключит заряд."),
        "zh": ("充电过流保护", "充电电流超过该值时切断充电。"),
    },
    "chg_oc_delay_s": {
        "en": ("Charge Overcurrent Delay", "How long charge current can exceed the limit before tripping."),
        "ru": ("Задержка по току заряда", "Сколько секунд допустимо превышение тока заряда до отключения."),
        "zh": ("充电过流延时", "充电过流触发前的延时。"),
    },
    "chg_oc_rel_s": {
        "en": ("Charge Overcurrent Recovery", "Wait time before re-enabling charge after an overcurrent trip."),
        "ru": ("Пауза возврата после тока заряда", "Через сколько секунд BMS снова попробует включить заряд."),
        "zh": ("充电过流恢复时间", "过流保护后自动恢复充电的等待时间。"),
    },
    "dsg_oc_a": {
        "en": ("Discharge Overcurrent", "Maximum allowed discharge current (usually entered as a negative value on JBD)."),
        "ru": ("Макс. ток разряда", "Предельный ток нагрузки (в прошивках JBD обычно задаётся со знаком минус)."),
        "zh": ("放电过流保护", "允许的最大放电电流（JBD 协议中通常为负值）。"),
    },
    "dsg_oc_delay_s": {
        "en": ("Discharge Overcurrent Delay", "Delay before tripping on discharge overcurrent (helps ride through motor/inverter inrush)."),
        "ru": ("Задержка по току разряда", "Помогает пережить пусковые токи инвертора или мотора без ложного отключения."),
        "zh": ("放电过流延时", "有助于避开电机或逆变器启动浪涌电流。"),
    },
    "dsg_oc_rel_s": {
        "en": ("Discharge Overcurrent Recovery", "Wait time before re-enabling discharge after an overcurrent trip."),
        "ru": ("Пауза возврата после тока разряда", "Через сколько секунд BMS снова включит выход после перегрузки."),
        "zh": ("放电过流恢复时间", "放电过流保护后自动恢复的等待时间。"),
    },
    "chg_ot_c": {
        "en": ("Charge High-Temp Cutoff", "Stops charging if battery temperature rises above this limit."),
        "ru": ("Запрет заряда при перегреве", "Останавливает заряд, если батарея нагреется выше этой температуры."),
        "zh": ("充电高温保护", "温度高于该值时停止充电。"),
    },
    "chg_ot_rel_c": {
        "en": ("Charge High-Temp Recovery", "Resumes charging once temperature cools down to this value."),
        "ru": ("Возврат заряда после перегрева", "Возобновляет заряд, когда батарея остынет до этой температуры."),
        "zh": ("充电高温恢复", "温度降至此值时恢复充电。"),
    },
    "chg_ot_delay_s": {
        "en": ("Charge High-Temp Delay", "Delay before charge over-temperature protection trips."),
        "ru": ("Задержка защиты перегрева заряда", "Пауза в секундах перед срабатыванием защиты от перегрева при заряде."),
        "zh": ("充电高温延时", "充电高温保护触发延时。"),
    },
    "chg_lt_c": {
        "en": ("Charge Low-Temp Cutoff", "Blocks charging in freezing temps (critical for LiFePO4 below 0 °C)."),
        "ru": ("Запрет заряда на морозе", "Блокирует заряд при низкой температуре (для LiFePO4 критично ниже 0 °C)."),
        "zh": ("充电低温保护", "低温下禁止充电（磷酸铁锂通常设为 0 °C 以上）。"),
    },
    "chg_lt_rel_c": {
        "en": ("Charge Low-Temp Recovery", "Resumes charging once cells warm up to this temperature."),
        "ru": ("Возврат заряда после нагрева", "Снова разрешает заряд, когда батарея прогреется до этого уровня."),
        "zh": ("充电低温恢复", "温度回升到此值时恢复充电。"),
    },
    "chg_lt_delay_s": {
        "en": ("Charge Low-Temp Delay", "Delay before charge low-temperature protection trips."),
        "ru": ("Задержка защиты по морозу (заряд)", "Пауза в секундах перед блокировкой заряда на холоде."),
        "zh": ("充电低温延时", "充电低温保护触发延时。"),
    },
    "dsg_ot_c": {
        "en": ("Discharge High-Temp Cutoff", "Stops discharging if battery temperature rises above this limit."),
        "ru": ("Отключение разряда при перегреве", "Отключает нагрузку при нагреве батареи выше этой температуры."),
        "zh": ("放电高温保护", "温度高于该值时停止放电。"),
    },
    "dsg_ot_rel_c": {
        "en": ("Discharge High-Temp Recovery", "Resumes discharging once temperature cools down to this value."),
        "ru": ("Возврат разряда после перегрева", "Снова включает нагрузку после остывания до этой температуры."),
        "zh": ("放电高温恢复", "温度降至此值时恢复放电。"),
    },
    "dsg_ot_delay_s": {
        "en": ("Discharge High-Temp Delay", "Delay before discharge over-temperature protection trips."),
        "ru": ("Задержка защиты перегрева разряда", "Пауза перед отключением нагрузки при перегреве."),
        "zh": ("放电高温延时", "放电高温保护触发延时。"),
    },
    "dsg_lt_c": {
        "en": ("Discharge Low-Temp Cutoff", "Stops discharging if battery temperature drops below this limit."),
        "ru": ("Запрет разряда на морозе", "Отключает нагрузку, если температура упадёт ниже этого порога."),
        "zh": ("放电低温保护", "温度低于该值时停止放电。"),
    },
    "dsg_lt_rel_c": {
        "en": ("Discharge Low-Temp Recovery", "Resumes discharging once temperature warms up to this value."),
        "ru": ("Возврат разряда после нагрева", "Включает нагрузку обратно при прогреве до этой температуры."),
        "zh": ("放电低温恢复", "温度回升到此值时恢复放电。"),
    },
    "dsg_lt_delay_s": {
        "en": ("Discharge Low-Temp Delay", "Delay before discharge low-temperature protection trips."),
        "ru": ("Задержка защиты по морозу (разряд)", "Пауза перед отключением нагрузки на холоде."),
        "zh": ("放电低温延时", "放电低温保护触发延时。"),
    },
    "bal_start_mv": {
        "en": ("Start Balancing Above", "Minimum cell voltage required before balancing can turn on."),
        "ru": ("Начинать балансировку выше", "Минимальное напряжение ячейки, выше которого разрешена балансировка."),
        "zh": ("均衡开启电压", "电芯电压高于该值时才允许开启均衡。"),
    },
    "bal_delta_mv": {
        "en": ("Balance Window (Delta)", "Voltage difference between highest and lowest cell needed to start balancing."),
        "ru": ("Допуск разбаланса (дельта)", "Разница между самой заряженной и самой слабой ячейкой, при которой включается балансир."),
        "zh": ("均衡开启压差", "最高与最低电芯压差超过该值时开始均衡。"),
    },
    "design_cap_ah": {
        "en": ("Nominal Battery Capacity", "Rated capacity of your battery pack in Ah (used for SOC calculation)."),
        "ru": ("Номинальная ёмкость батареи", "Паспортная ёмкость сборки в А·ч (используется для расчёта процентов заряда)."),
        "zh": ("电池标称容量", "电池组的额定容量 (Ah)，用于计算电量百分比。"),
    },
    "cycle_cap_ah": {
        "en": ("Cycle Capacity", "Ah throughput that counts as one full charge/discharge cycle (usually ~80% of nominal)."),
        "ru": ("Ёмкость одного цикла", "Сколько А·ч должно пройти через батарею для засчитывания 1 цикла (обычно ~80% от номинала)."),
        "zh": ("循环容量", "累计充放电达到该容量即计为 1 次循环（通常约为标称容量的 80%）。"),
    },
    "full_chg_mv": {
        "en": ("Cell 100% Voltage", "Cell voltage corresponding to 100% SOC."),
        "ru": ("Напряжение 100% заряда ячейки", "Напряжение одной ячейки, при котором BMS считает заряд равным 100%."),
        "zh": ("满电单体电压 (100%)", "对应 100% 电量的单体电芯电压。"),
    },
    "eod_mv": {
        "en": ("Cell 0% (Empty) Voltage", "Cell voltage corresponding to 0% SOC (End of Discharge)."),
        "ru": ("Напряжение пустой ячейки (0%)", "Напряжение одной ячейки, соответствующее 0% остатка заряда."),
        "zh": ("放空单体电压 (0%)", "对应 0% 电量的单体电芯电压。"),
    },
    "cap_90_mv": {
        "en": ("90% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 90% SOC."),
        "ru": ("Напряжение ячейки при 90% заряда", "Опорное напряжение ячейки для калибровки отметки 90%."),
        "zh": ("90% 电量单体电压", "用于校准 90% 电量的电芯电压。"),
    },
    "cap_80_mv": {
        "en": ("80% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 80% SOC."),
        "ru": ("Напряжение ячейки при 80% заряда", "Опорное напряжение ячейки для калибровки отметки 80%."),
        "zh": ("80% 电量单体电压", "用于校准 80% 电量的电芯电压。"),
    },
    "cap_70_mv": {
        "en": ("70% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 70% SOC."),
        "ru": ("Напряжение ячейки при 70% заряда", "Опорное напряжение ячейки для калибровки отметки 70%."),
        "zh": ("70% 电量单体电压", "用于校准 70% 电量的电芯电压。"),
    },
    "cap_60_mv": {
        "en": ("60% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 60% SOC."),
        "ru": ("Напряжение ячейки при 60% заряда", "Опорное напряжение ячейки для калибровки отметки 60%."),
        "zh": ("60% 电量单体电压", "用于校准 60% 电量的电芯电压。"),
    },
    "cap_50_mv": {
        "en": ("50% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 50% SOC."),
        "ru": ("Напряжение ячейки при 50% заряда", "Опорное напряжение ячейки для калибровки отметки 50%."),
        "zh": ("50% 电量单体电压", "用于校准 50% 电量的电芯电压。"),
    },
    "cap_40_mv": {
        "en": ("40% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 40% SOC."),
        "ru": ("Напряжение ячейки при 40% заряда", "Опорное напряжение ячейки для калибровки отметки 40%."),
        "zh": ("40% 电量单体电压", "用于校准 40% 电量的电芯电压。"),
    },
    "cap_30_mv": {
        "en": ("30% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 30% SOC."),
        "ru": ("Напряжение ячейки при 30% заряда", "Опорное напряжение ячейки для калибровки отметки 30%."),
        "zh": ("30% 电量单体电压", "用于校准 30% 电量的电芯电压。"),
    },
    "cap_20_mv": {
        "en": ("20% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 20% SOC."),
        "ru": ("Напряжение ячейки при 20% заряда", "Опорное напряжение ячейки для калибровки отметки 20%."),
        "zh": ("20% 电量单体电压", "用于校准 20% 电量的电芯电压。"),
    },
    "cap_10_mv": {
        "en": ("10% SOC Cell Voltage", "Open-circuit cell voltage used to calibrate 10% SOC."),
        "ru": ("Напряжение ячейки при 10% заряда", "Опорное напряжение ячейки для калибровки отметки 10%."),
        "zh": ("10% 电量单体电压", "用于校准 10% 电量的电芯电压。"),
    },
    "cell_series": {
        "en": ("Series Cell Count", "Number of series cells (S) in your battery pack. Only change if hardware matches."),
        "ru": ("Количество ячеек (S)", "Число последовательно соединённых ячеек. Меняйте только при пересборке конфигурации."),
        "zh": ("串联电芯数", "电池组串联电芯数量，请勿随意更改。"),
    },
    "shunt_mohm": {
        "en": ("Shunt Resistance", "Current-sense shunt resistance on the BMS board. Affects current reading accuracy."),
        "ru": ("Сопротивление шунта", "Номинал измерительного шунта на плате. Влияет на точность показаний тока."),
        "zh": ("分流器阻值", "BMS 板上电流采样分流器的阻值，影响电流测量精度。"),
    },
    "idle_current_ma": {
        "en": ("Zero-Current Deadband", "Currents smaller than this are treated as 0 A (filters out tiny measurement noise)."),
        "ru": ("Порог обнуления тока покоя", "Ток ниже этого значения считается нулевым, чтобы убрать мелкий шум АЦП."),
        "zh": ("静态电流归零阈值", "低于此值的微小电流将显示为 0 A，用于过滤采样噪声。"),
    },
    "sleep_time_s": {
        "en": ("Idle Sleep Delay", "Seconds of zero current before the BMS enters low-power sleep mode."),
        "ru": ("Задержка ухода в сон", "Через сколько секунд простоя без тока BMS перейдёт в энергосбережение."),
        "zh": ("空闲休眠时间", "无电流状态下经过多少秒进入低功耗休眠。"),
    },
    "cap_interval_s": {
        "en": ("SOC Recalibration Interval", "Rest time before BMS recalibrates SOC from resting cell voltage."),
        "ru": ("Пауза авто-калибровки SOC", "Сколько секунд батарея должна отдыхать перед уточнением заряда по напряжению."),
        "zh": ("静置电量校准时间", "电池静置多长时间后根据电压重新校准电量。"),
    },
    "cycle_count": {
        "en": ("Cycle Count", "Recorded number of full charge/discharge cycles."),
        "ru": ("Счётчик циклов", "Количество полных циклов заряда-разряда в памяти BMS."),
        "zh": ("循环次数", "BMS 记录的完整充放电循环次数。"),
    },
    "serial_number": {
        "en": ("Serial Number", "Numeric device/pack identifier stored in BMS."),
        "ru": ("Серийный номер", "Числовой идентификатор батареи в памяти BMS."),
        "zh": ("序列号", "存储在 BMS 中的数字编号。"),
    },
    "function_config": {
        "en": ("Function Config Bitmask", "Raw 16-bit flags register (use the checkboxes on the Functions tab)."),
        "ru": ("Маска функций", "Сырой 16-битный регистр флагов (удобнее менять галочками во вкладке «Функции»)."),
        "zh": ("功能配置位掩码", "16 位功能开关寄存器（建议在“功能与探头”页勾选）。"),
    },
    "ntc_config": {
        "en": ("NTC Enable Bitmask", "Raw 16-bit temperature sensor mask (use the checkboxes on the Functions tab)."),
        "ru": ("Маска датчиков NTC", "Сырой регистр активных датчиков температуры (удобнее менять галочками)."),
        "zh": ("NTC 探头位掩码", "温控探头启用寄存器（建议在“功能与探头”页勾选）。"),
    },
}

FUNCTION_TEXTS: dict[str, dict[str, tuple[str, str]]] = {
    "switch_en": {
        "en": ("Hardware Switch", "Enables the external physical power switch header on the BMS."),
        "ru": ("Внешняя кнопка отключения", "Включает поддержку физической кнопки на разъёме платы BMS."),
        "zh": ("硬件开关", "启用 BMS 板上的外接物理开关接口。"),
    },
    "load_en": {
        "en": ("Load Detection", "Detects when a load is removed to recover from discharge protections."),
        "ru": ("Определение нагрузки", "Отслеживает снятие нагрузки для выхода из защиты по разряду."),
        "zh": ("负载检测", "检测负载是否移除以便从放电保护中恢复。"),
    },
    "balance_en": {
        "en": ("Balancer Enabled", "Master switch for cell voltage balancing."),
        "ru": ("Балансировка включена", "Главный выключатель балансировщика ячеек."),
        "zh": ("启用均衡", "电芯均衡功能总开关。"),
    },
    "chg_balance": {
        "en": ("Charge-Only Balance", "When checked, cells balance only while charging. Uncheck to balance anytime above start voltage."),
        "ru": ("Балансировать только при заряде", "Если включено — балансирует только во время зарядки. Если выключить — в любое время выше порога."),
        "zh": ("仅充电时均衡", "勾选后仅在充电时进行均衡；取消则在高于开启电压时随时均衡。"),
    },
    "led_en": {
        "en": ("LED Indicator", "Enables onboard or external LED status indicator."),
        "ru": ("Светодиодный индикатор", "Включает индикацию состояния на светодиодах."),
        "zh": ("LED 指示灯", "启用板载或外接 LED 状态指示灯。"),
    },
    "led_num_en": {
        "en": ("LED SOC Bar", "Shows battery charge level across multiple LEDs."),
        "ru": ("Шкала заряда на LED", "Отображает уровень заряда линейкой светодиодов."),
        "zh": ("LED 电量灯条", "通过多个 LED 显示剩余电量。"),
    },
    "fcc_en": {
        "en": ("Capacity Learning (FCC)", "Automatically updates full-charge capacity over full cycles."),
        "ru": ("Автообучение ёмкости (FCC)", "Уточняет реальную ёмкость батареи при полных циклах заряда-разряда."),
        "zh": ("容量自学习 (FCC)", "在完整充放电循环后自动更新满充容量。"),
    },
    "rtc_en": {
        "en": ("Real-Time Clock", "Enables internal RTC timestamps if supported by hardware."),
        "ru": ("Встроенные часы (RTC)", "Включает внутренние часы реального времени (если есть на плате)."),
        "zh": ("实时时钟 (RTC)", "启用板载实时时钟（需硬件支持）。"),
    },
    "shake_en": {
        "en": ("Wake on Motion", "Wakes the BMS from sleep when vibration/movement is detected."),
        "ru": ("Пробуждение от встряски", "Выводит BMS из сна при движении или вибрации."),
        "zh": ("震动唤醒", "检测到震动或移动时将 BMS 从休眠中唤醒。"),
    },
    "gps_en": {
        "en": ("GPS / Tracker Port", "Enables UART/GPS module support on compatible BMS boards."),
        "ru": ("Порт GPS / трекера", "Включает питание и обмен с модулем GPS (на совместимых платах)."),
        "zh": ("GPS 模块接口", "启用兼容主板上的 GPS/定位模块支持。"),
    },
    "beep_en": {
        "en": ("Buzzer Alarm", "Sounds the onboard buzzer when a protection triggers."),
        "ru": ("Звуковой сигнал (зуммер)", "Включает пищалку на плате при срабатывании защит."),
        "zh": ("蜂鸣器报警", "触发保护时启用板载蜂鸣器提示。"),
    },
}

PROTECTION_TEXTS: dict[str, dict[str, str]] = {
    "Cell Overvoltage": {"en": "Cell Overvoltage", "ru": "Перезаряд ячейки", "zh": "单体过压"},
    "Cell Undervoltage": {"en": "Cell Undervoltage", "ru": "Разряд ячейки", "zh": "单体欠压"},
    "Pack Overvoltage": {"en": "Pack Overvoltage", "ru": "Перезаряд сборки", "zh": "整组过压"},
    "Pack Undervoltage": {"en": "Pack Undervoltage", "ru": "Разряд сборки", "zh": "整组欠压"},
    "Charge Overtemp": {"en": "Charge Over-temp", "ru": "Перегрев при заряде", "zh": "充电高温"},
    "Charge Lowtemp": {"en": "Charge Low-temp", "ru": "Мороз (заряд запрещён)", "zh": "充电低温"},
    "Discharge Overtemp": {"en": "Discharge Over-temp", "ru": "Перегрев при разряде", "zh": "放电高温"},
    "Discharge Lowtemp": {"en": "Discharge Low-temp", "ru": "Мороз (разряд запрещён)", "zh": "放电低温"},
    "Charge Overcurrent": {"en": "Charge Overcurrent", "ru": "Превышен ток заряда", "zh": "充电过流"},
    "Discharge Overcurrent": {"en": "Discharge Overcurrent", "ru": "Превышен ток разряда", "zh": "放电过流"},
    "Short Circuit": {"en": "Short Circuit", "ru": "Короткое замыкание", "zh": "短路保护"},
    "IC Error": {"en": "Front-end IC Error", "ru": "Ошибка контроллера (IC)", "zh": "前端芯片异常"},
    "Software Lock MOS": {"en": "Software Lock (MOSFET)", "ru": "Программная блокировка ключей", "zh": "软件锁死开关"},
}


def tr(lang: str, key: str) -> str:
    return STRINGS.get(lang, STRINGS["en"]).get(key, STRINGS["en"].get(key, key))


def tr_reg(lang: str, key: str, fallback_label: str = "") -> tuple[str, str]:
    entry = REGISTER_TEXTS.get(key)
    if not entry:
        return (fallback_label or key, "")
    return entry.get(lang, entry.get("en", (fallback_label or key, "")))


def tr_func(lang: str, key: str, fallback_label: str = "") -> tuple[str, str]:
    entry = FUNCTION_TEXTS.get(key)
    if not entry:
        return (fallback_label or key, "")
    return entry.get(lang, entry.get("en", (fallback_label or key, "")))


def tr_prot(lang: str, name: str) -> str:
    entry = PROTECTION_TEXTS.get(name)
    if not entry:
        return name
    return entry.get(lang, entry.get("en", name))
