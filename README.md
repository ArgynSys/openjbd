[Русский](#русский) | [English](#english)

---

## Русский

В свежих версиях официального XiaoXiang Electric производитель спрятал большую часть настроек батареи. Остаётся либо искать старые моды по форумам (где иногда перепутаны адреса регистров EEPROM и можно случайно записать порог не туда), либо ставить рут и LSPosed-модуль ([xiaoxiang-params-unlocker](https://github.com/ArgynSys/xiaoxiang-params-unlocker)).

**OpenJBD** — открытая утилита (MIT) для JBD / XiaoXiang Smart BMS под **Android, Linux и Windows** на едином ядре Flutter, плюс терминальный клиент `openjbd-cli`. Без аккаунтов, облака, дилерских паролей и телеметрии.

| Overkill Solar | JK BMS | XiaoXiang 3.1 | XiaoXiang | Interface & About |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshots/overkill.png" width="170" /> | <img src="screenshots/jk_bms.png" width="170" /> | <img src="screenshots/xiaoxiang_classic.png" width="170" /> | <img src="screenshots/xiaoxiang_modern.png" width="170" /> | <img src="screenshots/interface_about.png" width="170" /> |

### Зачем и как это устроено (BMS наизнанку)

Внутри одно проверенное ядро протокола: все **56 регистров EEPROM**, формулы контрольных сумм CRC16, коэффициенты пересчёта и последовательность записи через Factory Mode (`56 78` → `0xFA` → `28 28`) сняты напрямую с разобранного официального приложения.

Снаружи можно в один клик выбрать интерфейс, к которому вы привыкли — **выбор запоминается автоматически** (вместе с языком):

- **Overkill Solar** — чистый чёрный OLED-экран, золотые акценты, 6 нижних вкладок, 5-полосный индикатор сигнала BLE, горизонтальные синие бары ячеек, 4 кнопки чтения/записи/бэкапа и встроенный калькулятор закона Ома (использованы шрифты и лист из APK Overkill Solar v2.0.4).
- **JK BMS** — тёмно-серые карточки `#222222`, двухконтурный круговой спидометр с пилюлями `V`/`A`, общий тумблер балансира и настройки в виде пилюль с кнопкой `OK`.
- **XiaoXiang 3.1 (Classic)** — выдвижное меню слева (`menu.xml`), оригинальные иконки и градиентный фон `main_board_bg.png` из `xiaoxiangBMS 3.1.1026`, перенесённый `GaugeView` с 60 делениями и 3 цветных круга.
- **XiaoXiang (Modern)** — светлая бирюзовая тема (`#00BCE4`) со списком категорий параметров и переходом внутрь каждого раздела.

На экране **UI / About** внутри любого скина собраны:
- переключение интерфейса и языка (**Русский / English / 简体中文**);
- короткое описание проекта и ссылка на репозиторий;
- экспорт и импорт конфига в JSON (буфер обмена или `~/openjbd_backup.json` на ПК);
- сервисные команды `0x0A`, ручная отправка сырых HEX-фреймов, живой лог `TX`/`RX` и таблица всех 56 регистров EEPROM.

### Кишки протокола

| Параметр | Значение |
|---|---|
| BLE GATT (основной) | Service `0000ff00-...`, Notify `0000ff01-...`, Write `0000ff02-...` |
| BLE GATT (запасной) | Service `0000ffe0-...`, Notify/Write `0000ffe1-...` |
| Формат фрейма | `0xDD [A5/5A] [CMD] [LEN] [DATA...] [CRC16_BE] 0x77` |
| Чтение телеметрии | `0xA5 0x03` (общие данные), `0xA5 0x04` (ячейки), `0xA5 0x05` (имя/HW) |
| Батчи чтения EEPROM (`0xA5 0xFA`) | `(0,4), (6,2), (8,8), (16,16), (34,6), (44,12), (106,8), (121,2)` |
| Запись в EEPROM | Вход `5A 00 56 78` → запись `5A FA [REG_HI REG_LO 01 VAL_HI VAL_LO]` → выход `5A 01 28 28` |

### Запуск и сборка

Готовые сборки (`OpenJBD-Linux.tar.gz`, `OpenJBD-Windows.zip`, `OpenJBD-Android.apk`) доступны в [Releases](https://github.com/ArgynSys/openjbd/releases) и собираются автоматически в [Actions](https://github.com/ArgynSys/openjbd/actions). На Android автообновления из GitHub удобно настроить через [Obtainium](https://github.com/ImranR98/Obtainium).

Из исходников:

```sh
# Linux (соберёт flutter_app/ при первом запуске и откроет окно)
./openjbd.sh

# Принудительная пересборка Flutter под Linux
./openjbd.sh --rebuild

# Ручная сборка под нужную платформу
cd flutter_app
flutter build linux --release
flutter build windows --release
flutter build apk --release
```

Терминальный клиент / TUI и JSON-вывод для скриптов:

```sh
./openjbd-cli tui
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli eeprom read --json
./openjbd-cli eeprom set cell_ovp_mv=4180 --yes --json
./openjbd-cli mosfet charge on --json
```

### Осторожно

Ошибочные пороги напряжения или тока в EEPROM могут повредить аккумулятор. Перед правкой сохраняйте резервную копию (`Export JSON` / `Save Config`) и меняйте только те значения, в которых уверены.

### Автор и происхождение

- **Автор:** ArgynSys — идея, разбор протокола, подбор дизайнов и проверка на живой 16S-батарее (`SP17S005P17S40A`, прошивка `3.8`).
- Выросло из [`ArgynSys/xiaoxiang-params-unlocker`](https://github.com/ArgynSys/xiaoxiang-params-unlocker).
- Реализация Flutter-клиента, перенос виджетов и CI выполнены совместно с ИИ-ассистентом.
- Лицензия: **MIT**.

---

## English

Newer official XiaoXiang Electric builds hid most battery settings from the UI. That usually pushes people toward old modded APKs from forums (some of which mix up EEPROM register addresses) or rooted Android with an LSPosed module ([xiaoxiang-params-unlocker](https://github.com/ArgynSys/xiaoxiang-params-unlocker)).

**OpenJBD** is an open-source (MIT) utility for JBD / XiaoXiang Smart BMS running on **Android, Linux, and Windows** from a single Flutter codebase, plus a terminal client (`openjbd-cli`). No accounts, cloud, dealer approval, or telemetry.

| Overkill Solar | JK BMS | XiaoXiang 3.1 | XiaoXiang | Interface & About |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshots/overkill.png" width="170" /> | <img src="screenshots/jk_bms.png" width="170" /> | <img src="screenshots/xiaoxiang_classic.png" width="170" /> | <img src="screenshots/xiaoxiang_modern.png" width="170" /> | <img src="screenshots/interface_about.png" width="170" /> |

### Inside-Out Architecture & 4 Switchable UIs

Under the hood is one audited JBD protocol core: all **56 EEPROM registers**, CRC16 formulas, scaling factors, and the Factory Mode write sequence (`56 78` → `0xFA` → `28 28`) were checked directly against the decompiled official app.

On top, you can switch between four different UI layouts in one tap — **your choice and language are saved automatically**:

- **Overkill Solar** — pure black OLED layout, gold accents, 6-tab bottom bar, 5-bar RSSI cards, horizontal blue cell bars, 4 top config buttons, and a working Ohm's Law calculator (using fonts and leaf artwork extracted from Overkill Solar v2.0.4).
- **JK BMS** — dark gray `#222222` metric cards, dual-ring circular gauge with `V`/`A` pills, master Balancer switch, and pill-style parameter rows with `OK` buttons.
- **XiaoXiang 3.1 (Classic)** — left navigation drawer (`menu.xml`), original icons and `main_board_bg.png` gradient from `xiaoxiangBMS 3.1.1026`, ported `GaugeView` with 60 radial ticks, and 3 staggered circles.
- **XiaoXiang (Modern)** — light cyan (`#00BCE4`) theme with drill-down parameter categories.

Every skin includes a **UI / About** hub with skin/language pickers (**English / Русский / 简体中文**), project info, JSON config Export/Import (clipboard or `~/openjbd_backup.json` on desktop), `0x0A` maintenance commands, a raw HEX console with live `TX`/`RX` log, and the full 56-register EEPROM map.

### Protocol Summary

| Item | Value |
|---|---|
| Primary GATT | Service `0000ff00-...`, Notify `0000ff01-...`, Write `0000ff02-...` |
| Fallback GATT | Service `0000ffe0-...`, Notify/Write `0000ffe1-...` |
| Frame format | `0xDD [A5/5A] [CMD] [LEN] [DATA...] [CRC16_BE] 0x77` |
| Telemetry | `0xA5 0x03` (basic info), `0xA5 0x04` (cells), `0xA5 0x05` (hardware/name) |
| EEPROM read batches (`0xA5 0xFA`) | `(0,4), (6,2), (8,8), (16,16), (34,6), (44,12), (106,8), (121,2)` |
| EEPROM write | Enter `5A 00 56 78` → write `5A FA [REG_HI REG_LO 01 VAL_HI VAL_LO]` → exit `5A 01 28 28` |

### Quick Start & Build

Prebuilt binaries (`OpenJBD-Linux.tar.gz`, `OpenJBD-Windows.zip`, `OpenJBD-Android.apk`) are available in [Releases](https://github.com/ArgynSys/openjbd/releases) and built automatically via [Actions](https://github.com/ArgynSys/openjbd/actions). On Android, you can track GitHub updates automatically with [Obtainium](https://github.com/ImranR98/Obtainium).

From source:

```sh
# Linux (builds flutter_app/ if needed and launches it)
./openjbd.sh

# Force rebuild
./openjbd.sh --rebuild

# Manual release builds
cd flutter_app
flutter build linux --release
flutter build windows --release
flutter build apk --release
```

CLI / TUI usage:

```sh
./openjbd-cli tui
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli eeprom read --json
./openjbd-cli eeprom set cell_ovp_mv=4180 --yes --json
./openjbd-cli mosfet charge on --json
```

### Warning

Wrong voltage or current limits in EEPROM can damage your battery. Always export a JSON backup before writing changes.

### Author & License

- **Author:** ArgynSys — project direction, protocol audit, UI choices, and live hardware testing on a 16S pack (`SP17S005P17S40A`, SW `3.8`).
- Origin: [`ArgynSys/xiaoxiang-params-unlocker`](https://github.com/ArgynSys/xiaoxiang-params-unlocker).
- Flutter app, widget ports, and CI workflows were co-authored with an AI coding assistant.
- License: **MIT**.
