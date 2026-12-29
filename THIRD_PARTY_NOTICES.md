# Third-Party Notices

The root [MIT License](LICENSE) applies to OpenJBD source code, not automatically to independent third-party material. This notice records provenance and the asset cleanup. It is not legal advice or a license grant.

## Removed runtime artwork and fonts

The previous `flutter_app/pubspec.yaml` included `assets/overkill/` and `assets/xiaoxiang/` directories and three custom fonts. All 20 files below were bundled by Flutter in the Android asset bundle. The repository contained no asset-specific license or written redistribution permission; permission was therefore **not established**. Each was display-only and not needed for BLE, protocol, EEPROM, calculation, backup/import/export, or CLI functionality. These files have been removed and replaced with Material icons or in-code gradients.

| Exact former path | Identified origin | Previous source reference | Previous code use | Previously in APK? | Functional role |
| --- | --- | --- | --- | --- | --- |
| `flutter_app/assets/overkill/leaf.png` | Overkill Solar application artwork; exact source release uncertain | `overkill_ui.dart` | Toolbox decoration | Yes | Decorative |
| `flutter_app/assets/fonts/OverkillAntDesign.ttf` | Extracted font attributed to Overkill Solar; upstream font/license unverified | `extracted_icons.dart` | Glyphs used by `overkill_ui.dart` and `inside_about_sheet.dart` | Yes | Decorative icons |
| `flutter_app/assets/fonts/OverkillEntypo.ttf` | Extracted font attributed to Overkill Solar; upstream font/license unverified | `extracted_icons.dart` | Gauge glyph used by `overkill_ui.dart` | Yes | Decorative icon |
| `flutter_app/assets/fonts/OverkillFA5Solid.ttf` | Extracted font attributed to Overkill Solar; upstream font/license unverified | `extracted_icons.dart` | Navigation/toolbox glyphs in `overkill_ui.dart` | Yes | Decorative icons |
| `flutter_app/assets/xiaoxiang/aboutus.png` | XiaoXiang application resource; exact source APK not established | `xiaoxiang_classic_ui.dart` | Drawer entry for interface/about | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/battery_state_ico.png` | XiaoXiang Classic resource family; exact source APK not established | `xiaoxiang_classic_ui.dart` | Drawer entry for cells | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/con_state_linked.png` | XiaoXiang application resource; exact source APK not established | `xiaoxiang_classic_ui.dart` | Connected drawer-header icon | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/con_state_unlinked.png` | XiaoXiang application resource; exact source APK not established | `xiaoxiang_classic_ui.dart` | Disconnected drawer-header icon | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/dashboard.png` | XiaoXiang Classic resource family; exact source APK not established | `xiaoxiang_classic_ui.dart` | Drawer monitor entry | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/healthcheck.png` | XiaoXiang application resource; exact source APK not established | `xiaoxiang_classic_ui.dart` | Dashboard settings toolbar | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/list_icon_enter_normal.png` | XiaoXiang resource family; exact source APK not established | `xiaoxiang_classic_ui.dart`, `xiaoxiang_ui.dart` | Parameter-list trailing chevron | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/lock.png` | XiaoXiang application resource; exact source APK not established | No direct source reference found | None; included by directory declaration | Yes | Not required; no direct use found |
| `flutter_app/assets/xiaoxiang/main_board_bg.png` | XiaoXiang Classic 3.1 resource family; source APK not conclusively mapped | `xiaoxiang_classic_ui.dart` | Dashboard background | Yes | Decorative background |
| `flutter_app/assets/xiaoxiang/menu_btn_ico.png` | XiaoXiang application resource; exact source APK not established | `xiaoxiang_classic_ui.dart` | Dashboard menu button | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/menu_connected_bg.png` | XiaoXiang Classic resource family; exact source APK not established | `xiaoxiang_classic_ui.dart` | Drawer-header background | Yes | Decorative background |
| `flutter_app/assets/xiaoxiang/param_list_ico.png` | XiaoXiang Classic resource family; exact source APK not established | `xiaoxiang_classic_ui.dart` | Drawer settings entry | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/param_setting_ico.png` | XiaoXiang Classic resource family; exact source APK not established | `xiaoxiang_classic_ui.dart` | Drawer BLE scan entry | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/timeline1.png` | XiaoXiang application resource; exact source APK not established | `xiaoxiang_classic_ui.dart` | Dashboard interface/about toolbar | Yes | Decorative icon |
| `flutter_app/assets/xiaoxiang/unlock.png` | XiaoXiang application resource; exact source APK not established | No direct source reference found | None; included by directory declaration | Yes | Not required; no direct use found |
| `flutter_app/assets/xiaoxiang/up.png` | XiaoXiang application resource; exact source APK not established | `xiaoxiang_classic_ui.dart` | Dashboard home toolbar | Yes | Decorative icon |

No Kotlin, XML, CSS, or CLI reference to these Flutter assets was found. All source references were Dart. The extracted fonts' precise upstream identities and licenses remain unverified. The audit identifies Overkill Solar v2.0.0 as an inspected app while earlier documentation referred to v2.0.4; this discrepancy was not resolved.

## Removed reference-only images

These were documentation/audit-only materials: none were declared in Flutter assets or included in the APK, and none was required for application functionality. No license or permission was recorded. All exact paths below have been removed.

| Exact former path | Origin | Use before removal | In APK? | Required? |
| --- | --- | --- | --- | --- |
| `audit/references/overkill/orig_devices.png` | Overkill Solar, `com.marchingband.overkillsolar` v2.0.0 | Audit screenshot | No | No |
| `audit/references/overkill/orig_home.png` | Overkill Solar, `com.marchingband.overkillsolar` v2.0.0 | Audit screenshot | No | No |
| `audit/references/overkill/orig_launch.png` | Overkill Solar, `com.marchingband.overkillsolar` v2.0.0 | Audit screenshot | No | No |
| `audit/references/overkill/orig_settings.png` | Overkill Solar, `com.marchingband.overkillsolar` v2.0.0 | Audit screenshot | No | No |
| `audit/references/overkill/orig_toolbox.png` | Overkill Solar, `com.marchingband.overkillsolar` v2.0.0 | Audit screenshot | No | No |
| `audit/references/jk_bms/orig_main.png` | JK BMS, `com.jktech.bmss` v6.3.01 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_classic/orig_connected.png` | XiaoXiang Classic, `com.jiabaida.bms` v3.1.1026 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_classic/orig_drawer.png` | XiaoXiang Classic, `com.jiabaida.bms` v3.1.1026 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_classic/orig_main.png` | XiaoXiang Classic, `com.jiabaida.bms` v3.1.1026 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_modern/orig_connected.png` | XiaoXiang Modern, `com.jiabaida.little_elephant` v3.2.063 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_modern/orig_control.png` | XiaoXiang Modern, `com.jiabaida.little_elephant` v3.2.063 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_modern/orig_live_connected.png` | XiaoXiang Modern, `com.jiabaida.little_elephant` v3.2.063 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_modern/orig_main.png` | XiaoXiang Modern, `com.jiabaida.little_elephant` v3.2.063 | Audit screenshot | No | No |
| `audit/references/xiaoxiang_modern/orig_parameter.png` | XiaoXiang Modern, `com.jiabaida.little_elephant` v3.2.063 | Audit screenshot | No | No |
| `audit/references/comparisons/overkill_home_diff.png` | Derived Overkill Solar comparison | Audit pixel-difference image | No | No |
| `audit/references/comparisons/overkill_home_overlay.png` | Derived Overkill Solar comparison | Audit overlay image | No | No |
| `audit/references/comparisons/overkill_toolbox_diff.png` | Derived Overkill Solar comparison | Audit pixel-difference image | No | No |
| `audit/references/comparisons/overkill_toolbox_overlay.png` | Derived Overkill Solar comparison | Audit overlay image | No | No |
| `audit/references/comparisons/xiaoxiang_classic_diff.png` | Derived XiaoXiang Classic comparison | Audit pixel-difference image | No | No |
| `audit/references/comparisons/xiaoxiang_classic_overlay.png` | Derived XiaoXiang Classic comparison | Audit overlay image | No | No |
| `audit/references/comparisons/xiaoxiang_modern_diff.png` | Derived XiaoXiang Modern comparison | Audit pixel-difference image | No | No |
| `audit/references/comparisons/xiaoxiang_modern_live_diff.png` | Derived XiaoXiang Modern comparison | Audit pixel-difference image | No | No |
| `audit/references/comparisons/xiaoxiang_modern_live_overlay.png` | Derived XiaoXiang Modern comparison | Audit overlay image | No | No |
| `audit/references/comparisons/xiaoxiang_modern_overlay.png` | Derived XiaoXiang Modern comparison | Audit overlay image | No | No |

The five former OpenJBD captures (`screenshots/interface_about.png`, `screenshots/jk_bms.png`, `screenshots/overkill.png`, `screenshots/xiaoxiang_classic.png`, and `screenshots/xiaoxiang_modern.png`) were original app captures, not reference-app screenshots. They are also removed: they depicted retired third-party artwork/fonts and are not current UI evidence. A new genuine capture of the cleaned Linux app is provided at `screenshots/openjbd-linux.png`; it is documentation-only, not an APK asset.

## OpenJBD original assets

The project logo files `assets/openjbd.svg`, `assets/openjbd.png`, and `assets/openjbd.ico`, the original social preview `assets/openjbd-social-preview.svg` and `.png`, Android launcher icons in `flutter_app/android/app/src/main/res/mipmap-*/ic_launcher.png`, and `flutter_app/windows/runner/resources/app_icon.ico` are OpenJBD-branded assets. No third-party artwork source is identified for them in the repository. Android launcher images are packaged as Android resources; the other listed assets are not Flutter APK assets. The new UI uses Flutter's built-in Material icons and in-code gradients; no third-party font or image is declared by `flutter_app/pubspec.yaml`.

## Open-source dependencies

The Flutter app's direct dependencies are declared in `flutter_app/pubspec.yaml` and locked in `flutter_app/pubspec.lock`: Flutter SDK/Material icons, `material_ui`, `cupertino_icons`, `universal_ble`, and `shared_preferences`. Development dependencies include `flutter_test` and `flutter_lints`. Their upstream package license notices remain applicable; consult the package metadata and license files distributed with the resolved packages. No dependency licenses are replaced or claimed by this document.

## Third-party names and trademarks

Overkill Solar, JK BMS, and XiaoXiang are names/trademarks associated with their respective owners. They are used here only to identify the historical visual references and JBD/XiaoXiang protocol ecosystem; this project does not claim affiliation or endorsement. The four app presets are now displayed as **Solar Night**, **Graphite**, **Classic Blue**, and **Modern Light**. The former JK-inspired preset was visual only; there is no JK protocol or hardware support. Internal persisted style identifiers remain for settings migration and are not a compatibility claim.

## Historical reference record

`audit/references/REFERENCE-INVENTORY.md` preserves textual provenance and inspection scope only. It no longer links to or distributes third-party screenshots/comparison images. No permission is inferred from historical inspection, and the root MIT license does not grant rights to third-party trademarks, art, fonts, or screenshots.
