# Changelog

Notable user-facing changes are recorded here. Dates correspond to published GitHub releases unless marked otherwise.

## v2.0.1 - 2026-12-30

- Replaced extracted third-party runtime artwork and fonts with Flutter Material icons and original gradients; renamed the four visual presets (`Solar Night`, `Graphite`, `Classic Blue`, `Modern Light`) without changing stored style identifiers.
- Removed reference-application screenshots, comparison images, and stale OpenJBD screenshots that contained retired artwork; added verified v2.0.1 Android and Linux screenshots.
- Fixed Android v2.0.1 QA defects (#2, #3): Classic Blue drawer Back handling (`PopScope`), Russian theme chip truncation, partial localization on Modern Light/Graphite tabs and JSON dialog buttons, green `Normal` status banner, and visible inline error message on invalid JSON import.
- Added last-BMS memory with auto-reconnect and safe Back navigation to Home (#4).
- Fixed Linux release bundle executable permission (`chmod +x`) in CI (#5).
- Enforced pinned Android release signing verification (`scripts/verify_apk_signature.py`). Users upgrading from the legacy debug-signed `v2.0.0` APK must uninstall `v2.0.0` once before installing `v2.0.1`.

## v2.0.0 - 2026-12-29

- Replaced the legacy desktop/Android clients with a shared Flutter app for Android, Linux, and Windows.
- Added Android and Windows application icons and optional secret-backed Android release signing in CI.
- Added four selectable visual themes: Overkill Solar, JK BMS, XiaoXiang 3.1 Classic, and XiaoXiang Modern. The JK theme is visual only; JK BMS protocol support was not added.
- Added English, Russian, and Simplified Chinese UI strings, BLE telemetry, EEPROM configuration tools, JSON backup import/export, and an in-app raw/service console.
- Kept the Python CLI/TUI and its JSON output for terminal workflows.
- Added Flutter widget/protocol tests and cross-platform build jobs.

## v1.0.0 - 2026-12-14 (legacy release)

- Published the original Qt6 desktop client for Linux and Windows and a Kotlin Android BLE client.
- Included the Python CLI/TUI, protocol tests, and automated release artifacts.
