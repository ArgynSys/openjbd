# OpenJBD

Open-source JBD BMS software for monitoring and configuring JBD / XiaoXiang Smart BMS over Bluetooth LE. OpenJBD includes a Flutter client for Android, Linux, and Windows, plus a Python CLI/TUI for terminal workflows.

[![Latest release](https://img.shields.io/github/v/release/ArgynSys/openjbd?display_name=tag)](https://github.com/ArgynSys/openjbd/releases/latest)
[![MIT license](https://img.shields.io/github/license/ArgynSys/openjbd)](LICENSE)
[![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20Linux%20%7C%20Windows-3978C5)](#supported-platforms)
[![CI](https://github.com/ArgynSys/openjbd/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/ArgynSys/openjbd/actions/workflows/build.yml)
[![Boosty](https://img.shields.io/badge/Support-Boosty-F15F2C?logo=boosty&logoColor=white)](https://boosty.to/argynsys/donate)

[English](#english) | [Русский](#русский)

**Download OpenJBD v2.0.1:** [Android APK](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Android.apk) · [Linux](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Linux.tar.gz) · [Windows](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Windows.zip)

> **Graphite** is a visual preset only; OpenJBD does not support JK BMS hardware or protocol.

## Screenshots

<p align="center">
  <img src="screenshots/solar_night.png" width="24%" alt="Solar Night preset" />
  <img src="screenshots/graphite.png" width="24%" alt="Graphite preset" />
  <img src="screenshots/classic_blue.png" width="24%" alt="Classic Blue preset" />
  <img src="screenshots/modern_light.png" width="24%" alt="Modern Light preset" />
</p>

<p align="center">
  <a href="screenshots/openjbd-linux.png"><img src="screenshots/openjbd-linux.png" width="75%" alt="OpenJBD running on Linux, showing its disconnected JBD BMS monitor" /></a>
</p>

Live Android captures above were taken on Google Pixel 7 (Android 17, 16S `SP17S005P17S40A`, read-only telemetry). Desktop capture shows OpenJBD running on Linux without a BMS connected.

## English

OpenJBD is a Bluetooth LE client and LiFePO4 battery monitor for compatible **JBD Smart BMS / XiaoXiang BMS** devices. It brings live pack and cell readings, configuration tools, and local JSON backups to Android, Linux, and Windows, without requiring a vendor account or cloud service.

### Features

| Area | What it provides |
| --- | --- |
| Monitoring | Pack voltage/current, state of charge, temperatures, protection state, and cell voltages |
| Configuration | EEPROM parameter viewer/editor with JSON import/export and an explicit write workflow |
| Terminal | Python CLI/TUI, including JSON output for scripts |
| Appearance | Four OpenJBD themes: Solar Night, Graphite, Classic Blue, and Modern Light |
| Languages | English, Russian, and Simplified Chinese |

### Supported platforms

| Platform | Client | Notes |
| --- | --- | --- |
| Android | Flutter app | Android 7.0 / API 24 or later; Bluetooth LE required to connect |
| Linux | Flutter app and Python CLI/TUI | Linux release bundle and source build are provided |
| Windows | Flutter app | Windows release bundle and source build are provided |

OpenJBD does not currently publish iOS or macOS builds. The bundled `openjbd-cli` launcher is a POSIX shell script; the documented CLI/TUI setup targets Linux.

### Hardware compatibility and testing

OpenJBD communicates with JBD / XiaoXiang protocol devices. **Compatibility is not universal across all products sold as JBD-compatible.** Tested hardware recorded in the repository:

- **`SP17S005P17S40A` (16S, firmware `3.8`):** read-only BLE telemetry on Google Pixel 7 (Android 17) and Xiaomi Redmi S2 (Android 13); live telemetry, full EEPROM backup/read, and EEPROM write with readback verification (`pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `full_chg_mv`) via Linux `openjbd-cli`.
- **`SP17S005P17S50A` (17S, firmware `4.1`):** live telemetry, full EEPROM backup/read, and EEPROM write with readback verification of 13 voltage, temperature, and charge overcurrent parameters via Linux `openjbd-cli`.

MOSFET switching (`0xFB`), `0x0A` service commands, and live desktop GUI BLE are not tested in the recorded runs. See the [hardware validation report](docs/HARDWARE-VALIDATION.md), [compatibility matrix](docs/COMPATIBILITY.md), [announcement](docs/ANNOUNCEMENT.md), and [community testing checklist](docs/COMMUNITY-TESTING.md).

Please report additional models using the [hardware compatibility form](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml). The Graphite visual preset does not imply JK BMS protocol or hardware support.

### Downloads

The current GitHub release is **v2.0.1**. Download the matching artifact from [Releases](https://github.com/ArgynSys/openjbd/releases/latest):

- [Android APK](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Android.apk)
- [Linux archive](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Linux.tar.gz)
- [Windows archive](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Windows.zip)

> **Upgrading from v2.0.0 on Android:** `v2.0.0` was signed with a temporary debug key before production signing was enabled. Uninstall `v2.0.0` once before installing `v2.0.1` (`v2.0.1` and future releases share the same pinned production certificate).

### Installation

- **Android:** download the APK from Releases, install it, and grant the requested Bluetooth permissions when connecting.
- **Linux:** extract the release archive and run `openjbd_app` from the extracted bundle.
- **Windows:** extract the complete ZIP folder and run `openjbd_app.exe`.
- **From source, CLI/TUI, and troubleshooting:** see [Installation](docs/INSTALLATION.md).

### CLI / TUI

The Python terminal client supports BLE scanning, telemetry, EEPROM read/export/import, and control operations. On Linux, set up its virtual environment as described in [Installation](docs/INSTALLATION.md), then for example:

```sh
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli tui
./openjbd-cli eeprom read --json
./openjbd-cli eeprom export ~/openjbd_backup.json
```

Commands that write configuration or change BMS state can affect battery operation. Review the command and its effects before confirming it.

### Battery safety

Incorrect voltage or current limits can damage a battery or connected equipment. Export a configuration backup before changing EEPROM values, use only settings you understand, and verify any change against the battery and BMS manufacturer's requirements. OpenJBD is a utility, not a certified protection system; do not rely on it as the sole means of battery safety.

### Privacy

The current Android manifest requests Bluetooth permissions (and legacy location permissions on Android 11 and earlier for BLE scanning); it does not declare Internet access. The app communicates with a nearby BMS over BLE, stores the selected interface and language locally, and creates a JSON backup only when you choose to export it. No analytics, account, cloud-sync, or telemetry code was found in the repository. Treat exported backups as sensitive configuration and share them only after reviewing their contents.

### Build from source

Install Flutter with the Dart SDK version required by [`flutter_app/pubspec.yaml`](flutter_app/pubspec.yaml). Then:

```sh
cd flutter_app
flutter pub get
flutter analyze
flutter test
flutter build linux --release
```

For other targets, use `flutter build windows --release` or `flutter build apk --release`. Linux builds also need the native packages listed in the [CI workflow](.github/workflows/build.yml). The Python CLI tests run with `pytest`.

### Contributing

Bug fixes, documentation improvements, and carefully tested compatibility reports are welcome. Read [Contributing](CONTRIBUTING.md) before opening a pull request and [Testing guide](TESTING.md) for the three-level test checklist.

### Bug reports and support

Use the [bug report form](https://github.com/ArgynSys/openjbd/issues/new?template=bug_report.yml), [hardware compatibility form](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml), or [feature request form](https://github.com/ArgynSys/openjbd/issues/new?template=feature_request.yml). See [Support](SUPPORT.md) for troubleshooting and safe reporting guidance. Do not include private information, BMS serial numbers, or unredacted communication logs.

### License and credits

OpenJBD source code is distributed under the [MIT License](LICENSE). The project is maintained by ArgynSys, with AI-assisted development acknowledged in the project history. Third-party visual assets and reference captures have been removed from the current source tree; historical provenance, remaining dependencies, and trademark references are documented in [Third-party notices](THIRD_PARTY_NOTICES.md). The MIT license does not apply to third-party material in Git history or the existing v2.0.0 release artifacts.

---

## Русский

OpenJBD — Bluetooth LE-клиент и монитор LiFePO4-батареи для совместимых **JBD Smart BMS / XiaoXiang BMS**. Приложение показывает параметры батареи и ячеек, предоставляет инструменты настройки и локальные JSON-резервные копии для Android, Linux и Windows без аккаунта производителя и облачной синхронизации.

### Возможности

| Раздел | Возможности |
| --- | --- |
| Мониторинг | Напряжение и ток батареи, уровень заряда, температуры, защиты и напряжения ячеек |
| Настройка | Просмотр и редактирование EEPROM с импортом/экспортом JSON |
| Терминал | Python CLI/TUI, включая JSON-вывод для скриптов |
| Внешний вид | Четыре темы OpenJBD: Солнечная ночь, Графит, Классический синий и Светлый современный |
| Языки | Английский, русский и упрощённый китайский |

**Важно:** тема «Графит» меняет только внешний вид. OpenJBD использует протокол JBD / XiaoXiang и не поддерживает оборудование или протокол JK BMS.

### Поддерживаемые платформы

| Платформа | Клиент | Примечания |
| --- | --- | --- |
| Android | Приложение Flutter | Android 7.0 / API 24 или новее; для подключения нужен Bluetooth LE |
| Linux | Приложение Flutter и Python CLI/TUI | Доступны архив сборки и сборка из исходников |
| Windows | Приложение Flutter | Доступны архив сборки и сборка из исходников |

Сборки для iOS и macOS сейчас не публикуются. Скрипт `openjbd-cli` использует POSIX shell; документированная установка CLI/TUI рассчитана на Linux.

### Совместимость и тестирование оборудования

OpenJBD обменивается данными с устройствами, использующими протокол JBD / XiaoXiang. **Совместимость не гарантируется для всех устройств, продаваемых как совместимые с JBD.** Проверенное оборудование, зафиксированное в репозитории:

- **`SP17S005P17S40A` (16S, прошивка `3.8`):** read-only BLE-телеметрия на Google Pixel 7 (Android 17) и Xiaomi Redmi S2 (Android 13); телеметрия, полный бэкап/чтение EEPROM и запись с повторным чтением (readback) параметров `pack_ovp_v`, `pack_ovp_rel_v`, `cell_ovp_mv`, `cell_ovp_rel_mv`, `full_chg_mv` через Linux `openjbd-cli`.
- **`SP17S005P17S50A` (17S, прошивка `4.1`):** телеметрия, полный бэкап/чтение EEPROM и запись с readback-проверкой 13 параметров напряжений, температур и тока защиты заряда через Linux `openjbd-cli`.

Переключение MOSFET (`0xFB`), сервисные команды `0x0A` и живое BLE-подключение в десктопном GUI в документированных прогонах не тестировались. Подробности: [отчёт по проверке на железе](docs/HARDWARE-VALIDATION.md), [матрица совместимости](docs/COMPATIBILITY.md), [анонс](docs/ANNOUNCEMENT.md) и [чеклист для сообщества](docs/COMMUNITY-TESTING.md).

Сообщить о другой модели можно через [форму совместимости](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml). Тема «Графит» не означает поддержку протокола или устройств JK BMS.

### Загрузка

Текущий выпуск GitHub — **v2.0.1** (очищенные сборки без сторонних визуальных ресурсов, с проверенной релизной подписью Android). Выберите подходящий файл в разделе [Releases](https://github.com/ArgynSys/openjbd/releases/latest):

- [APK для Android](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Android.apk)
- [Архив для Linux](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Linux.tar.gz)
- [Архив для Windows](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Windows.zip)

> **Обновление с v2.0.0 на Android:** сборка `v2.0.0` была подписана временным debug-ключом до настройки постоянной подписи. Удалите `v2.0.0` один раз перед установкой `v2.0.1` (начиная с `v2.0.1` используется единый постоянный сертификат).

### Темы оформления (визуальные пресеты)

Все четыре темы полностью нарисованы кодом и иконками Material Icons, без чужих картинок и шрифтов — но по раскладке и цветам сделаны так, чтобы сразу было удобно и привычно:

- **Солнечная ночь** — контрастная чёрно-жёлтая классика для ночной телеметрии *(тем, кто привык к Overkill, будет как дома)*.
- **Графит** — тёмно-зелёный дашборд с круговым индикатором *(визуально знаком владельцам популярных JK-приложений; протокол JK не поддерживается)*.
- **Классический синий** — синий градиент с тремя круглыми метриками *(в духе старой классики XiaoXiang)*.
- **Современный светлый** — светлая карточная раскладка *(в духе современного XiaoXiang BMS)*.

### Установка

- **Android:** скачайте APK из Releases, установите и разрешите Bluetooth при подключении.
- **Linux:** распакуйте архив и запустите `openjbd_app` из папки сборки.
- **Windows:** распакуйте ZIP целиком и запустите `openjbd_app.exe`.
- **Исходный код, CLI/TUI и устранение проблем:** [руководство по установке](docs/INSTALLATION.md).

### CLI / TUI

Терминальный Python-клиент умеет искать BLE-устройства, читать телеметрию, читать и переносить конфигурацию EEPROM, а также выполнять команды управления. После настройки окружения по [руководству](docs/INSTALLATION.md) примеры для Linux:

```sh
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli tui
./openjbd-cli eeprom read --json
./openjbd-cli eeprom export ~/openjbd_backup.json
```

Запись настроек и команды управления могут изменить работу батареи. Перед подтверждением проверьте команду и её последствия.

### Безопасность батареи

Неверные ограничения напряжения или тока могут повредить аккумулятор или подключённое оборудование. Перед изменением EEPROM сохраните резервную копию, меняйте только понятные вам параметры и сверяйте их с требованиями производителя батареи и BMS. OpenJBD не является сертифицированной системой защиты; не полагайтесь только на него для обеспечения безопасности батареи.

### Конфиденциальность

Текущий Android-манифест запрашивает разрешения Bluetooth (а на Android 11 и старше — устаревшие разрешения геолокации для BLE-сканирования); доступ к Интернету не объявлен. Приложение обменивается данными с находящейся рядом BMS по BLE, локально сохраняет выбранную тему и язык, а JSON-резервную копию создаёт только по запросу пользователя. В репозитории не обнаружены аналитика, аккаунты, облачная синхронизация или код телеметрии. Перед передачей резервной копии проверьте её содержимое: это конфигурационные данные.

### Сборка из исходников

Установите Flutter с версией Dart SDK, указанной в [`flutter_app/pubspec.yaml`](flutter_app/pubspec.yaml), затем:

```sh
cd flutter_app
flutter pub get
flutter analyze
flutter test
flutter build linux --release
```

Для других платформ используйте `flutter build windows --release` или `flutter build apk --release`. Для сборки Linux также нужны системные пакеты из [CI workflow](.github/workflows/build.yml). Python-тесты CLI запускаются через `pytest`.

### Участие в проекте

Приветствуются исправления ошибок, улучшения документации и проверенные отчёты о совместимости. Перед pull request прочитайте [руководство для участников](CONTRIBUTING.md), а чеклист проверки — в [TESTING.md](TESTING.md).

### Ошибки и поддержка

Используйте [форму ошибки](https://github.com/ArgynSys/openjbd/issues/new?template=bug_report.yml), [форму совместимости](https://github.com/ArgynSys/openjbd/issues/new?template=hardware_compatibility.yml) или [форму предложения](https://github.com/ArgynSys/openjbd/issues/new?template=feature_request.yml). Порядок обращения и безопасной публикации данных описан в [SUPPORT.md](SUPPORT.md). Не публикуйте личную информацию, серийные номера BMS или неотредактированные логи обмена.

### Лицензия и авторство

Исходный код OpenJBD распространяется по [лицензии MIT](LICENSE). Автор проекта — ArgynSys; участие ИИ-ассистента отражено в истории проекта. Сторонние визуальные ресурсы и снимки удалены из текущего дерева исходников; историческое происхождение, зависимости и товарные знаки описаны в [уведомлении о сторонних материалах](THIRD_PARTY_NOTICES.md). Лицензия MIT не распространяется на материалы в истории Git или существующих бинарных файлах v2.0.0.
