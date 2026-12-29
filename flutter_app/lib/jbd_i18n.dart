class JbdI18n {
  static const languages = <(String, String)>[
    ('ru', 'Русский'),
    ('en', 'English'),
    ('zh', '简体中文'),
  ];

  static const _ui = <String, Map<String, String>>{
    'en': {
      'scan': 'Scan',
      'connect': 'Connect',
      'disconnect': 'Disconnect',
      'connected': 'Connected',
      'disconnected': 'Disconnected',
      'tab_monitor': 'Monitor',
      'tab_settings': 'BMS Settings',
      'tab_service': 'Service & Console',
      'read_eeprom': 'Read Settings',
      'save_eeprom': 'Save to BMS',
      'no_prot': 'Normal (no active protections)',
      'temps': 'Temperature Sensors',
      'protections': 'Protection Status',
      'cells': 'Cell Voltages',
      'charge': 'Charge',
      'discharge': 'Discharge',
      'power': 'Power',
      'cycles': 'Cycles',
      'mfg': 'Mfg',
      'service_actions': 'Service Actions',
      'clear_protection': 'Clear Protections',
      'open_balance': 'Start Balancing',
      'reset_capacity': 'Reset Capacity',
      'reboot': 'Reboot BMS',
      'sleep': 'Put to Sleep',
      'raw_console': 'Raw Command Console (HEX)',
      'send_hex': 'Send Hex',
      'sec_Protection': 'Voltage Protections',
      'sec_Current': 'Current Limits',
      'sec_Temperature': 'Temperature',
      'sec_Balance': 'Balancer',
      'sec_Capacity': 'Capacity & SOC',
      'sec_System': 'General',
      'sec_Flags': 'Functions & Sensors',
      'ntc_note':
          'Uncheck unused temperature sensors. An open sensor reads -30 °C and blocks charging; a shorted sensor reads +150 °C and triggers overtemp cutoff.',
      'confirm_save': 'Save %d changed setting(s) to BMS EEPROM?',
      'saved_ok': 'Settings saved to BMS.',
      'tap_scan': 'Click Scan to find your JBD BMS.',
      'theme_xiaoxiang': 'XiaoXiang',
      'theme_overkill': 'Overkill Dark',
      'ui_and_about': 'UI Skin & About',
      'pick_ui_title': 'Interface Skin (saved automatically)',
      'pick_lang_title': 'Language',
      'inside_out_title': 'BMS Inside-Out: Protocol, Registers & Raw HEX',
      'inside_out_desc':
          'Frames: DD [A5 read / 5A write] [CMD] [LEN] [DATA] [CRC16] 77\n'
          'GATT UUID: ff00 / ff01 (notify) / ff02 (write) — alt ffe0/ffe1\n'
          'EEPROM writes enter Factory Mode (56 78), write 0xFA, then exit (28 28).',
      'about_title': 'About OpenJBD',
      'about_body':
          'Author: ArgynSys (github.com/ArgynSys/openjbd). Hardware-tested on a live 16S pack (SP17S005P17S40A, SW 3.8).\n\n'
          'Why I built this: newer official XiaoXiang builds hid most battery settings, and old modded APKs from forums sometimes mix up EEPROM register addresses. '
          'OpenJBD turns JBD BMS inside out — all 56 registers, scaling factors, and checksums were checked straight against the official app. '
          'One clean core with no cloud, accounts, or telemetry, and you can switch between the UI you already know in one tap: Overkill Solar, JK BMS, XiaoXiang 3.1 Classic, or modern XiaoXiang.',
      'export_backup': 'Export JSON',
      'import_backup': 'Import JSON',
    },
    'ru': {
      'scan': 'Найти BMS',
      'connect': 'Подключить',
      'disconnect': 'Отключить',
      'connected': 'Подключено',
      'disconnected': 'Не подключено',
      'tab_monitor': 'Монитор',
      'tab_settings': 'Настройки BMS',
      'tab_service': 'Сервис и консоль',
      'read_eeprom': 'Прочитать настройки',
      'save_eeprom': 'Сохранить в BMS',
      'no_prot': 'Всё в норме (защиты не сработали)',
      'temps': 'Датчики температуры',
      'protections': 'Состояние защиты',
      'cells': 'Напряжение ячеек',
      'charge': 'Заряд',
      'discharge': 'Разряд',
      'power': 'Мощность',
      'cycles': 'Циклы',
      'mfg': 'Дата',
      'service_actions': 'Сервисные действия',
      'clear_protection': 'Сбросить защиты',
      'open_balance': 'Включить балансировку',
      'reset_capacity': 'Сбросить счётчик ёмкости',
      'reboot': 'Перезагрузить BMS',
      'sleep': 'Перевести в сон',
      'raw_console': 'Ручная отправка команд (HEX)',
      'send_hex': 'Отправить Hex',
      'sec_Protection': 'Защита по напряжению',
      'sec_Current': 'Защита по току',
      'sec_Temperature': 'Температура',
      'sec_Balance': 'Балансир',
      'sec_Capacity': 'Ёмкость и SOC',
      'sec_System': 'Основные',
      'sec_Flags': 'Функции и датчики',
      'ntc_note':
          'Отключите неиспользуемые датчики температуры. Обрыв датчика показывает -30 °C и блокирует заряд; КЗ даёт +150 °C и включает защиту от перегрева.',
      'confirm_save': 'Записать изменённые настройки (%d шт.) в память BMS (EEPROM)?',
      'saved_ok': 'Настройки сохранены в BMS.',
      'tap_scan': 'Нажмите «Найти BMS» для поиска по Bluetooth.',
      'theme_xiaoxiang': 'XiaoXiang',
      'theme_overkill': 'Overkill Dark',
      'ui_and_about': 'Интерфейс и О проекте',
      'pick_ui_title': 'Выбор интерфейса (запоминается автоматически)',
      'pick_lang_title': 'Язык интерфейса и подсказок',
      'inside_out_title': 'BMS наизнанку: протокол, регистры и HEX',
      'inside_out_desc':
          'Фрейм: DD [A5 чтение / 5A запись] [CMD] [LEN] [DATA] [CRC16] 77\n'
          'GATT UUID: ff00 / ff01 (notify) / ff02 (write) — запасной ffe0/ffe1\n'
          'Запись в EEPROM: Factory Mode (56 78) → 0xFA → выход (28 28).',
      'about_title': 'О проекте OpenJBD',
      'about_body':
          'Автор: ArgynSys (github.com/ArgynSys/openjbd). Проверено на реальной сборке 16S (SP17S005P17S40A, прошивка 3.8).\n\n'
          'Зачем это сделано: в новых версиях официального приложения XiaoXiang большую часть настроек спрятали, а в старых модах с форумов иногда перепутаны адреса регистров EEPROM — можно случайно записать порог не туда. '
          'OpenJBD выворачивает JBD BMS наизнанку: все 56 регистров, коэффициенты пересчёта и формулы контрольных сумм сверены напрямую с кодом официального приложения. '
          'Внутри одно проверенное ядро без облаков, аккаунтов и телеметрии, а снаружи можно в один клик включить тот интерфейс, к которому вы привыкли — Overkill Solar, JK BMS, классический XiaoXiang 3.1 или новый XiaoXiang.',
      'export_backup': 'Экспорт JSON',
      'import_backup': 'Импорт JSON',
    },
    'zh': {
      'scan': '扫描',
      'connect': '连接',
      'disconnect': '断开',
      'connected': '已连接',
      'disconnected': '未连接',
      'tab_monitor': '实时监控',
      'tab_settings': 'BMS 设置',
      'tab_service': '维护与控制台',
      'read_eeprom': '读取设置',
      'save_eeprom': '保存到 BMS',
      'no_prot': '正常（无保护触发）',
      'temps': '温度传感器',
      'protections': '保护状态',
      'cells': '电芯电压',
      'charge': '充电',
      'discharge': '放电',
      'power': '功率',
      'cycles': '循环',
      'mfg': '日期',
      'service_actions': '维护操作',
      'clear_protection': '清除保护状态',
      'open_balance': '手动开启均衡',
      'reset_capacity': '重置容量计数',
      'reboot': '重启 BMS',
      'sleep': '进入休眠',
      'raw_console': '原始指令控制台 (HEX)',
      'send_hex': '发送 Hex',
      'sec_Protection': '电压保护',
      'sec_Current': '电流保护',
      'sec_Temperature': '温度保护',
      'sec_Balance': '均衡设置',
      'sec_Capacity': '容量与电量',
      'sec_System': '基本参数',
      'sec_Flags': '功能与温控探头',
      'ntc_note': '请取消勾选未接的温控探头。探头开路会显示 -30 °C 并禁止充电；短路会显示 +150 °C 并触发高温保护。',
      'confirm_save': '确定将 %d 项修改写入 BMS 存储器 (EEPROM) 吗？',
      'saved_ok': '设置已保存到 BMS。',
      'tap_scan': '点击“扫描”查找 BMS 设备。',
      'theme_xiaoxiang': 'XiaoXiang',
      'theme_overkill': 'Overkill Dark',
      'ui_and_about': '界面与关于',
      'pick_ui_title': '界面风格（自动保存）',
      'pick_lang_title': '语言',
      'inside_out_title': 'BMS 底层协议与寄存器',
      'inside_out_desc':
          '帧格式：DD [A5 读 / 5A 写] [CMD] [LEN] [DATA] [CRC16] 77\n'
          'GATT UUID：ff00 / ff01 (notify) / ff02 (write)，兼容 ffe0/ffe1\n'
          '写入 EEPROM：进入工厂模式 (56 78) → 0xFA → 退出 (28 28)。',
      'about_title': '关于 OpenJBD',
      'about_body':
          '作者：ArgynSys (github.com/ArgynSys/openjbd)。已在真实 16S 电池包 (SP17S005P17S40A，固件 3.8) 上验证。\n\n'
          '开发初衷：新版官方小象电动隐藏了大部分参数设置，而论坛旧改版有时会弄错 EEPROM 寄存器地址。'
          'OpenJBD 直接核对官方应用的全部 56 个寄存器、换算系数与校验公式。'
          '无云端、无账号、无遥测，可一键切换并记住你习惯的界面：Overkill Solar、JK BMS、经典小象 3.1 或新版小象。',
      'export_backup': '导出 JSON',
      'import_backup': '导入 JSON',
    },
  };

  static const _regTexts = <String, Map<String, (String, String)>>{
    'pack_ovp_v': {
      'en': ('Pack Overvoltage Cutoff', 'Stops charging if total pack voltage reaches this limit.'),
      'ru': ('Отключение при перезаряде сборки', 'Останавливает заряд, когда общее напряжение батареи доходит до этого порога.'),
      'zh': ('整组过压保护', '总电压达到该值时停止充电。'),
    },
    'pack_ovp_rel_v': {
      'en': ('Pack Overvoltage Recovery', 'Resumes charging once pack voltage drops back to this value.'),
      'ru': ('Возврат после перезаряда сборки', 'Снова разрешает заряд, когда напряжение сборки опустится до этого уровня.'),
      'zh': ('整组过压恢复', '总电压回落到此值时恢复充电。'),
    },
    'pack_uvp_v': {
      'en': ('Pack Undervoltage Cutoff', 'Stops discharging if total pack voltage drops below this limit.'),
      'ru': ('Отключение при разряде сборки', 'Отключает нагрузку, если общее напряжение батареи падает ниже этого порога.'),
      'zh': ('整组欠压保护', '总电压低于该值时停止放电。'),
    },
    'pack_uvp_rel_v': {
      'en': ('Pack Undervoltage Recovery', 'Resumes discharging once pack voltage rises back to this value.'),
      'ru': ('Возврат после разряда сборки', 'Снова разрешает разряд, когда напряжение сборки поднимется до этого уровня.'),
      'zh': ('整组欠压恢复', '总电压回升到此值时恢复放电。'),
    },
    'cell_ovp_mv': {
      'en': ('Cell Overvoltage Cutoff', 'Stops charging as soon as any single cell reaches this voltage.'),
      'ru': ('Порог перезаряда ячейки', 'Останавливает заряд, как только любая из ячеек достигнет этого напряжения.'),
      'zh': ('单体过压保护', '任意电芯电压达到该值时停止充电。'),
    },
    'cell_ovp_rel_mv': {
      'en': ('Cell Overvoltage Recovery', 'Resumes charging when the highest cell drops to this voltage.'),
      'ru': ('Возврат ячейки после перезаряда', 'Снова разрешает заряд, когда самая заряженная ячейка снизится до этого уровня.'),
      'zh': ('单体过压恢复', '最高电芯电压回落到此值时恢复充电。'),
    },
    'cell_uvp_mv': {
      'en': ('Cell Undervoltage Cutoff', 'Stops discharging as soon as any single cell drops to this voltage.'),
      'ru': ('Порог разряда ячейки', 'Отключает нагрузку, как только любая ячейка просядет до этого напряжения.'),
      'zh': ('单体欠压保护', '任意电芯电压低于该值时停止放电。'),
    },
    'cell_uvp_rel_mv': {
      'en': ('Cell Undervoltage Recovery', 'Resumes discharging once all cells recover above this voltage.'),
      'ru': ('Возврат ячейки после разряда', 'Снова разрешает разряд, когда все ячейки поднимутся выше этого напряжения.'),
      'zh': ('单体欠压恢复', '所有电芯电压回升到此值时恢复放电。'),
    },
    'cell_ovp2_mv': {
      'en': ('Level 2 Cell Overvoltage', 'Backup hardware cutoff. Set higher than Cell Overvoltage Cutoff.'),
      'ru': ('Аварийный перезаряд ячейки (ур. 2)', 'Резервный порог второго уровня. Ставьте выше обычного порога перезаряда.'),
      'zh': ('二级单体过压保护', '二级备用保护，需高于一级单体过压阈值。'),
    },
    'cell_uvp2_mv': {
      'en': ('Level 2 Cell Undervoltage', 'Backup hardware cutoff. Set lower than Cell Undervoltage Cutoff.'),
      'ru': ('Аварийный разряд ячейки (ур. 2)', 'Резервный порог второго уровня. Ставьте ниже обычного порога разряда.'),
      'zh': ('二级单体欠压保护', '二级备用保护，需低于一级单体欠压阈值。'),
    },
    'pack_uvp_delay_s': {
      'en': ('Pack Undervoltage Delay', 'Seconds pack voltage must stay below cutoff before tripping.'),
      'ru': ('Задержка отключения при разряде сборки', 'Сколько секунд напряжение держится ниже порога перед отключением.'),
      'zh': ('整组欠压延时', '触发整组欠压保护前的延时。'),
    },
    'pack_ovp_delay_s': {
      'en': ('Pack Overvoltage Delay', 'Seconds pack voltage must stay above cutoff before tripping.'),
      'ru': ('Задержка отключения при перезаряде сборки', 'Сколько секунд напряжение держится выше порога перед отключением.'),
      'zh': ('整组过压延时', '触发整组过压保护前的延时。'),
    },
    'cell_uvp_delay_s': {
      'en': ('Cell Undervoltage Delay', 'Avoids false trips on brief load spikes.'),
      'ru': ('Задержка защиты от разряда ячейки', 'Помогает не отключаться на коротких просадках под нагрузкой.'),
      'zh': ('单体欠压延时', '避免短时大负载压降误触发。'),
    },
    'cell_ovp_delay_s': {
      'en': ('Cell Overvoltage Delay', 'Delay before cell overvoltage protection trips.'),
      'ru': ('Задержка защиты от перезаряда ячейки', 'Пауза в секундах перед отключением заряда.'),
      'zh': ('单体过压延时', '触发单体过压保护前的延时。'),
    },
    'chg_oc_a': {
      'en': ('Charge Overcurrent', 'Maximum allowed charging current before cutoff.'),
      'ru': ('Макс. ток заряда', 'При превышении этого тока BMS отключит заряд.'),
      'zh': ('充电过流保护', '充电电流超过该值时切断充电。'),
    },
    'chg_oc_delay_s': {
      'en': ('Charge Overcurrent Delay', 'How long charge current can exceed the limit.'),
      'ru': ('Задержка по току заряда', 'Сколько секунд допустимо превышение тока заряда.'),
      'zh': ('充电过流延时', '充电过流触发前的延时。'),
    },
    'chg_oc_rel_s': {
      'en': ('Charge Overcurrent Recovery', 'Wait time before re-enabling charge.'),
      'ru': ('Пауза возврата после тока заряда', 'Через сколько секунд BMS снова попробует включить заряд.'),
      'zh': ('充电过流恢复时间', '过流保护后恢复充电的等待时间。'),
    },
    'dsg_oc_a': {
      'en': ('Discharge Overcurrent', 'Max discharge current (usually negative on JBD).'),
      'ru': ('Макс. ток разряда', 'Предельный ток нагрузки (в JBD обычно со знаком минус).'),
      'zh': ('放电过流保护', '允许的最大放电电流（通常为负值）。'),
    },
    'dsg_oc_delay_s': {
      'en': ('Discharge Overcurrent Delay', 'Helps ride through motor/inverter startup surges.'),
      'ru': ('Задержка по току разряда', 'Помогает пережить пусковые токи инвертора или мотора.'),
      'zh': ('放电过流延时', '有助于避开电机或逆变器启动浪涌。'),
    },
    'dsg_oc_rel_s': {
      'en': ('Discharge Overcurrent Recovery', 'Wait time before re-enabling discharge.'),
      'ru': ('Пауза возврата после тока разряда', 'Через сколько секунд BMS снова включит выход.'),
      'zh': ('放电过流恢复时间', '放电过流保护后恢复的等待时间。'),
    },
    'chg_ot_c': {
      'en': ('Charge High-Temp Cutoff', 'Stops charging above this temperature.'),
      'ru': ('Запрет заряда при перегреве', 'Останавливает заряд, если батарея нагреется выше этого порога.'),
      'zh': ('充电高温保护', '温度高于该值时停止充电。'),
    },
    'chg_ot_rel_c': {
      'en': ('Charge High-Temp Recovery', 'Resumes charging once cooled to this temperature.'),
      'ru': ('Возврат заряда после перегрева', 'Возобновляет заряд после остывания до этой температуры.'),
      'zh': ('充电高温恢复', '温度降至此值时恢复充电。'),
    },
    'chg_ot_delay_s': {
      'en': ('Charge High-Temp Delay', 'Delay before charge over-temp trips.'),
      'ru': ('Задержка перегрева при заряде', 'Пауза перед срабатыванием защиты от перегрева.'),
      'zh': ('充电高温延时', '充电高温保护延时。'),
    },
    'chg_lt_c': {
      'en': ('Charge Low-Temp Cutoff', 'Blocks charging in freezing temps (critical for LiFePO4 below 0 °C).'),
      'ru': ('Запрет заряда на морозе', 'Блокирует заряд на холоде (для LiFePO4 критично ниже 0 °C).'),
      'zh': ('充电低温保护', '低温下禁止充电（磷酸铁锂通常设为 0 °C 以上）。'),
    },
    'chg_lt_rel_c': {
      'en': ('Charge Low-Temp Recovery', 'Resumes charging once warmed up to this temperature.'),
      'ru': ('Возврат заряда после нагрева', 'Снова разрешает заряд после прогрева до этого уровня.'),
      'zh': ('充电低温恢复', '温度回升到此值时恢复充电。'),
    },
    'chg_lt_delay_s': {
      'en': ('Charge Low-Temp Delay', 'Delay before charge low-temp trips.'),
      'ru': ('Задержка по морозу (заряд)', 'Пауза перед блокировкой заряда на холоде.'),
      'zh': ('充电低温延时', '充电低温保护延时。'),
    },
    'dsg_ot_c': {
      'en': ('Discharge High-Temp Cutoff', 'Stops discharging above this temperature.'),
      'ru': ('Отключение разряда при перегреве', 'Отключает нагрузку при нагреве выше этого порога.'),
      'zh': ('放电高温保护', '温度高于该值时停止放电。'),
    },
    'dsg_ot_rel_c': {
      'en': ('Discharge High-Temp Recovery', 'Resumes discharging once cooled down.'),
      'ru': ('Возврат разряда после перегрева', 'Снова включает нагрузку после остывания.'),
      'zh': ('放电高温恢复', '温度降至此值时恢复放电。'),
    },
    'dsg_ot_delay_s': {
      'en': ('Discharge High-Temp Delay', 'Delay before discharge over-temp trips.'),
      'ru': ('Задержка перегрева при разряде', 'Пауза перед отключением нагрузки при перегреве.'),
      'zh': ('放电高温延时', '放电高温保护延时。'),
    },
    'dsg_lt_c': {
      'en': ('Discharge Low-Temp Cutoff', 'Stops discharging below this temperature.'),
      'ru': ('Запрет разряда на морозе', 'Отключает нагрузку, если температура упадёт ниже этого порога.'),
      'zh': ('放电低温保护', '温度低于该值时停止放电。'),
    },
    'dsg_lt_rel_c': {
      'en': ('Discharge Low-Temp Recovery', 'Resumes discharging once warmed up.'),
      'ru': ('Возврат разряда после нагрева', 'Включает нагрузку обратно при прогреве.'),
      'zh': ('放电低温恢复', '温度回升到此值时恢复放电。'),
    },
    'dsg_lt_delay_s': {
      'en': ('Discharge Low-Temp Delay', 'Delay before discharge low-temp trips.'),
      'ru': ('Задержка по морозу (разряд)', 'Пауза перед отключением нагрузки на холоде.'),
      'zh': ('放电低温延时', '放电低温保护延时。'),
    },
    'bal_start_mv': {
      'en': ('Start Balancing Above', 'Minimum cell voltage before balancing can run.'),
      'ru': ('Начинать балансировку выше', 'Минимальное напряжение ячейки, выше которого работает балансир.'),
      'zh': ('均衡开启电压', '电芯电压高于该值时允许均衡。'),
    },
    'bal_delta_mv': {
      'en': ('Balance Window (Delta)', 'Voltage difference between cells needed to trigger balancing.'),
      'ru': ('Допуск разбаланса (дельта)', 'Разница между ячейками, при которой включается балансир.'),
      'zh': ('均衡开启压差', '最高与最低电芯压差超过该值时开始均衡。'),
    },
    'design_cap_ah': {
      'en': ('Nominal Battery Capacity', 'Rated pack capacity in Ah (used for SOC %).'),
      'ru': ('Номинальная ёмкость батареи', 'Паспортная ёмкость сборки в А·ч (для расчёта процентов).'),
      'zh': ('电池标称容量', '电池组额定容量 (Ah)，用于计算电量。'),
    },
    'cycle_cap_ah': {
      'en': ('Cycle Capacity', 'Ah throughput counted as 1 cycle (usually ~80% of nominal).'),
      'ru': ('Ёмкость одного цикла', 'Сколько А·ч засчитывается как 1 цикл (обычно ~80% номинала).'),
      'zh': ('循环容量', '计为 1 次循环的充放电容量。'),
    },
    'full_chg_mv': {
      'en': ('Cell 100% Voltage', 'Cell voltage corresponding to 100% SOC.'),
      'ru': ('Напряжение 100% заряда ячейки', 'Напряжение ячейки, при котором BMS показывает 100%.'),
      'zh': ('满电单体电压 (100%)', '对应 100% 电量的单体电压。'),
    },
    'eod_mv': {
      'en': ('Cell 0% (Empty) Voltage', 'Cell voltage corresponding to 0% SOC.'),
      'ru': ('Напряжение пустой ячейки (0%)', 'Напряжение ячейки, соответствующее 0% остатка заряда.'),
      'zh': ('放空单体电压 (0%)', '对应 0% 电量的单体电压。'),
    },
    'cap_90_mv': {'en': ('90% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 90%', ''), 'zh': ('90% 电量电压', '')},
    'cap_80_mv': {'en': ('80% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 80%', ''), 'zh': ('80% 电量电压', '')},
    'cap_70_mv': {'en': ('70% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 70%', ''), 'zh': ('70% 电量电压', '')},
    'cap_60_mv': {'en': ('60% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 60%', ''), 'zh': ('60% 电量电压', '')},
    'cap_50_mv': {'en': ('50% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 50%', ''), 'zh': ('50% 电量电压', '')},
    'cap_40_mv': {'en': ('40% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 40%', ''), 'zh': ('40% 电量电压', '')},
    'cap_30_mv': {'en': ('30% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 30%', ''), 'zh': ('30% 电量电压', '')},
    'cap_20_mv': {'en': ('20% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 20%', ''), 'zh': ('20% 电量电压', '')},
    'cap_10_mv': {'en': ('10% SOC Cell Voltage', ''), 'ru': ('Напряжение ячейки при 10%', ''), 'zh': ('10% 电量电压', '')},
    'cell_series': {
      'en': ('Series Cell Count', 'Number of series cells (S). Only change if hardware matches.'),
      'ru': ('Количество ячеек (S)', 'Число последовательных ячеек. Меняйте только при пересборке.'),
      'zh': ('串联电芯数', '串联电芯数量，请勿随意更改。'),
    },
    'shunt_mohm': {
      'en': ('Shunt Resistance', 'Current-sense shunt resistance. Affects current accuracy.'),
      'ru': ('Сопротивление шунта', 'Номинал шунта на плате. Влияет на точность показаний тока.'),
      'zh': ('分流器阻值', '影响电流测量精度的采样电阻值。'),
    },
    'idle_current_ma': {
      'en': ('Zero-Current Deadband', 'Currents below this are treated as 0 A.'),
      'ru': ('Порог обнуления тока покоя', 'Ток ниже этого порога считается нулевым (убирает шум).'),
      'zh': ('静态电流归零阈值', '低于此值的微小电流将显示为 0 A。'),
    },
    'sleep_time_s': {
      'en': ('Idle Sleep Delay', 'Seconds of zero current before entering sleep mode.'),
      'ru': ('Задержка ухода в сон', 'Через сколько секунд простоя BMS перейдёт в режим сна.'),
      'zh': ('空闲休眠时间', '无电流状态下进入休眠的延时。'),
    },
    'cap_interval_s': {
      'en': ('SOC Recalibration Interval', 'Rest time before BMS recalibrates SOC from voltage.'),
      'ru': ('Пауза авто-калибровки SOC', 'Время покоя перед уточнением заряда по напряжению.'),
      'zh': ('静置电量校准时间', '静置后重新校准电量的间隔时间。'),
    },
    'cycle_count': {
      'en': ('Cycle Count', 'Recorded number of charge/discharge cycles.'),
      'ru': ('Счётчик циклов', 'Число циклов заряда-разряда в памяти BMS.'),
      'zh': ('循环次数', '记录的充放电循环次数。'),
    },
    'serial_number': {
      'en': ('Serial Number', 'Numeric device identifier stored in BMS.'),
      'ru': ('Серийный номер', 'Числовой идентификатор батареи в памяти BMS.'),
      'zh': ('序列号', '存储在 BMS 中的数字编号。'),
    },
  };

  static const _funcTexts = <String, Map<String, (String, String)>>{
    'switch_en': {
      'en': ('Hardware Switch', 'Enables the external physical power switch header.'),
      'ru': ('Внешняя кнопка отключения', 'Включает поддержку физической кнопки на плате BMS.'),
      'zh': ('硬件开关', '启用外接物理开关接口。'),
    },
    'load_en': {
      'en': ('Load Detection', 'Detects load removal to recover from discharge protections.'),
      'ru': ('Определение нагрузки', 'Отслеживает снятие нагрузки для выхода из защиты по разряду.'),
      'zh': ('负载检测', '检测负载移除以便从放电保护恢复。'),
    },
    'balance_en': {
      'en': ('Balancer Enabled', 'Master switch for cell voltage balancing.'),
      'ru': ('Балансировка включена', 'Главный выключатель балансировщика ячеек.'),
      'zh': ('启用均衡', '电芯均衡总开关。'),
    },
    'chg_balance': {
      'en': ('Charge-Only Balance', 'Balances only while charging when checked.'),
      'ru': ('Балансировать только при заряде', 'Если включено — балансирует только при зарядке.'),
      'zh': ('仅充电时均衡', '勾选后仅充电时均衡；取消则在高于开启电压时随时均衡。'),
    },
    'led_en': {
      'en': ('LED Indicator', 'Enables LED status indicator.'),
      'ru': ('Светодиодный индикатор', 'Включает индикацию состояния на светодиодах.'),
      'zh': ('LED 指示灯', '启用 LED 状态指示灯。'),
    },
    'led_num_en': {
      'en': ('LED SOC Bar', 'Shows battery charge level across multiple LEDs.'),
      'ru': ('Шкала заряда на LED', 'Показывает уровень заряда линейкой светодиодов.'),
      'zh': ('LED 电量灯条', '通过多个 LED 显示电量。'),
    },
    'fcc_en': {
      'en': ('Capacity Learning (FCC)', 'Updates full-charge capacity over full cycles.'),
      'ru': ('Автообучение ёмкости (FCC)', 'Уточняет реальную ёмкость при полных циклах.'),
      'zh': ('容量自学习 (FCC)', '在完整循环后自动更新满充容量。'),
    },
    'rtc_en': {
      'en': ('Real-Time Clock', 'Enables internal RTC if supported.'),
      'ru': ('Встроенные часы (RTC)', 'Включает внутренние часы (если есть на плате).'),
      'zh': ('实时时钟 (RTC)', '启用板载实时时钟。'),
    },
    'shake_en': {
      'en': ('Wake on Motion', 'Wakes BMS from sleep on movement/vibration.'),
      'ru': ('Пробуждение от встряски', 'Выводит BMS из сна при движении.'),
      'zh': ('震动唤醒', '检测到震动时唤醒 BMS。'),
    },
    'gps_en': {
      'en': ('GPS / Tracker Port', 'Enables UART/GPS module support.'),
      'ru': ('Порт GPS / трекера', 'Включает питание и обмен с модулем GPS.'),
      'zh': ('GPS 模块接口', '启用 GPS 模块支持。'),
    },
    'beep_en': {
      'en': ('Buzzer Alarm', 'Sounds onboard buzzer when a protection triggers.'),
      'ru': ('Звуковой сигнал (зуммер)', 'Включает пищалку на плате при срабатывании защит.'),
      'zh': ('蜂鸣器报警', '触发保护时启用蜂鸣器。'),
    },
  };

  static const _protTexts = <String, Map<String, String>>{
    'Cell Overvoltage': {'en': 'Cell Overvoltage', 'ru': 'Перезаряд ячейки', 'zh': '单体过压'},
    'Cell Undervoltage': {'en': 'Cell Undervoltage', 'ru': 'Разряд ячейки', 'zh': '单体欠压'},
    'Pack Overvoltage': {'en': 'Pack Overvoltage', 'ru': 'Перезаряд сборки', 'zh': '整组过压'},
    'Pack Undervoltage': {'en': 'Pack Undervoltage', 'ru': 'Разряд сборки', 'zh': '整组欠压'},
    'Charge Overtemp': {'en': 'Charge Over-temp', 'ru': 'Перегрев при заряде', 'zh': '充电高温'},
    'Charge Lowtemp': {'en': 'Charge Low-temp', 'ru': 'Мороз (заряд запрещён)', 'zh': '充电低温'},
    'Discharge Overtemp': {'en': 'Discharge Over-temp', 'ru': 'Перегрев при разряде', 'zh': '放电高温'},
    'Discharge Lowtemp': {'en': 'Discharge Low-temp', 'ru': 'Мороз (разряд запрещён)', 'zh': '放电低温'},
    'Charge Overcurrent': {'en': 'Charge Overcurrent', 'ru': 'Превышен ток заряда', 'zh': '充电过流'},
    'Discharge Overcurrent': {'en': 'Discharge Overcurrent', 'ru': 'Превышен ток разряда', 'zh': '放电过流'},
    'Short Circuit': {'en': 'Short Circuit', 'ru': 'Короткое замыкание', 'zh': '短路保护'},
    'IC Error': {'en': 'Front-end IC Error', 'ru': 'Ошибка контроллера (IC)', 'zh': '前端芯片异常'},
    'Software Lock MOS': {'en': 'Software Lock (MOSFET)', 'ru': 'Программная блокировка ключей', 'zh': '软件锁死开关'},
  };

  static String tr(String lang, String key) =>
      _ui[lang]?[key] ?? _ui['en']?[key] ?? key;

  static (String, String) trReg(String lang, String key) =>
      _regTexts[key]?[lang] ?? _regTexts[key]?['en'] ?? (key, '');

  static (String, String) trFunc(String lang, String key) =>
      _funcTexts[key]?[lang] ?? _funcTexts[key]?['en'] ?? (key, '');

  static String trProt(String lang, String name) =>
      _protTexts[name]?[lang] ?? _protTexts[name]?['en'] ?? name;
}
