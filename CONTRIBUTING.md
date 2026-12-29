# Contributing to OpenJBD

Thanks for helping improve an open-source JBD BMS client. Changes should be focused, reproducible, and respectful of battery safety.

## Before opening a pull request

1. Search existing issues and pull requests; open an issue first for large changes or new protocol behavior.
2. Keep the change scoped. Do not include BMS identifiers, private configuration backups, signing credentials, or unredacted BLE traffic.
3. Add or update user-facing documentation when behavior or setup changes.
4. Describe what you changed, the device/platform used, and any limitations. Hardware testing is optional for documentation and UI-only work; do not perform unsafe battery operations to produce a test result.

## Local checks

For the Flutter app:

```sh
cd flutter_app
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

For the Python CLI protocol tests, from the repository root:

```sh
python3 -m pip install -r desktop/requirements.txt pytest
python3 -m pytest
```

The GitHub Actions workflow builds Linux, Windows, and Android artifacts. Run the checks relevant to your change; if a platform toolchain is unavailable, state that rather than implying the check passed.

## Hardware and safety-sensitive changes

OpenJBD can write EEPROM values and issue BMS control commands. UI copy, screenshots, and tests must not imply that these operations were validated when they were not. A read-only telemetry check is not evidence that EEPROM writes, MOSFET switching, or service commands are safe or supported.

Changes to protocol handling, register definitions, BLE behavior, battery calculations, or hardware controls need explicit scope, independent review, and suitable test evidence. Never include a real signing key or secret in a pull request.

## Pull requests

Use the pull request template. Keep commits reviewable, link related issues, note manual checks, and call out known limitations. Do not submit generated build output unless a maintainer specifically requests it.
