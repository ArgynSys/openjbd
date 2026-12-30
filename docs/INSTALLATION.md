# Installation

OpenJBD v2.0.1 is available for Android, Linux, and Windows from the [latest GitHub release](https://github.com/ArgynSys/openjbd/releases/latest). OpenJBD connects to compatible JBD / XiaoXiang BMS devices over Bluetooth LE; it is not a JK BMS protocol client.

> **Android upgrade note:** If you previously installed `v2.0.0`, uninstall it once before installing `v2.0.1`. `v2.0.0` was signed with a temporary debug key; `v2.0.1` and newer releases use the pinned production release keystore.

## Android APK

1. Download [OpenJBD-Android.apk](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Android.apk) from the official GitHub Releases page.
2. Install the APK. Android may ask you to allow installation from the browser or file manager that opened it.
3. Open OpenJBD and allow the Bluetooth permissions when prompted. On Android 12 and later, allow **Nearby devices**. Android 11 and earlier use legacy Bluetooth/location permissions for BLE scanning; the app does not declare Internet access.
4. Turn on Bluetooth, wake the BMS if it is not advertising, and scan from OpenJBD.

The app's minimum Android version is API 24 (Android 7.0). A Bluetooth LE adapter is required for BMS communication.

## Linux release

1. Download [OpenJBD-Linux.tar.gz](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Linux.tar.gz).
2. Extract the archive, keeping the complete directory structure:

   ```sh
   mkdir -p openjbd-linux
   tar -xzf OpenJBD-Linux.tar.gz -C openjbd-linux
   ```

3. From that directory, run `./openjbd_app`.

The release is a Flutter Linux bundle. The build workflow uses GTK 3 development packages, Clang, CMake, Ninja, and pkg-config. Bluetooth access also requires a working system Bluetooth adapter and BLE stack.

## Windows release

1. Download [OpenJBD-Windows.zip](https://github.com/ArgynSys/openjbd/releases/latest/download/OpenJBD-Windows.zip).
2. Extract the whole archive to a folder; do not move the executable by itself.
3. Run `openjbd_app.exe` from the extracted folder.
4. Allow Bluetooth access if Windows requests it, and make sure Bluetooth is enabled.

## Build from source

Install Flutter and the Dart SDK version required by [`flutter_app/pubspec.yaml`](../flutter_app/pubspec.yaml), then fetch dependencies and run checks:

```sh
cd flutter_app
flutter pub get
flutter analyze
flutter test
```

Build the target platform:

```sh
flutter build linux --release
flutter build windows --release
flutter build apk --release
```

Use the platform-specific Flutter toolchain. Linux builds need the native packages listed in [the CI workflow](../.github/workflows/build.yml); Windows builds require Flutter's Windows desktop toolchain. `./openjbd.sh` is a Linux convenience launcher that builds the Linux app if its release bundle is absent, then starts it. Pass `--rebuild` to force a new Linux build.

## CLI / TUI

The Python client and curses TUI are separate from the Flutter app. The checked-in launcher targets Linux/POSIX and expects a repository-local `.venv`:

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r desktop/requirements.txt
./openjbd-cli --help
```

Examples:

```sh
./openjbd-cli scan --json
./openjbd-cli status --json
./openjbd-cli tui
./openjbd-cli eeprom read --json
./openjbd-cli eeprom export ~/openjbd_backup.json
```

The CLI also exposes EEPROM writes, MOSFET toggles, service commands, and raw-frame sending. Those operations can change hardware state; inspect the command and use them only when you understand the consequences. The bundled TUI requires a terminal with curses support. Windows CLI/TUI packaging is not provided.

## Troubleshooting

| Symptom | Checks |
| --- | --- |
| No BMS appears in a scan | Enable Bluetooth, grant the OS permissions, wake the BMS so it advertises, and stay within BLE range. Confirm the device uses the JBD / XiaoXiang protocol. |
| Android scan is denied | Revisit OpenJBD's Nearby devices permission (Android 12+) or the legacy Bluetooth/location permissions on older Android. |
| Linux app will not start | Run it from the extracted bundle, check that the full bundle was retained, and verify required GTK runtime libraries are installed. |
| Linux cannot scan or connect | Check that the host Bluetooth adapter and Bluetooth service are available and that the user/session can access BLE. |
| CLI launcher reports a missing Python executable | Create `.venv` at the repository root and install `desktop/requirements.txt` as shown above. |
| TUI is blank, clipped, or errors on startup | Use a real terminal with curses support and a window large enough for the dashboard. |
| Connection drops | Keep the BMS awake and close other apps that may hold the BLE connection; then scan and reconnect. |

## Safety

OpenJBD is not a substitute for BMS protections or manufacturer guidance. Incorrect EEPROM thresholds or control commands can damage a battery or connected equipment. Export a backup before editing configuration, avoid unverified values, and do not test write operations on a battery you cannot safely isolate.
