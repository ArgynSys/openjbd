# OpenJBD v2.0.1 — Public Announcement

## English

I built **OpenJBD** because newer official XiaoXiang Electric builds hid most battery settings behind `"No operation permission"`, and finding a clean local tool for both phone and laptop without vendor accounts or cloud access wasn't easy.

**OpenJBD** is an open-source (MIT) Bluetooth LE client for **JBD / XiaoXiang Smart BMS**, with a Flutter app for **Android, Linux, and Windows**, plus a scriptable **Python CLI/TUI** (`openjbd-cli`) on Linux.

What it currently does:
- live pack and individual cell telemetry over BLE (voltage, current, power, SOC, NTC temperatures, protection state);
- EEPROM configuration read/edit with local JSON backup export/import, a pre-write diff confirmation dialog, and automatic read-back after writing;
- live TX/RX HEX console and global search across all 56 documented JBD registers;
- four clean-room UI themes (`Solar Night`, `Graphite`, `Classic Blue`, `Modern Light`) in English, Russian, and Simplified Chinese;
- no accounts, no cloud, no analytics, and no Android `INTERNET` permission (Android 12+ requests only **Nearby devices**).

*Important note on themes:* `Graphite` is a visual preset only. OpenJBD implements the JBD / XiaoXiang protocol and does not support JK BMS hardware.

What has been tested on real hardware so far:
- **Android read-only BLE telemetry & UI:** `SP17S005P17S40A` (16S, SW `3.8`) on Google Pixel 7 (Android 17) and Xiaomi Redmi S2 (Android 13).
- **Linux `openjbd-cli` EEPROM read, backup, write + readback verification:**
  - `SP17S005P17S40A` (16S, SW `3.8`): `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `full_chg_mv`.
  - `SP17S005P17S50A` (17S, SW `4.1`): `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `chg_lt_c`, `chg_lt_rel_c`, `chg_ot_c`, `chg_ot_rel_c`, `dsg_ot_c`, `dsg_ot_rel_c`, `dsg_lt_c`, `dsg_lt_rel_c`, `chg_oc_a`.
- **Not yet validated in the documented HIL runs:** MOSFET switching (`0xFB`), `0x0A` service commands, other JBD board revisions/firmware versions, and live BLE on the desktop Flutter GUI.

If you have another JBD/XiaoXiang model or firmware version, read-only compatibility reports help a lot. Please do not experiment with protection thresholds on a production pack.

- **Release (`v2.0.1`):** https://github.com/ArgynSys/openjbd/releases/tag/v2.0.1
- **Source:** https://github.com/ArgynSys/openjbd
- **Hardware validation report:** https://github.com/ArgynSys/openjbd/blob/main/docs/HARDWARE-VALIDATION.md
- **Testing checklist:** https://github.com/ArgynSys/openjbd/blob/main/docs/COMMUNITY-TESTING.md

*(Android upgrade note: if you installed `v2.0.0`, uninstall it once before installing `v2.0.1`, because `v2.0.1` switched to the permanent release signing key.)*

---

## Русский

Сделал **OpenJBD**, потому что в свежих версиях официального XiaoXiang Electric часть настроек закрыта (`No operation permission`), а нормального локального инструмента сразу под телефон и ПК без облака и аккаунтов не хватало.

**OpenJBD** — открытый (MIT) Bluetooth LE-клиент для **JBD / XiaoXiang Smart BMS**: единое Flutter-приложение для **Android, Linux и Windows** плюс консольный **Python CLI/TUI** (`openjbd-cli`) для Linux.

Что уже работает:
- телеметрия батареи и ячеек по BLE (напряжение, ток, мощность, SOC, температуры NTC, защиты);
- чтение и правка EEPROM с локальным бэкапом/импортом JSON, подтверждением изменений (`было → стало`) и обратным чтением;
- живая HEX-консоль `TX`/`RX` и поиск по всем 56 задокументированным регистрам JBD;
- 4 темы оформления (`Solar Night`, `Graphite`, `Classic Blue`, `Modern Light`) на русском, английском и китайском;
- без облака, аккаунтов, аналитики и разрешения `INTERNET` на Android (на Android 12+ нужны только **Устройства поблизости**).

*Важно:* тема `Graphite` — только визуальный стиль. Протокол JK BMS не поддерживается.

Что реально проверено на железе:
- **Android (read-only BLE-телеметрия и интерфейс):** `SP17S005P17S40A` (16S, SW `3.8`) на Pixel 7 (Android 17) и Redmi S2 (Android 13).
- **Linux `openjbd-cli` (чтение, бэкап, запись EEPROM + readback-проверка):**
  - `SP17S005P17S40A` (16S, SW `3.8`): `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `full_chg_mv`;
  - `SP17S005P17S50A` (17S, SW `4.1`): `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `chg_lt_c`, `chg_lt_rel_c`, `chg_ot_c`, `chg_ot_rel_c`, `dsg_ot_c`, `dsg_ot_rel_c`, `dsg_lt_c`, `dsg_lt_rel_c`, `chg_oc_a`.
- **Пока не подтверждено в документированном HIL-прогоне:** переключение MOSFET (`0xFB`), сервисные команды `0x0A`, другие ревизии/прошивки JBD и живой BLE на десктопном GUI.

Буду рад отчётам о совместимости с другими моделями и прошивками JBD/XiaoXiang (в режиме чтения).

- **Релиз (`v2.0.1`):** https://github.com/ArgynSys/openjbd/releases/tag/v2.0.1
- **Репозиторий:** https://github.com/ArgynSys/openjbd
- **Отчёт о проверке на железе:** https://github.com/ArgynSys/openjbd/blob/main/docs/HARDWARE-VALIDATION.md
- **Чеклист для тестировщиков:** https://github.com/ArgynSys/openjbd/blob/main/docs/COMMUNITY-TESTING.md
