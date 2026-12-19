[Русский](#русский) | [English](#english)

# OpenJBD

## Русский

В новых версиях XiaoXiang Electric из Google Play производитель убрал большую часть настроек батареи из интерфейса, и приходится либо искать старые моды (где порой перепутаны регистры EEPROM), либо использовать рутованный Android с LSPosed-модулем ([xiaoxiang-params-unlocker](https://github.com/ArgynSys/xiaoxiang-params-unlocker)).

Я сделал **OpenJBD** — полностью открытую (MIT) утилиту для подключения к JBD / XiaoXiang Smart BMS напрямую с ноутбука (Linux / Windows), из терминала и с Android, без аккаунтов, облака, дилерских прав и телеметрии.

### Что умеет

- **Нативное десктопное приложение (Linux / Windows, Qt6):**
  - Живой дашборд: общее напряжение, ток, мощность, SOC, циклы, температуры NTC, активные защиты, управление ключами заряда/разряда (`CHG`/`DSG` MOSFET), график в реальном времени и все ячейки с подсветкой `MIN` / `MAX` / `BAL`.
  - Полный редактор **56 регистров EEPROM** (Protection, Current, Temperature, Balance, Capacity & SOC curve, System, Function & NTC 1..8) с безопасной записью через Factory Mode (`56 78` → `0xFA` → `28 28`) и экспортом/импортом JSON-бэкапов.
  - Переключение языка на лету: **English / Русский / 简体中文**.
  - Сервисные команды (`0x0A`) и консоль сырых hex-фреймов.
- **CLI и TUI для терминала и AI-агентов (`openjbd-cli`):**
  - Интерактивный терминальный дашборд (`tui`) и машиночитаемый `--json` для скриптов и агентов (`scan`, `status`, `eeprom read/get/set/export/import`, `mosfet`, `control`, `raw`).
- **Android-приложение (Kotlin + BLE GATT):**
  - Скан BLE (Android 12+), живая телеметрия, ячейки и переключение MOSFET.

### Скриншоты

| Мониторинг и ячейки (16S) | Консоль фреймов и чтение 56 регистров EEPROM |
|---|---|
| ![OpenJBD Dashboard](screenshots/dashboard.png) | ![OpenJBD Controls and Raw Console](screenshots/console.png) |

### Быстрый старт (Desktop)

```sh
./openjbd.sh
```

Либо скачайте готовые сборки (`OpenJBD-Linux`, `OpenJBD-Windows.exe`, `OpenJBD-Android-APK`) из последнего зелёного запуска во вкладке **Actions** (или из **Releases**).

### CLI / TUI и доступ для агентов

```sh
./openjbd-cli tui
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli eeprom read --json
./openjbd-cli eeprom set cell_ovp_mv=4180 --yes --json
./openjbd-cli mosfet charge on --json
```

### Откуда наработки и честное указание вклада

- **Происхождение:** проект вырос из [`ArgynSys/xiaoxiang-params-unlocker`](https://github.com/ArgynSys/xiaoxiang-params-unlocker). BLE GATT UUID (`0000ff00`/`ff01`/`ff02`, `0000ffe0`/`ffe1`), фрейминг `0xDD ... 0x77`, формулы контрольных сумм и адреса всех 56 регистров EEPROM сняты напрямую с разобранного официального приложения, чтобы исключить риск перепутанных регистров.
- **Авторство и проверка:** идея, постановка задачи и тестирование на реальной 16S-батарее (`SP17S005P17S40A`, SW `3.8`) — **ArgynSys**.
- **Участие ИИ:** разбор кода декомпилированного APK, реализация Qt6-клиента, CLI/TUI, Android-приложения, юнит-тестов и GitHub Actions CI выполнены в соавторстве с **Google Antigravity** (AI coding assistant).

### Осторожно

Неправильные пороги тока или напряжения в EEPROM могут вывести батарею из строя. Перед изменением параметров сделайте резервную копию (`Export JSON`) и меняйте только те значения, в которых уверены.

---

## English

In newer official **XiaoXiang Electric** releases on Google Play, most battery parameter sections are hidden from the UI, forcing users to either hunt for old modded APKs (some of which mix up EEPROM registers) or use a rooted Android device with an LSPosed module ([xiaoxiang-params-unlocker](https://github.com/ArgynSys/xiaoxiang-params-unlocker)).

I built **OpenJBD** — a 100% open-source (MIT) utility to connect to JBD / XiaoXiang Smart BMS directly from Linux, Windows, terminal, or Android, with no accounts, cloud, dealer approval, or telemetry.

### Features

- **Native Desktop App (Linux / Windows, Qt6):**
  - Live dashboard: pack voltage, current, power, SOC, cycles, NTC temperatures, active protections, `CHG`/`DSG` MOSFET switches, real-time sparkline chart, and per-cell bars with `MIN` / `MAX` / `BAL` highlights.
  - Full **56-register EEPROM editor** (Protection, Current, Temperature, Balance, Capacity & SOC curve, System, Function & NTC 1..8) with safe Factory Mode writes (`56 78` → `0xFA` → `28 28`) and JSON config Export / Import.
  - Instant language switcher: **English / Русский / 简体中文**.
  - Maintenance commands (`0x0A`) and raw hex frame console.
- **CLI & TUI for Terminal and AI Agents (`openjbd-cli`):**
  - Live curses terminal UI (`tui`) and structured `--json` commands (`scan`, `status`, `eeprom read/get/set/export/import`, `mosfet`, `control`, `raw`).
- **Native Android App (Kotlin + BLE GATT):**
  - BLE scan (Android 12+), live telemetry, cell voltages, and MOSFET toggles.

### Screenshots

| Live Dashboard & 16S Cells | Raw Frame Console & 56 EEPROM Registers |
|---|---|
| ![OpenJBD Dashboard](screenshots/dashboard.png) | ![OpenJBD Controls and Raw Console](screenshots/console.png) |

### Quick Start (Desktop)

```sh
./openjbd.sh
```

Prebuilt artifacts (`OpenJBD-Linux`, `OpenJBD-Windows.exe`, `OpenJBD-Android-APK`) are built automatically in **GitHub Actions**.

### CLI / TUI & Agent Usage

```sh
./openjbd-cli tui
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli eeprom read --json
./openjbd-cli eeprom set cell_ovp_mv=4180 --yes --json
./openjbd-cli mosfet charge on --json
```

### Background & Transparency

- **Origin:** This project grew out of [`ArgynSys/xiaoxiang-params-unlocker`](https://github.com/ArgynSys/xiaoxiang-params-unlocker). All BLE GATT UUIDs (`0000ff00`/`ff01`/`ff02`, `0000ffe0`/`ffe1`), `0xDD ... 0x77` framing, checksums, and all 56 EEPROM register addresses/scalings were extracted directly from the official app so every register is auditable.
- **Author & Hardware Testing:** **ArgynSys** — project direction and live hardware verification on a 16S pack (`SP17S005P17S40A`, SW `3.8`).
- **AI Assistance:** Protocol extraction, Qt6 desktop app, CLI/TUI, Android Kotlin app, unit tests, and CI workflows were co-authored with **Google Antigravity** (AI coding assistant).

### Be Careful

Wrong current or voltage limits in EEPROM can damage your battery. Always export a JSON backup before writing changes.

### License

MIT
