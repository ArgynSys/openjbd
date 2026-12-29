# QA Report — OpenJBD v2.0.1 (Android Physical Device)

- **Repository:** `https://github.com/ArgynSys/openjbd`
- **Branch:** `main`
- **Tested commit SHA:** `94e7b99341bbee745e0c5d31e88caa07f79cf934` (`Release/v2.0.1 (#1)`)
- **App version:** `2.0.1` (`versionCode=3`, `minSdk=24`, `targetSdk=36`)
- **Date:** 2026-12-29
- **Test scope:** Read-only BLE telemetry, UI/themes, localization, persistence, JSON import/export, permissions, stability, and source audit. No EEPROM writes, MOSFET toggles, service commands, resets, or battery-changing operations were performed.

---

## 1. Environment & Device

| Component | Observed Value |
| --- | --- |
| Physical Device | Google Pixel 7 (`panther`) |
| Android Version / API | Android 17 (API 37) |
| Architecture | `arm64-v8a` |
| Screen | `1080x2400` @ `420 dpi` |
| Device Serial | `35031FDH2008JE` |
| `adb` | `1.0.41` (Version `37.0.1-android-tools`) |
| `scrcpy` | `5.1` |
| `gh` CLI | `2.106.1` |
| Local Flutter / Dart | Not installed in host `PATH` (CI built with Flutter `3.50.4`) |
| Local `apksigner` / Android SDK | Not installed on host; v2 signature verified in CI and independently parsed from APK Signing Block v2 locally |

---

## 2. APK Origin & Verification

| Check | Result | Details |
| --- | --- | --- |
| Artifact origin | **PASS** | GitHub Actions run `52546069191` (`main`, push for `94e7b99341bbee745e0c5d31e88caa07f79cf934`), artifact `OpenJBD-Android-APK` (id `18156575239`), job `build-android` succeeded |
| APK file size | **PASS** | `51,413,821` bytes (`app-release.apk`) |
| APK SHA-256 | **PASS** | `8b2c6619ea9a8ec89a4477c80434f4f63fde989355d5710980ecc8101c8f6379` |
| CI `apksigner` check | **PASS** | `scripts/verify_apk_signature.py` printed: `APK signature and production signer certificate verified.` |
| Local `apksigner` check | **BLOCKED** | `apksigner` is not installed locally (no Android SDK on host) |
| Independent v2 cert parse | **PASS** | APK Signing Block v2 SHA-256: `6C:82:6A:B9:DF:C3:D4:A9:9F:0F:7E:55:B0:03:A7:1F:90:B5:4C:0B:64:91:E3:F2:1C:51:1A:BC:8B:35:95:C2` (exact match with documented production certificate) |
| Retired 3rd-party assets check | **PASS** | `unzip -l` confirmed **0** matches for `overkill`, `xiaoxiang`, `extracted`, `jk_bms`, `antdesign`, `entypo`, `fa5solid`, `leaf.png`, `aboutus.png`, `main_board_bg`, `menu_connected_bg`, `dashboard.png`, `healthcheck.png`, `timeline1.png`, etc. |

Only clean Flutter assets remain under `assets/flutter_assets/`:
- `AssetManifest.bin`, `FontManifest.json`, `NativeAssetsManifest.json`, `NOTICES.Z`
- `fonts/MaterialIcons-Regular.otf`
- `packages/cupertino_icons/assets/CupertinoIcons.ttf`
- `packages/material_ui/shaders/ink_sparkle.frag`, `shaders/ink_sparkle.frag`, `shaders/stretch_effect.frag`

---

## 3. Installation & Launch

| Test | Status | Notes |
| --- | --- | --- |
| Existing package version recorded | **PASS** | `org.openjbd.openjbd_app`, `versionName=2.0.0`, `versionCode=2`, installed `2026-12-29 19:28:22`, SHA-256 `8f714552f688c79756e5b2a42118c0d82457564c984eac3015df4b4f34a8729e` |
| In-place update (`adb install -r`) | **FAIL** | `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: previously installed v2.0.0 APK was signed with `2C:86:4D:E8:73:65:35:43:D0:66:75:2F:62:75:62:C4:81:1E:0C:57:33:4A:63:69:D8:1B:94:B2:44:6F:0E:E5`, which does not match production cert `6C:82:6A:B9:...95:C2`. Existing APK was not debuggable (`run-as` denied), so local data could not be backed up before removal. |
| Uninstall old + install v2.0.1 | **PASS** | Performed after explicit user approval. `adb install` succeeded. Verified on device: `versionCode=3`, `versionName=2.0.1`, signature `6C826AB9DFC3D4A99F0F7E55B003A71F90B54C0B6491E3F21C511ABC8B3595C2`. |
| First cold launch | **PASS** | `Status: ok`, `LaunchState: COLD`, `TotalTime: 1647 ms`. Rendered clean Solar Night empty state before auto-connecting to live BMS. |
| 5× repeated cold launch | **PASS** | `713 ms`, `641 ms`, `635 ms`, `634 ms`, `676 ms` (avg `660 ms`). Process alive after every launch. |

---

## 4. UI & Theme Validation

| Preset | Status | Observations |
| --- | --- | --- |
| **Solar Night** | **PASS** | Tested all 6 tabs (`DEVICES`, `HOME`, `SETTINGS`, `RAW`, `TOOLBOX`, `UI / ABOUT`). Live telemetry, 16S cells, TX/RX hex console, Ohm's law calculator (Material battery icon), and About screen render cleanly with no overflow or clipping. |
| **Graphite** | **PASS** | Tested all 4 tabs (`Cell Voltages`, `Home`, `Settings`, `About`). Arc gauge, 16S cell grid (MIN red / MAX blue), MOSFET indicator badges, and About render cleanly. Minor cosmetic quirk: `Normal` status card uses an exclamation `!` icon on amber/brown background. |
| **Classic Blue** | **FAIL** (Back-button bug) | Visuals on main screen, cyan ring gauge, 3 metric circles, 2-column cell list, drawer menu, and `UI` modal sheet all render cleanly. **Defect #1:** Pressing Android system Back while the navigation drawer is open exits OpenJBD instead of closing the drawer. |
| **Modern Light** | **PASS** (with minor i18n defect) | Tested all 5 tabs (`Monitor`, `Control`, `Parameter`, `BLE`, `UI / About`). Clean white cards, cyan arc gauge, `MAX`/`MIN` cell badges, 7 parameter categories, BLE scan list. Minor wrap on long device names (`• -63\ndBm`). |

---

## 5. Localization & Persistence

| Test | Status | Notes |
| --- | --- | --- |
| English (`en`) | **PASS** | All tested screens readable and properly labeled. |
| Russian (`ru`) | **FAIL** (truncation & partial i18n) | **Defect #2:** In `UI / About`, theme chips truncate with ellipsis: `Классический си...` (`Classic Blue`) and `Современный...` (`Modern Light`). **Defect #3:** On Modern Light bottom nav, only `Монитор` is translated; `Control`, `Parameter`, `BLE`, `UI / About`, and `Copy` remain English. |
| Simplified Chinese (`zh`) | **PASS** (with minor partial i18n) | Theme names (`太阳之夜`, `石墨`, `经典蓝`, `现代浅色`), About card, Protocol card, and JSON buttons translate cleanly with no truncation. Same partial localization on Modern Light bottom nav (`Control`, `Parameter`, `BLE`, `UI / About`) and `Copy` button. |
| Theme + language persistence after force-stop | **PASS** | After switching to **Modern Light** + **简体中文**, running `adb shell am force-stop org.openjbd.openjbd_app`, and cold-relaunching (`678 ms`), both **Modern Light** and **简体中文** persisted. |

---

## 6. Functional, Backup & BLE Tests

| Test | Status | Notes |
| --- | --- | --- |
| Startup & shutdown | **PASS** | Clean cold starts and clean `force-stop` restarts. |
| Theme switching (all 4) | **PASS** | Seamless switching between all 4 presets without crashes or stale state. |
| Language switching (`en`/`ru`/`zh`) | **PASS** | Immediate live updates without restart. |
| Navigation (tabs & sheets) | **PASS** | Except **Defect #1** (Classic Blue drawer + Android Back exits app). |
| Settings empty-state & About | **PASS** | Clean empty-state rendering (`Read Settings`, disabled write actions) and `OpenJBD` info card. |
| Permissions (Android 17) | **PASS** | Only `BLUETOOTH_SCAN` (granted), `BLUETOOTH_CONNECT` (granted), `OTHER_SENSORS` (granted), and `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (granted). No `INTERNET` permission declared. |
| BLE scanning & discovery | **PASS** | Discovered nearby BLE devices including `Adil's u5 battery` (`a5:c2:37:4e:61:80`, `-78 dBm`), `Haier 20:43:A8:7F:89:98`, `[TV] Samsung 5 Series (40)`. |
| BLE read-only telemetry | **PASS** | Auto-connected to `SP17S005P17S40A` (SW `3.8`), polled `dd a5 03/04/05` frames cleanly: `100%`, `66.96 V`, `+0.00 A`, `40.0/40.0 Ah`, 3 NTC sensors, 16 cell voltages (`Δ 9.0 mV`, `4.180–4.189 V`). |
| Export JSON | **PASS** | Opens `Export JSON` dialog displaying formatted JSON (`{"hw":"SP17S005P17S40A","sw":"3.8","registers":{}}`) with `Copy` and `Close` actions. |
| Import JSON (valid harmless fixture) | **NOT TESTED** | Could not complete full automated text entry via `adb shell input text` because the device soft keyboard was set to Russian (`Русский`), dropping `{}"` characters (`hw:TESTщ`). |
| Invalid JSON handling | **FAIL** (UX feedback defect) | Does not crash; however, **Defect #4:** `catch (e)` in `main.dart` only updates `_statusMsg` without closing/showing an error banner, `SnackBar`, or `errorText` inside the `Import JSON` dialog, so tapping `Apply` on invalid JSON gives no visible feedback on `UI / About`. |
| EEPROM write / MOSFET / service commands | **NOT TESTED** | Explicitly excluded by QA safety rules. |

---

## 7. Stability & Logcat Diagnostics

Full session logcat: `21,681` lines captured to `logs/02_full_session.log`.

| Check | Status | Details |
| --- | --- | --- |
| Fatal exceptions / `AndroidRuntime` | **PASS** | 0 occurrences |
| Flutter framework exceptions (`E/flutter`) | **PASS** | 0 occurrences |
| Native crashes (`SIGSEGV` / `SIGABRT` / tombstone) | **PASS** | 0 occurrences |
| ANRs (`org.openjbd.openjbd_app`) | **PASS** | 0 occurrences |
| BLE plugin exceptions (`PlatformException` / `universal_ble`) | **PASS** | 0 occurrences |
| Benign OS noise | — | Standard Android 17 SELinux probe warning on startup: `avc: denied { read } for name="max_map_count" ... app=org.openjbd.openjbd_app` (harmless ART/Flutter engine query). |

---

## 8. Discovered Defects & Source Audit

No production code was modified during this QA run.

### Defect #1 (Medium) — Classic Blue drawer ignores Android Back button
- **Classification:** Source-code issue
- **Location:** `flutter_app/lib/xiaoxiang_classic_ui.dart` (`Scaffold` at line 51, `drawer: _buildDrawer(c)` at line 54; no `PopScope`).
- **Reproduction:**
  1. Switch to **Classic Blue**.
  2. Tap the top-left hamburger menu to open the drawer.
  3. Press Android system Back (`KEYCODE_BACK`).
  4. **Actual:** App exits to the previous app / launcher.
  5. **Expected:** Drawer closes and user stays in OpenJBD.
- **Suggested minimal fix:** Wrap `Scaffold` in `PopScope(canPop: !isDrawerOpen, onPopInvokedWithResult: ...)` that closes `_scaffoldKey.currentState?.closeDrawer()` when open.

### Defect #2 (Medium) — Russian theme preset chip labels truncate with ellipsis
- **Classification:** Source-code issue
- **Location:** `flutter_app/lib/inside_about_sheet.dart` lines 137–166 (fixed `width: 170` inside `Wrap`).
- **Reproduction:**
  1. Open **UI / About**.
  2. Switch language to **Русский**.
  3. **Actual:** `Классический си...` and `Современный...` truncate.
  4. **Expected:** Full localized preset names visible (`Классический синий`, `Современный светлый`).
- **Suggested minimal fix:** Allow flexible width (e.g., `LayoutBuilder` 2-column width or `ConstrainedBox` / `maxLines: 2`) instead of fixed `width: 170`.

### Defect #3 (Low) — Partial localization on Modern Light bottom nav & Copy button
- **Classification:** Source-code issue
- **Location:**
  - `flutter_app/lib/xiaoxiang_ui.dart` lines 102–106 (hardcoded `'Control'`, `'Parameter'`, `'BLE'`, `'UI / About'`).
  - `flutter_app/lib/inside_about_sheet.dart` line 238 (hardcoded `'Copy'`).
- **Reproduction:** Switch language to **Русский** or **简体中文** while using **Modern Light**. Bottom tabs 2–5 and the `Copy` button stay in English.
- **Suggested minimal fix:** Replace hardcoded strings with `JbdI18n.tr(...)` keys.

### Defect #4 (Low) — Invalid JSON import gives no visible error feedback in dialog / UI About
- **Classification:** Source-code issue
- **Location:** `flutter_app/lib/main.dart` lines 617–619 (`catch (e) { setState(() => _statusMsg = 'Import error: $e'); }`).
- **Reproduction:**
  1. Open **UI / About** → **Import JSON**.
  2. Enter `not_valid_json` and tap **Apply**.
  3. **Actual:** Dialog stays open with no visible error message.
  4. **Expected:** Inline `errorText` or `_showNotice(..., isError: true)` SnackBar explaining invalid JSON.

---

## 9. Artifacts & Screenshots

Stored under `/home/think/.gemini/antigravity/brain/1ac703d8-67c4-42cb-81ec-278a8b83c85f/scratch/qa/`:
- `screenshots/01_initial_launch.png` — Cold launch (Solar Night, disconnected empty state)
- `screenshots/solar_01_devices.png` — Solar Night, Devices / BLE scan
- `screenshots/solar_02_home_connected.png` — Solar Night, live 16S telemetry
- `screenshots/solar_03_settings.png` — Solar Night, Settings empty state
- `screenshots/solar_04_raw.png` — Solar Night, live TX/RX hex frames
- `screenshots/solar_05_toolbox.png` — Solar Night, Ohm's Law Calculator
- `screenshots/solar_06_ui_about.png` — Solar Night, UI / About hub
- `screenshots/graphite_01_main.png` — Graphite, Home arc gauge
- `screenshots/graphite_02_cells.png` — Graphite, 16S Cell Voltages
- `screenshots/graphite_03_settings.png` — Graphite, Settings empty state
- `screenshots/graphite_04_about.png` — Graphite, About hub
- `screenshots/classic_01_main.png` — Classic Blue, Monitor
- `screenshots/classic_02_drawer.png` — Classic Blue, navigation drawer
- `screenshots/classic_03_ui_modal.png` — Classic Blue, `UI` modal sheet
- `screenshots/modern_01_main.png` — Modern Light, Monitor
- `screenshots/modern_02_control.png` — Modern Light, Control / Raw console
- `screenshots/modern_03_parameter.png` — Modern Light, Parameter categories
- `screenshots/modern_04_ble.png` — Modern Light, BLE scan list
- `screenshots/modern_05_ui_about.png` — Modern Light, UI / About hub
- `screenshots/lang_ru_about.png` — Russian UI / About (shows chip truncation)
- `screenshots/lang_ru_monitor.png` — Russian Monitor (shows partial bottom-nav localization)
- `screenshots/lang_zh_about.png` — Simplified Chinese UI / About
- `screenshots/persist_zh_modern.png` — Cold restart persistence check (Modern Light + 简体中文)
- `screenshots/func_01_export_json.png` — Export JSON modal dialog
- `screenshots/func_02_import_dialog.png` — Import JSON modal dialog
- `logs/01_initial_launch.log`, `logs/02_full_session.log` — Full logcat dumps
