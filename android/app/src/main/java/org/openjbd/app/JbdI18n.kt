package org.openjbd.app

import java.util.Locale

object JbdI18n {
    val LANGUAGES = listOf("ru" to "Русский", "en" to "English", "zh" to "简体中文")

    fun defaultLang(): String {
        val code = Locale.getDefault().language.lowercase()
        return when {
            code.startsWith("ru") -> "ru"
            code.startsWith("zh") -> "zh"
            else -> "en"
        }
    }

    private val UI: Map<String, Map<String, String>> = mapOf(
        "en" to mapOf(
            "scan" to "Scan",
            "connect" to "Connect",
            "refresh" to "Refresh",
            "tab_monitor" to "Monitor",
            "tab_settings" to "BMS Settings",
            "read_eeprom" to "Read Settings",
            "save_eeprom" to "Save to BMS",
            "tap_scan" to "Tap Scan to find your BMS.",
            "scanning" to "Scanning BLE (4s)...",
            "connecting" to "Connecting to %s...",
            "no_prot" to "Normal (no active protections)",
            "confirm_save_title" to "Save Settings to BMS",
            "confirm_save_body" to "Write %d changed setting(s) to BMS memory (EEPROM)?",
            "saved_ok" to "Settings saved to BMS.",
            "yes" to "Save",
            "cancel" to "Cancel",
            "sec_System" to "General",
            "sec_Protection" to "Voltage Protections",
            "sec_Current" to "Current Limits",
            "sec_Temperature" to "Temperature",
            "sec_Balance" to "Balancer",
            "sec_Capacity" to "Capacity & SOC",
            "sec_Flags" to "Functions & Sensors",
            "ntc_note" to "Uncheck unused temperature sensors. An open/missing sensor reads -30 °C and blocks charging; a shorted sensor reads +150 °C and triggers overtemp cutoff."
        ),
        "ru" to mapOf(
            "scan" to "Найти",
            "connect" to "Подкл.",
            "refresh" to "Обновить",
            "tab_monitor" to "Монитор",
            "tab_settings" to "Настройки BMS",
            "read_eeprom" to "Прочитать настройки",
            "save_eeprom" to "Сохранить в BMS",
            "tap_scan" to "Нажмите «Найти» для поиска BMS по Bluetooth.",
            "scanning" to "Поиск BMS по Bluetooth (4 сек)...",
            "connecting" to "Подключение к %s...",
            "no_prot" to "Всё в норме (защиты не сработали)",
            "confirm_save_title" to "Запись в память BMS",
            "confirm_save_body" to "Записать изменённые настройки (%d шт.) в память BMS (EEPROM)?",
            "saved_ok" to "Настройки сохранены в BMS.",
            "yes" to "Записать",
            "cancel" to "Отмена",
            "sec_System" to "Основные",
            "sec_Protection" to "Защита по напряжению",
            "sec_Current" to "Защита по току",
            "sec_Temperature" to "Температура",
            "sec_Balance" to "Балансир",
            "sec_Capacity" to "Ёмкость и SOC",
            "sec_Flags" to "Функции и датчики",
            "ntc_note" to "Отключите неиспользуемые датчики температуры. Обрыв датчика даёт -30 °C (блокирует заряд), короткое замыкание — +150 °C (защита от перегрева)."
        ),
        "zh" to mapOf(
            "scan" to "扫描",
            "connect" to "连接",
            "refresh" to "刷新",
            "tab_monitor" to "实时监控",
            "tab_settings" to "BMS 设置",
            "read_eeprom" to "读取设置",
            "save_eeprom" to "保存到 BMS",
            "tap_scan" to "点击“扫描”查找 BMS 设备。",
            "scanning" to "正在扫描蓝牙设备 (4秒)...",
            "connecting" to "正在连接 %s...",
            "no_prot" to "正常（无保护触发）",
            "confirm_save_title" to "保存到 BMS",
            "confirm_save_body" to "确定将 %d 项修改写入 BMS 存储器 (EEPROM) 吗？",
            "saved_ok" to "设置已保存到 BMS。",
            "yes" to "保存",
            "cancel" to "取消",
            "sec_System" to "基本参数",
            "sec_Protection" to "电压保护",
            "sec_Current" to "电流保护",
            "sec_Temperature" to "温度保护",
            "sec_Balance" to "均衡设置",
            "sec_Capacity" to "容量与电量曲线",
            "sec_Flags" to "功能与温控探头",
            "ntc_note" to "请取消勾选未接的温控探头。探头开路会显示 -30 °C 并禁止充电；短路会显示 +150 °C 并触发高温保护。"
        )
    )

    private val REG_TEXTS: Map<String, Map<String, Pair<String, String>>> = mapOf(
        "pack_ovp_v" to mapOf(
            "en" to ("Pack Overvoltage Cutoff" to "Stops charging if total pack voltage reaches this limit."),
            "ru" to ("Отключение при перезаряде сборки" to "Останавливает заряд, когда общее напряжение батареи доходит до этого порога."),
            "zh" to ("整组过压保护" to "总电压达到该值时停止充电。")
        ),
        "pack_ovp_rel_v" to mapOf(
            "en" to ("Pack Overvoltage Recovery" to "Resumes charging once pack voltage drops back to this value."),
            "ru" to ("Возврат после перезаряда сборки" to "Снова разрешает заряд, когда напряжение сборки опустится до этого уровня."),
            "zh" to ("整组过压恢复" to "总电压回落到此值时恢复充电。")
        ),
        "pack_uvp_v" to mapOf(
            "en" to ("Pack Undervoltage Cutoff" to "Stops discharging if total pack voltage drops below this limit."),
            "ru" to ("Отключение при разряде сборки" to "Отключает нагрузку, если общее напряжение батареи падает ниже этого порога."),
            "zh" to ("整组欠压保护" to "总电压低于该值时停止放电。")
        ),
        "pack_uvp_rel_v" to mapOf(
            "en" to ("Pack Undervoltage Recovery" to "Resumes discharging once pack voltage rises back to this value."),
            "ru" to ("Возврат после разряда сборки" to "Снова разрешает разряд, когда напряжение сборки поднимется до этого уровня."),
            "zh" to ("整组欠压恢复" to "总电压回升到此值时恢复放电。")
        ),
        "cell_ovp_mv" to mapOf(
            "en" to ("Cell Overvoltage Cutoff" to "Stops charging as soon as any single cell reaches this voltage."),
            "ru" to ("Порог перезаряда ячейки" to "Останавливает заряд, как только любая из ячеек достигнет этого напряжения."),
            "zh" to ("单体过压保护" to "任意电芯电压达到该值时停止充电。")
        ),
        "cell_ovp_rel_mv" to mapOf(
            "en" to ("Cell Overvoltage Recovery" to "Resumes charging when the highest cell drops to this voltage."),
            "ru" to ("Возврат ячейки после перезаряда" to "Снова разрешает заряд, когда самая заряженная ячейка снизится до этого уровня."),
            "zh" to ("单体过压恢复" to "最高电芯电压回落到此值时恢复充电。")
        ),
        "cell_uvp_mv" to mapOf(
            "en" to ("Cell Undervoltage Cutoff" to "Stops discharging as soon as any single cell drops to this voltage."),
            "ru" to ("Порог разряда ячейки" to "Отключает нагрузку, как только любая ячейка просядет до этого напряжения."),
            "zh" to ("单体欠压保护" to "任意电芯电压低于该值时停止放电。")
        ),
        "cell_uvp_rel_mv" to mapOf(
            "en" to ("Cell Undervoltage Recovery" to "Resumes discharging once all cells recover above this voltage."),
            "ru" to ("Возврат ячейки после разряда" to "Снова разрешает разряд, когда все ячейки поднимутся выше этого напряжения."),
            "zh" to ("单体欠压恢复" to "所有电芯电压回升到此值时恢复放电。")
        ),
        "cell_ovp2_mv" to mapOf(
            "en" to ("Level 2 Cell Overvoltage" to "Backup hardware cutoff. Set higher than Cell Overvoltage Cutoff, or it will trip first."),
            "ru" to ("Аварийный перезаряд ячейки (ур. 2)" to "Резервный порог второго уровня. Ставьте выше обычного порога перезаряда ячейки."),
            "zh" to ("二级单体过压保护" to "二级备用保护，需高于一级单体过压阈值。")
        ),
        "cell_uvp2_mv" to mapOf(
            "en" to ("Level 2 Cell Undervoltage" to "Backup hardware cutoff. Set lower than Cell Undervoltage Cutoff."),
            "ru" to ("Аварийный разряд ячейки (ур. 2)" to "Резервный порог второго уровня. Ставьте ниже обычного порога разряда ячейки."),
            "zh" to ("二级单体欠压保护" to "二级备用保护，需低于一级单体欠压阈值。")
        ),
        "pack_uvp_delay_s" to mapOf(
            "en" to ("Pack Undervoltage Delay" to "Seconds pack voltage must stay below cutoff before tripping."),
            "ru" to ("Задержка отключения при разряде сборки" to "Сколько секунд напряжение держится ниже порога перед отключением."),
            "zh" to ("整组欠压延时" to "触发整组欠压保护前的延时。")
        ),
        "pack_ovp_delay_s" to mapOf(
            "en" to ("Pack Overvoltage Delay" to "Seconds pack voltage must stay above cutoff before tripping."),
            "ru" to ("Задержка отключения при перезаряде сборки" to "Сколько секунд напряжение держится выше порога перед отключением."),
            "zh" to ("整组过压延时" to "触发整组过压保护前的延时。")
        ),
        "cell_uvp_delay_s" to mapOf(
            "en" to ("Cell Undervoltage Delay" to "Avoids false trips on brief load spikes."),
            "ru" to ("Задержка защиты от разряда ячейки" to "Помогает не отключаться на коротких просадках под нагрузкой."),
            "zh" to ("单体欠压延时" to "避免短时大负载压降误触发。")
        ),
        "cell_ovp_delay_s" to mapOf(
            "en" to ("Cell Overvoltage Delay" to "Delay before cell overvoltage protection trips."),
            "ru" to ("Задержка защиты от перезаряда ячейки" to "Пауза в секундах перед отключением заряда."),
            "zh" to ("单体过压延时" to "触发单体过压保护前的延时。")
        ),
        "chg_oc_a" to mapOf(
            "en" to ("Charge Overcurrent" to "Maximum allowed charging current before cutoff."),
            "ru" to ("Макс. ток заряда" to "При превышении этого тока BMS отключит заряд."),
            "zh" to ("充电过流保护" to "充电电流超过该值时切断充电。")
        ),
        "chg_oc_delay_s" to mapOf(
            "en" to ("Charge Overcurrent Delay" to "How long charge current can exceed the limit."),
            "ru" to ("Задержка по току заряда" to "Сколько секунд допустимо превышение тока заряда."),
            "zh" to ("充电过流延时" to "充电过流触发前的延时。")
        ),
        "chg_oc_rel_s" to mapOf(
            "en" to ("Charge Overcurrent Recovery" to "Wait time before re-enabling charge."),
            "ru" to ("Пауза возврата после тока заряда" to "Через сколько секунд BMS снова попробует включить заряд."),
            "zh" to ("充电过流恢复时间" to "过流保护后恢复充电的等待时间。")
        ),
        "dsg_oc_a" to mapOf(
            "en" to ("Discharge Overcurrent" to "Max discharge current (usually negative on JBD)."),
            "ru" to ("Макс. ток разряда" to "Предельный ток нагрузки (в JBD обычно со знаком минус)."),
            "zh" to ("放电过流保护" to "允许的最大放电电流（通常为负值）。")
        ),
        "dsg_oc_delay_s" to mapOf(
            "en" to ("Discharge Overcurrent Delay" to "Helps ride through motor/inverter startup surges."),
            "ru" to ("Задержка по току разряда" to "Помогает пережить пусковые токи инвертора или мотора."),
            "zh" to ("放电过流延时" to "有助于避开电机或逆变器启动浪涌。")
        ),
        "dsg_oc_rel_s" to mapOf(
            "en" to ("Discharge Overcurrent Recovery" to "Wait time before re-enabling discharge."),
            "ru" to ("Пауза возврата после тока разряда" to "Через сколько секунд BMS снова включит выход."),
            "zh" to ("放电过流恢复时间" to "放电过流保护后恢复的等待时间。")
        ),
        "chg_ot_c" to mapOf(
            "en" to ("Charge High-Temp Cutoff" to "Stops charging above this temperature."),
            "ru" to ("Запрет заряда при перегреве" to "Останавливает заряд, если батарея нагреется выше этого порога."),
            "zh" to ("充电高温保护" to "温度高于该值时停止充电。")
        ),
        "chg_ot_rel_c" to mapOf(
            "en" to ("Charge High-Temp Recovery" to "Resumes charging once cooled to this temperature."),
            "ru" to ("Возврат заряда после перегрева" to "Возобновляет заряд после остывания до этой температуры."),
            "zh" to ("充电高温恢复" to "温度降至此值时恢复充电。")
        ),
        "chg_ot_delay_s" to mapOf(
            "en" to ("Charge High-Temp Delay" to "Delay before charge over-temp trips."),
            "ru" to ("Задержка перегрева при заряде" to "Пауза перед срабатыванием защиты от перегрева."),
            "zh" to ("充电高温延时" to "充电高温保护延时。")
        ),
        "chg_lt_c" to mapOf(
            "en" to ("Charge Low-Temp Cutoff" to "Blocks charging in freezing temps (critical for LiFePO4 below 0 °C)."),
            "ru" to ("Запрет заряда на морозе" to "Блокирует заряд на холоде (для LiFePO4 критично ниже 0 °C)."),
            "zh" to ("充电低温保护" to "低温下禁止充电（磷酸铁锂通常设为 0 °C 以上）。")
        ),
        "chg_lt_rel_c" to mapOf(
            "en" to ("Charge Low-Temp Recovery" to "Resumes charging once warmed up to this temperature."),
            "ru" to ("Возврат заряда после нагрева" to "Снова разрешает заряд после прогрева до этого уровня."),
            "zh" to ("充电低温恢复" to "温度回升到此值时恢复充电。")
        ),
        "chg_lt_delay_s" to mapOf(
            "en" to ("Charge Low-Temp Delay" to "Delay before charge low-temp trips."),
            "ru" to ("Задержка по морозу (заряд)" to "Пауза перед блокировкой заряда на холоде."),
            "zh" to ("充电低温延时" to "充电低温保护延时。")
        ),
        "dsg_ot_c" to mapOf(
            "en" to ("Discharge High-Temp Cutoff" to "Stops discharging above this temperature."),
            "ru" to ("Отключение разряда при перегреве" to "Отключает нагрузку при нагреве выше этого порога."),
            "zh" to ("放电高温保护" to "温度高于该值时停止放电。")
        ),
        "dsg_ot_rel_c" to mapOf(
            "en" to ("Discharge High-Temp Recovery" to "Resumes discharging once cooled down."),
            "ru" to ("Возврат разряда после перегрева" to "Снова включает нагрузку после остывания."),
            "zh" to ("放电高温恢复" to "温度降至此值时恢复放电。")
        ),
        "dsg_ot_delay_s" to mapOf(
            "en" to ("Discharge High-Temp Delay" to "Delay before discharge over-temp trips."),
            "ru" to ("Задержка перегрева при разряде" to "Пауза перед отключением нагрузки при перегреве."),
            "zh" to ("放电高温延时" to "放电高温保护延时。")
        ),
        "dsg_lt_c" to mapOf(
            "en" to ("Discharge Low-Temp Cutoff" to "Stops discharging below this temperature."),
            "ru" to ("Запрет разряда на морозе" to "Отключает нагрузку, если температура упадёт ниже этого порога."),
            "zh" to ("放电低温保护" to "温度低于该值时停止放电。")
        ),
        "dsg_lt_rel_c" to mapOf(
            "en" to ("Discharge Low-Temp Recovery" to "Resumes discharging once warmed up."),
            "ru" to ("Возврат разряда после нагрева" to "Включает нагрузку обратно при прогреве."),
            "zh" to ("放电低温恢复" to "温度回升到此值时恢复放电。")
        ),
        "dsg_lt_delay_s" to mapOf(
            "en" to ("Discharge Low-Temp Delay" to "Delay before discharge low-temp trips."),
            "ru" to ("Задержка по морозу (разряд)" to "Пауза перед отключением нагрузки на холоде."),
            "zh" to ("放电低温延时" to "放电低温保护延时。")
        ),
        "bal_start_mv" to mapOf(
            "en" to ("Start Balancing Above" to "Minimum cell voltage before balancing can run."),
            "ru" to ("Начинать балансировку выше" to "Минимальное напряжение ячейки, выше которого работает балансир."),
            "zh" to ("均衡开启电压" to "电芯电压高于该值时允许均衡。")
        ),
        "bal_delta_mv" to mapOf(
            "en" to ("Balance Window (Delta)" to "Voltage difference between cells needed to trigger balancing."),
            "ru" to ("Допуск разбаланса (дельта)" to "Разница между ячейками, при которой включается балансир."),
            "zh" to ("均衡开启压差" to "最高与最低电芯压差超过该值时开始均衡。")
        ),
        "design_cap_ah" to mapOf(
            "en" to ("Nominal Battery Capacity" to "Rated pack capacity in Ah (used for SOC %)."),
            "ru" to ("Номинальная ёмкость батареи" to "Паспортная ёмкость сборки в А·ч (для расчёта процентов)."),
            "zh" to ("电池标称容量" to "电池组额定容量 (Ah)，用于计算电量。")
        ),
        "cycle_cap_ah" to mapOf(
            "en" to ("Cycle Capacity" to "Ah throughput counted as 1 cycle (usually ~80% of nominal)."),
            "ru" to ("Ёмкость одного цикла" to "Сколько А·ч засчитывается как 1 цикл (обычно ~80% номинала)."),
            "zh" to ("循环容量" to "计为 1 次循环的充放电容量。")
        ),
        "full_chg_mv" to mapOf(
            "en" to ("Cell 100% Voltage" to "Cell voltage corresponding to 100% SOC."),
            "ru" to ("Напряжение 100% заряда ячейки" to "Напряжение ячейки, при котором BMS показывает 100%."),
            "zh" to ("满电单体电压 (100%)" to "对应 100% 电量的单体电压。")
        ),
        "eod_mv" to mapOf(
            "en" to ("Cell 0% (Empty) Voltage" to "Cell voltage corresponding to 0% SOC."),
            "ru" to ("Напряжение пустой ячейки (0%)" to "Напряжение ячейки, соответствующее 0% остатка заряда."),
            "zh" to ("放空单体电压 (0%)" to "对应 0% 电量的单体电压。")
        ),
        "cap_90_mv" to mapOf("en" to ("90% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 90%" to ""), "zh" to ("90% 电量电压" to "")),
        "cap_80_mv" to mapOf("en" to ("80% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 80%" to ""), "zh" to ("80% 电量电压" to "")),
        "cap_70_mv" to mapOf("en" to ("70% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 70%" to ""), "zh" to ("70% 电量电压" to "")),
        "cap_60_mv" to mapOf("en" to ("60% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 60%" to ""), "zh" to ("60% 电量电压" to "")),
        "cap_50_mv" to mapOf("en" to ("50% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 50%" to ""), "zh" to ("50% 电量电压" to "")),
        "cap_40_mv" to mapOf("en" to ("40% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 40%" to ""), "zh" to ("40% 电量电压" to "")),
        "cap_30_mv" to mapOf("en" to ("30% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 30%" to ""), "zh" to ("30% 电量电压" to "")),
        "cap_20_mv" to mapOf("en" to ("20% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 20%" to ""), "zh" to ("20% 电量电压" to "")),
        "cap_10_mv" to mapOf("en" to ("10% SOC Cell Voltage" to ""), "ru" to ("Напряжение ячейки при 10%" to ""), "zh" to ("10% 电量电压" to "")),
        "cell_series" to mapOf(
            "en" to ("Series Cell Count" to "Number of series cells (S). Only change if hardware matches."),
            "ru" to ("Количество ячеек (S)" to "Число последовательных ячеек. Меняйте только при пересборке."),
            "zh" to ("串联电芯数" to "串联电芯数量，请勿随意更改。")
        ),
        "shunt_mohm" to mapOf(
            "en" to ("Shunt Resistance" to "Current-sense shunt resistance. Affects current accuracy."),
            "ru" to ("Сопротивление шунта" to "Номинал шунта на плате. Влияет на точность показаний тока."),
            "zh" to ("分流器阻值" to "影响电流测量精度的采样电阻值。")
        ),
        "idle_current_ma" to mapOf(
            "en" to ("Zero-Current Deadband" to "Currents below this are treated as 0 A."),
            "ru" to ("Порог обнуления тока покоя" to "Ток ниже этого порога считается нулевым (убирает шум)."),
            "zh" to ("静态电流归零阈值" to "低于此值的微小电流将显示为 0 A。")
        ),
        "sleep_time_s" to mapOf(
            "en" to ("Idle Sleep Delay" to "Seconds of zero current before entering sleep mode."),
            "ru" to ("Задержка ухода в сон" to "Через сколько секунд простоя BMS перейдёт в режим сна."),
            "zh" to ("空闲休眠时间" to "无电流状态下进入休眠的延时。")
        ),
        "cap_interval_s" to mapOf(
            "en" to ("SOC Recalibration Interval" to "Rest time before BMS recalibrates SOC from voltage."),
            "ru" to ("Пауза авто-калибровки SOC" to "Время покоя перед уточнением заряда по напряжению."),
            "zh" to ("静置电量校准时间" to "静置后重新校准电量的间隔时间。")
        ),
        "cycle_count" to mapOf(
            "en" to ("Cycle Count" to "Recorded number of charge/discharge cycles."),
            "ru" to ("Счётчик циклов" to "Число циклов заряда-разряда в памяти BMS."),
            "zh" to ("循环次数" to "记录的充放电循环次数。")
        ),
        "serial_number" to mapOf(
            "en" to ("Serial Number" to "Numeric device identifier stored in BMS."),
            "ru" to ("Серийный номер" to "Числовой идентификатор батареи в памяти BMS."),
            "zh" to ("序列号" to "存储在 BMS 中的数字编号。")
        )
    )

    private val FUNC_TEXTS: Map<String, Map<String, Pair<String, String>>> = mapOf(
        "switch_en" to mapOf(
            "en" to ("Hardware Switch" to "Enables the external physical power switch header."),
            "ru" to ("Внешняя кнопка отключения" to "Включает поддержку физической кнопки на плате BMS."),
            "zh" to ("硬件开关" to "启用外接物理开关接口。")
        ),
        "load_en" to mapOf(
            "en" to ("Load Detection" to "Detects load removal to recover from discharge protections."),
            "ru" to ("Определение нагрузки" to "Отслеживает снятие нагрузки для выхода из защиты по разряду."),
            "zh" to ("负载检测" to "检测负载移除以便从放电保护恢复。")
        ),
        "balance_en" to mapOf(
            "en" to ("Balancer Enabled" to "Master switch for cell voltage balancing."),
            "ru" to ("Балансировка включена" to "Главный выключатель балансировщика ячеек."),
            "zh" to ("启用均衡" to "电芯均衡总开关。")
        ),
        "chg_balance" to mapOf(
            "en" to ("Charge-Only Balance" to "When checked, balances only while charging. Uncheck to balance anytime above start voltage."),
            "ru" to ("Балансировать только при заряде" to "Если включено — балансирует только при зарядке. Иначе — в любое время выше порога."),
            "zh" to ("仅充电时均衡" to "勾选后仅充电时均衡；取消则在高于开启电压时随时均衡。")
        ),
        "led_en" to mapOf(
            "en" to ("LED Indicator" to "Enables LED status indicator."),
            "ru" to ("Светодиодный индикатор" to "Включает индикацию состояния на светодиодах."),
            "zh" to ("LED 指示灯" to "启用 LED 状态指示灯。")
        ),
        "led_num_en" to mapOf(
            "en" to ("LED SOC Bar" to "Shows battery charge level across multiple LEDs."),
            "ru" to ("Шкала заряда на LED" to "Показывает уровень заряда линейкой светодиодов."),
            "zh" to ("LED 电量灯条" to "通过多个 LED 显示电量。")
        ),
        "fcc_en" to mapOf(
            "en" to ("Capacity Learning (FCC)" to "Updates full-charge capacity over full cycles."),
            "ru" to ("Автообучение ёмкости (FCC)" to "Уточняет реальную ёмкость при полных циклах."),
            "zh" to ("容量自学习 (FCC)" to "在完整循环后自动更新满充容量。")
        ),
        "rtc_en" to mapOf(
            "en" to ("Real-Time Clock" to "Enables internal RTC if supported."),
            "ru" to ("Встроенные часы (RTC)" to "Включает внутренние часы (если есть на плате)."),
            "zh" to ("实时时钟 (RTC)" to "启用板载实时时钟。")
        ),
        "shake_en" to mapOf(
            "en" to ("Wake on Motion" to "Wakes BMS from sleep on movement/vibration."),
            "ru" to ("Пробуждение от встряски" to "Выводит BMS из сна при движении."),
            "zh" to ("震动唤醒" to "检测到震动时唤醒 BMS。")
        ),
        "gps_en" to mapOf(
            "en" to ("GPS / Tracker Port" to "Enables UART/GPS module support."),
            "ru" to ("Порт GPS / трекера" to "Включает питание и обмен с модулем GPS."),
            "zh" to ("GPS 模块接口" to "启用 GPS 模块支持。")
        ),
        "beep_en" to mapOf(
            "en" to ("Buzzer Alarm" to "Sounds onboard buzzer when a protection triggers."),
            "ru" to ("Звуковой сигнал (зуммер)" to "Включает пищалку на плате при срабатывании защит."),
            "zh" to ("蜂鸣器报警" to "触发保护时启用蜂鸣器。")
        )
    )

    private val PROT_TEXTS: Map<String, Map<String, String>> = mapOf(
        "Cell Overvoltage" to mapOf("en" to "Cell Overvoltage", "ru" to "Перезаряд ячейки", "zh" to "单体过压"),
        "Cell Undervoltage" to mapOf("en" to "Cell Undervoltage", "ru" to "Разряд ячейки", "zh" to "单体欠压"),
        "Pack Overvoltage" to mapOf("en" to "Pack Overvoltage", "ru" to "Перезаряд сборки", "zh" to "整组过压"),
        "Pack Undervoltage" to mapOf("en" to "Pack Undervoltage", "ru" to "Разряд сборки", "zh" to "整组欠压"),
        "Charge Overtemp" to mapOf("en" to "Charge Over-temp", "ru" to "Перегрев при заряде", "zh" to "充电高温"),
        "Charge Lowtemp" to mapOf("en" to "Charge Low-temp", "ru" to "Мороз (заряд запрещён)", "zh" to "充电低温"),
        "Discharge Overtemp" to mapOf("en" to "Discharge Over-temp", "ru" to "Перегрев при разряде", "zh" to "放电高温"),
        "Discharge Lowtemp" to mapOf("en" to "Discharge Low-temp", "ru" to "Мороз (разряд запрещён)", "zh" to "放电低温"),
        "Charge Overcurrent" to mapOf("en" to "Charge Overcurrent", "ru" to "Превышен ток заряда", "zh" to "充电过流"),
        "Discharge Overcurrent" to mapOf("en" to "Discharge Overcurrent", "ru" to "Превышен ток разряда", "zh" to "放电过流"),
        "Short Circuit" to mapOf("en" to "Short Circuit", "ru" to "Короткое замыкание", "zh" to "短路保护"),
        "IC Error" to mapOf("en" to "Front-end IC Error", "ru" to "Ошибка контроллера (IC)", "zh" to "前端芯片异常"),
        "Software Lock MOS" to mapOf("en" to "Software Lock (MOSFET)", "ru" to "Программная блокировка ключей", "zh" to "软件锁死开关")
    )

    fun tr(lang: String, key: String): String =
        UI[lang]?.get(key) ?: UI["en"]?.get(key) ?: key

    fun trReg(lang: String, key: String): Pair<String, String> =
        REG_TEXTS[key]?.get(lang) ?: REG_TEXTS[key]?.get("en") ?: (key to "")

    fun trFunc(lang: String, key: String): Pair<String, String> =
        FUNC_TEXTS[key]?.get(lang) ?: FUNC_TEXTS[key]?.get("en") ?: (key to "")

    fun trProt(lang: String, name: String): String =
        PROT_TEXTS[name]?.get(lang) ?: PROT_TEXTS[name]?.get("en") ?: name
}
