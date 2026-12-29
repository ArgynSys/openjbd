# Proposed v2.0.1 Release Checklist

**Status:** Source preparation only. No v2.0.1 tag, release, or Android artifact has been created.

## Proposed release notes

OpenJBD v2.0.1 is a maintenance release focused on original visual assets and distribution hygiene.

- Replace bundled third-party UI artwork and extracted fonts with Flutter Material icons and in-code gradients.
- Keep all four visual presets, now labeled Solar Night, Graphite, Classic Blue, and Modern Light.
- Remove third-party reference screenshots, comparison images, and stale app screenshots from the current source tree.
- No JBD protocol, BLE, EEPROM, register, checksum, battery calculation, backup/import/export, or CLI behavior changes.
- Hardware compatibility remains limited to the models and test scope documented in `COMPATIBILITY.md`.

## Expected release artifacts

These filenames match `.github/workflows/build.yml`. New checksums must be recorded from the actual v2.0.1 artifacts; do not copy checksums or reuse binaries from v2.0.0.

| Artifact | Expected SHA-256 |
| --- | --- |
| `OpenJBD-Android.apk` | Pending signed v2.0.1 build |
| `OpenJBD-Linux.tar.gz` | Pending v2.0.1 build |
| `OpenJBD-Windows.zip` | Pending v2.0.1 build |

## Observed Android build configuration

| Component | Repository/current-host value |
| --- | --- |
| Flutter / Dart | 3.50.4 / 3.14.4 |
| Gradle wrapper | 9.5.0 |
| Android Gradle Plugin | 9.3.1 |
| Kotlin Gradle plugin | 2.4.20 |
| Flutter default compile SDK | 36 |
| Flutter default NDK | `28.2.13676358` |
| CI Java | Temurin 17 |
| Local Java | OpenJDK 27.0.1.1 |

The app does not pin an Android Build-Tools revision; AGP resolves the compatible version. The local host has no discoverable Android SDK, SDK platforms, Build-Tools, or `sdkmanager`.

## Release gates

- [ ] Review and merge the source cleanup before creating a release tag. The cleanup is on the local `release/v2.0.1` branch; GitHub `main` remains at `2d57e20610e3f99312716e7fb4032c9437aaf9f9`.
- [x] Bump `flutter_app/pubspec.yaml` from `2.0.0+2` to `2.0.1+3`.
- [ ] Build and test the Linux release from the reviewed source.
- [ ] Build the Windows release on the Windows CI runner; this Linux host cannot produce a Windows build.
- [ ] Provide the Android SDK and release runner toolchain: Java 17, SDK Platform 36, platform-tools, SDK Build-Tools resolved by AGP 9.3.1, and NDK `28.2.13676358`. Accept the Android SDK licenses and configure the SDK path.
- [ ] Ensure the intended existing release-keystore secrets are configured in GitHub Actions. Do not generate or substitute a key. Confirm the produced APK signer is exactly `6C:82:6A:B9:DF:C3:D4:A9:9F:0F:7E:55:B0:03:A7:1F:90:B5:4C:0B:64:91:E3:F2:1C:51:1A:BC:8B:35:95:C2`, the certificate fingerprint verified from the published v2.0.0 APK.
- [ ] Verify the new APK signature, compare its signer fingerprint, inspect its contents for the 20 retired runtime asset/font paths, and calculate its SHA-256.
- [ ] Inspect the Linux and Windows bundles for the same retired assets and calculate each artifact's SHA-256.
- [ ] Record all three new checksums in the release description and verify the release asset names before publication.
- [ ] Publish only after all platform builds, tests, signature checks, and content inspections pass.

## Current platform status and limitations

- **Linux:** a release build and retired-asset inspection passed on the cleaned source before the version bump. A v2.0.1 build has not yet been made.
- **Android:** **no v2.0.1 APK has been built.** Local build is blocked because Flutter cannot locate an Android SDK. `ANDROID_HOME` and `ANDROID_SDK_ROOT` are unset. The local JDK is 27.0.1.1 while CI pins Java 17. All local Android signing environment variables are unset.
- **Windows:** blocked locally because Flutter Windows builds require a Windows host. The configured CI job uses `windows-latest`.
- **Compatibility:** OpenJBD targets JBD / XiaoXiang protocol devices, not JK BMS protocol or hardware. Compatibility is not universal; see `COMPATIBILITY.md`.
- **Testing scope:** existing hardware records are read-only telemetry/UI checks for a 16-series `SP17S005P17S40A` BMS with firmware SW 3.8. EEPROM writes and service/hardware-control operations are not confirmed by that test record.

The Gradle release configuration falls back to debug signing when `ANDROID_KEYSTORE_PATH` is unset, and the workflow does not independently gate artifact upload on signer identity. Treat a successful CI job as insufficient evidence of release signing; verify the APK certificate before publication.

## v2.0.0 artifact reference — do not reuse for v2.0.1

These are checksums of the existing published artifacts, recorded only to distinguish them from the pending v2.0.1 outputs:

| v2.0.0 artifact | Size | SHA-256 |
| --- | ---: | --- |
| `OpenJBD-Android.apk` | 53,264,129 bytes | `d679ada57b172714674156c7012bae318e3d8a58b28fe796ba4d81c2112c0f6a` |
| `OpenJBD-Linux.tar.gz` | 11,633,898 bytes | `3f4a730c9869a75bb33ca86fe423ef39387466cc50cc05583f6d7c1a7d16afd3` |
| `OpenJBD-Windows.zip` | 13,860,479 bytes | `072682a1253c81356fc83029d4b05ad650883d22fa9cf753aee781ce9cc8f904` |

The published v2.0.0 APK and platform archives still contain the retired third-party assets. The v2.0.0 tag and its GitHub source archive also retain historical copies. This checklist does not alter or remove any existing release or history.
