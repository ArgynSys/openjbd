import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:universal_ble/universal_ble.dart';
import 'app_state.dart';
import 'jbd_ble.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';
import 'jk_bms_ui.dart';
import 'overkill_ui.dart';
import 'xiaoxiang_classic_ui.dart';
import 'xiaoxiang_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const OpenJbdApp());
}

class OpenJbdApp extends StatefulWidget {
  const OpenJbdApp({super.key});

  @override
  State<OpenJbdApp> createState() => _OpenJbdAppState();
}

class _OpenJbdAppState extends State<OpenJbdApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final JbdBleClient _ble = JbdBleClient();
  AppStyle _style = AppStyle.overkill;
  String _lang = _detectInitialLang();

  final List<BleDevice> _devices = [];
  String? _selectedDeviceId;
  String? _lastDeviceId;
  String? _lastDeviceName;
  bool _autoReconnectAttempted = false;
  bool _autoReconnectSuppressed = false;
  DateTime? _lastBackAt;
  bool _scanning = false;
  bool _busy = false;
  String _statusMsg = '';

  StreamSubscription<BleDevice>? _scanSub;
  Timer? _scanTimeoutTimer;
  Timer? _pollTimer;

  BasicInfo? _basic;
  List<double> _cells = [];
  String? _hw;
  double? _sessionMaxV;
  double? _sessionMinV;
  double? _sessionMaxChgA;
  double? _sessionMaxDsgA;

  Map<int, int> _rawEeprom = {};
  final Map<int, int> _dirtyRegs = {};
  final Map<int, TextEditingController> _regControllers = {};
  final TextEditingController _rawHexCtrl = TextEditingController();

  static String _detectInitialLang() {
    final code = PlatformDispatcher.instance.locale.languageCode.toLowerCase();
    if (code.startsWith('ru')) return 'ru';
    if (code.startsWith('zh')) return 'zh';
    if (code.startsWith('en')) return 'en';
    return 'ru';
  }

  static SystemUiOverlayStyle _overlayStyleFor(AppStyle style) {
    return switch (style) {
      AppStyle.overkill => const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFF000000),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      AppStyle.jkBms => const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFF333333),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      AppStyle.xiaoxiangClassic => const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFF0D4A8C),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      AppStyle.xiaoxiang => const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFFFFFFFF),
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
    };
  }

  void _showNotice(String msg, {bool isError = false}) {
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? const Color(0xFFB3261E) : const Color(0xFF263238),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: isError ? 4 : 2),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _statusMsg = JbdI18n.tr(_lang, 'tap_scan');
    _ble.onDisconnected = _handleUnexpectedDisconnect;
    SystemChrome.setSystemUIOverlayStyle(_overlayStyleFor(_style));
    _loadPrefs();
  }

  void _handleUnexpectedDisconnect() {
    _pollTimer?.cancel();
    if (!mounted) return;
    final msg = JbdI18n.tr(_lang, 'disconnected');
    setState(() {
      _basic = null;
      _cells = [];
      _hw = null;
      _busy = false;
      _statusMsg = msg;
    });
    _showNotice(msg, isError: true);
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStyle = prefs.getString('ui_style');
      final savedLang = prefs.getString('ui_lang');
      final savedDeviceId = prefs.getString('last_bms_id');
      final savedDeviceName = prefs.getString('last_bms_name');
      if (!mounted) return;
      setState(() {
        if (savedStyle != null) {
          _style = AppStyle.values.firstWhere(
            (e) => e.name == savedStyle,
            orElse: () => _style,
          );
        }
        if (savedLang != null && const {'ru', 'en', 'zh'}.contains(savedLang)) {
          _lang = savedLang;
          _statusMsg = JbdI18n.tr(_lang, 'tap_scan');
        }
        if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
          _lastDeviceId = savedDeviceId;
          _lastDeviceName = savedDeviceName;
          _selectedDeviceId ??= savedDeviceId;
        }
      });
      SystemChrome.setSystemUIOverlayStyle(_overlayStyleFor(_style));
      if (_lastDeviceId != null && !_autoReconnectAttempted) {
        _autoReconnectAttempted = true;
        unawaited(_tryAutoConnect(_lastDeviceId!));
      }
    } catch (_) {}
  }

  Future<void> _saveLastDevice(String deviceId, String? name) async {
    _lastDeviceId = deviceId;
    if (name != null && name.trim().isNotEmpty) {
      _lastDeviceName = name.trim();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_bms_id', deviceId);
      if (_lastDeviceName != null && _lastDeviceName!.isNotEmpty) {
        await prefs.setString('last_bms_name', _lastDeviceName!);
      }
    } catch (_) {}
  }

  Future<void> _tryAutoConnect(String targetId) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted || _ble.isConnected || _autoReconnectSuppressed || _scanning) return;

    final readinessError = await _ble.ensureReadyForScan();
    if (!mounted || readinessError != null || _ble.isConnected || _autoReconnectSuppressed) {
      return;
    }

    var matched = false;
    await _scanSub?.cancel();
    _scanSub = UniversalBle.scanStream.listen(
      (dev) {
        if (!mounted || _ble.isConnected || _autoReconnectSuppressed) return;
        final existingIdx = _devices.indexWhere((d) => d.deviceId == dev.deviceId);
        if (existingIdx < 0 && (_isJbdDevice(dev) || (dev.name?.trim().isNotEmpty ?? false))) {
          setState(() {
            _devices.add(dev);
            _sortDevices();
          });
        }
        if (!matched && dev.deviceId == targetId) {
          matched = true;
          unawaited(_connectDevice(targetId, isAuto: true));
        }
      },
      onError: (_) {},
    );

    try {
      if (mounted) setState(() => _scanning = true);
      await UniversalBle.startScan();
      _scanTimeoutTimer?.cancel();
      _scanTimeoutTimer = Timer(const Duration(seconds: 6), () {
        if (_scanning && !matched) {
          _stopScan(statusText: JbdI18n.tr(_lang, 'tap_scan'));
        }
      });
    } catch (_) {
      if (mounted) setState(() => _scanning = false);
    }
  }

  void _handleRootBack() {
    final now = DateTime.now();
    if (_lastBackAt != null && now.difference(_lastBackAt!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackAt = now;
    _showNotice(JbdI18n.tr(_lang, 'press_back_again'));
  }

  Future<void> _setStyle(AppStyle s) async {
    setState(() => _style = s);
    SystemChrome.setSystemUIOverlayStyle(_overlayStyleFor(s));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ui_style', s.name);
    } catch (_) {}
  }

  Future<void> _setLang(String l) async {
    setState(() {
      _lang = l;
      if (!_ble.isConnected && _devices.isEmpty) {
        _statusMsg = JbdI18n.tr(_lang, 'tap_scan');
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ui_lang', l);
    } catch (_) {}
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _scanTimeoutTimer?.cancel();
    _scanSub?.cancel();
    _ble.onDisconnected = null;
    _ble.disconnect();
    _rawHexCtrl.dispose();
    for (final c in _regControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  static bool _isJbdDevice(BleDevice dev) {
    final matchesService = dev.services.any((u) {
      final low = u.toLowerCase();
      return low.contains('ff00') || low.contains('ffe0');
    });
    if (matchesService) return true;
    final n = (dev.name ?? '').toLowerCase();
    return n.contains('jbd') || n.contains('xiaoxiang') || n.contains('sp') || n.contains('bms');
  }

  Future<void> _stopScan({String? statusText}) async {
    _scanTimeoutTimer?.cancel();
    _scanTimeoutTimer = null;
    try {
      await UniversalBle.stopScan();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _statusMsg = statusText ?? 'Found ${_devices.length} device(s)';
    });
  }

  Future<void> _toggleScan() async {
    if (_scanning) {
      await _stopScan();
      return;
    }

    final readinessError = await _ble.ensureReadyForScan();
    if (!mounted) return;
    if (readinessError != null) {
      setState(() {
        _scanning = false;
        _statusMsg = readinessError;
      });
      _showNotice(readinessError, isError: true);
      return;
    }

    setState(() {
      _devices.clear();
      _scanning = true;
      _statusMsg = 'Scanning BLE...';
    });

    await _scanSub?.cancel();
    _scanSub = UniversalBle.scanStream.listen(
      (dev) {
        if (!mounted) return;
        final isJbd = _isJbdDevice(dev);
        final hasName = dev.name?.trim().isNotEmpty ?? false;
        if (!isJbd && !hasName) return;

        final existingIdx = _devices.indexWhere((d) => d.deviceId == dev.deviceId);
        if (existingIdx >= 0) {
          final prev = _devices[existingIdx];
          final betterName = (dev.name?.trim().isNotEmpty ?? false) ? dev.name : prev.name;
          if (betterName != prev.name || dev.rssi != prev.rssi || dev.services.length > prev.services.length) {
            setState(() {
              _devices[existingIdx] = dev;
              _sortDevices();
            });
          }
          return;
        }

        setState(() {
          _devices.add(dev);
          _sortDevices();
          _selectedDeviceId ??= dev.deviceId;
          _statusMsg = 'Scanning... found ${_devices.length}';
        });
      },
      onError: (Object e) {
        if (!mounted) return;
        final msg = 'Scan error: $e';
        setState(() {
          _scanning = false;
          _statusMsg = msg;
        });
        _showNotice(msg, isError: true);
      },
    );

    try {
      await UniversalBle.startScan();
      _scanTimeoutTimer?.cancel();
      _scanTimeoutTimer = Timer(const Duration(seconds: 15), () {
        if (_scanning) _stopScan();
      });
    } catch (e) {
      if (!mounted) return;
      final msg = 'Scan error: $e';
      setState(() {
        _scanning = false;
        _statusMsg = msg;
      });
      _showNotice(msg, isError: true);
    }
  }

  void _sortDevices() {
    _devices.sort((a, b) {
      if (_lastDeviceId != null) {
        final al = a.deviceId == _lastDeviceId ? 0 : 1;
        final bl = b.deviceId == _lastDeviceId ? 0 : 1;
        if (al != bl) return al - bl;
      }
      final aj = _isJbdDevice(a) ? 0 : 1;
      final bj = _isJbdDevice(b) ? 0 : 1;
      if (aj != bj) return aj - bj;
      return (b.rssi ?? -999).compareTo(a.rssi ?? -999);
    });
  }

  Future<void> _connectDevice(String deviceId, {bool isAuto = false}) async {
    _autoReconnectSuppressed = false;
    if (_scanning) {
      _scanTimeoutTimer?.cancel();
      _scanTimeoutTimer = null;
      try {
        await UniversalBle.stopScan();
      } catch (_) {}
      _scanning = false;
    }
    setState(() {
      _selectedDeviceId = deviceId;
      _busy = true;
      _statusMsg = 'Connecting to $deviceId...';
    });
    try {
      await _ble.connect(deviceId);
      await _refreshSnapshot();
      String? advName;
      for (final d in _devices) {
        if (d.deviceId == deviceId) {
          advName = d.name;
          break;
        }
      }
      await _saveLastDevice(deviceId, _hw ?? advName);
      _pollTimer?.cancel();
      _pollTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
        if (!_busy && _ble.isConnected) _refreshSnapshot();
      });
      final msg = '${JbdI18n.tr(_lang, 'connected')}: $deviceId';
      setState(() => _statusMsg = msg);
      if (!isAuto) _showNotice(msg);
    } catch (e) {
      final msg = 'Connect failed: $e';
      setState(() => _statusMsg = msg);
      if (!isAuto) _showNotice(msg, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    _autoReconnectSuppressed = true;
    _pollTimer?.cancel();
    await _ble.disconnect();
    setState(() {
      _basic = null;
      _cells = [];
      _hw = null;
      _statusMsg = JbdI18n.tr(_lang, 'disconnected');
    });
  }

  Future<void> _refreshSnapshot() async {
    try {
      final snap = await _ble.readSnapshot();
      if (!mounted) return;
      final b = snap.basic;
      setState(() {
        _basic = b;
        _cells = snap.cells;
        _hw = snap.hw;
        if (_sessionMaxV == null || b.voltageV > _sessionMaxV!) _sessionMaxV = b.voltageV;
        if (_sessionMinV == null || b.voltageV < _sessionMinV!) _sessionMinV = b.voltageV;
        if (b.currentA >= 0 && (_sessionMaxChgA == null || b.currentA > _sessionMaxChgA!)) {
          _sessionMaxChgA = b.currentA;
        }
        if (b.currentA < 0 && (_sessionMaxDsgA == null || b.currentA < _sessionMaxDsgA!)) {
          _sessionMaxDsgA = b.currentA;
        }
      });
    } catch (_) {}
  }

  Future<void> _toggleMos(bool isCharge, bool val) async {
    setState(() => _busy = true);
    try {
      await _ble.setMosfet(isCharge, val);
      await _refreshSnapshot();
    } catch (e) {
      final msg = 'MOSFET error: $e';
      setState(() => _statusMsg = msg);
      _showNotice(msg, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _resetSession() {
    setState(() {
      _sessionMaxV = _basic?.voltageV;
      _sessionMinV = _basic?.voltageV;
      _sessionMaxChgA = null;
      _sessionMaxDsgA = null;
    });
  }

  Future<void> _readEeprom() async {
    if (!_ble.isConnected) return;
    setState(() {
      _busy = true;
      _statusMsg = 'Reading EEPROM...';
    });
    try {
      final regs = await _ble.readEeprom();
      if (!mounted) return;
      for (final c in _regControllers.values) {
        c.dispose();
      }
      _regControllers.clear();
      _dirtyRegs.clear();
      for (final r in JbdProtocol.eepromRegisters) {
        final raw = regs[r.reg];
        if (raw != null && r.section != 'Flags') {
          final val = JbdProtocol.decodeRegister(r, raw);
          final txt = r.step >= 1 ? val.round().toString() : val.toStringAsFixed(r.step < 0.1 ? 2 : 1);
          _regControllers[r.reg] = TextEditingController(text: txt);
        }
      }
      setState(() {
        _rawEeprom = regs;
        _statusMsg = 'Loaded ${regs.length} EEPROM registers';
      });
    } catch (e) {
      setState(() => _statusMsg = 'EEPROM read error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _writeEeprom() async {
    if (_dirtyRegs.isEmpty) return;
    final ctx = _navKey.currentContext;
    if (ctx != null) {
      final changes = <String>[];
      for (final e in _dirtyRegs.entries) {
        final r = JbdProtocol.eepromRegisters.where((x) => x.reg == e.key).firstOrNull;
        if (r != null) {
          final oldRaw = _rawEeprom[e.key];
          final oldStr = oldRaw == null ? '?' : JbdProtocol.decodeRegister(r, oldRaw).toString();
          final newStr = JbdProtocol.decodeRegister(r, e.value).toString();
          final hex = '0x${r.reg.toRadixString(16).toUpperCase().padLeft(2, '0')}';
          changes.add('$hex ${r.key}: $oldStr → $newStr ${r.unit}');
        } else {
          changes.add('0x${e.key.toRadixString(16).toUpperCase()}: ${_rawEeprom[e.key]} → ${e.value}');
        }
      }
      final confirmed = await showDialog<bool>(
        context: ctx,
        builder: (dctx) => AlertDialog(
          backgroundColor: const Color(0xFF171A1F),
          title: Text(
            JbdI18n.tr(_lang, 'confirm_save').replaceFirst('%d', '${_dirtyRegs.length}'),
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Text(
                changes.join('\n'),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFFD4B800)),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dctx, false), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE53935), foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(dctx, true),
              child: Text(JbdI18n.tr(_lang, 'save_eeprom')),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    setState(() => _busy = true);
    try {
      await _ble.writeEeprom(Map.of(_dirtyRegs));
      if (!mounted) return;
      await _readEeprom();
      final msg = JbdI18n.tr(_lang, 'saved_ok');
      setState(() => _statusMsg = msg);
      _showNotice(msg);
    } catch (e) {
      final msg = 'EEPROM write error: $e';
      setState(() => _statusMsg = msg);
      _showNotice(msg, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _backupFilePath() {
    final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'] ?? '.';
    return '$home${Platform.pathSeparator}openjbd_backup.json';
  }

  void _exportConfig() {
    final ctx = _navKey.currentContext;
    if (ctx == null) return;
    final map = <String, dynamic>{
      'hw': _hw,
      'sw': _basic?.swVersion,
      'registers': {
        for (final r in JbdProtocol.eepromRegisters)
          if (_dirtyRegs.containsKey(r.reg) || _rawEeprom.containsKey(r.reg))
            r.key: JbdProtocol.decodeRegister(r, _dirtyRegs[r.reg] ?? _rawEeprom[r.reg]!),
      },
    };
    final pretty = const JsonEncoder.withIndent('  ').convert(map);
    showDialog<void>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        backgroundColor: const Color(0xFF171A1F),
        title: Text(JbdI18n.tr(_lang, 'export_backup'), style: const TextStyle(color: Colors.white)),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: SelectableText(
              pretty,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFF6FD966)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: pretty));
              setState(() => _statusMsg = 'Config JSON copied to clipboard');
              Navigator.pop(dctx);
            },
            child: Text(JbdI18n.tr(_lang, 'copy')),
          ),
          if (!Platform.isAndroid && !Platform.isIOS)
            FilledButton(
              onPressed: () {
                try {
                  final path = _backupFilePath();
                  File(path).writeAsStringSync(pretty);
                  setState(() => _statusMsg = 'Saved: $path');
                } catch (e) {
                  setState(() => _statusMsg = 'Save error: $e');
                }
                Navigator.pop(dctx);
              },
              child: const Text('Save ~/openjbd_backup.json'),
            ),
          TextButton(onPressed: () => Navigator.pop(dctx), child: Text(JbdI18n.tr(_lang, 'close'))),
        ],
      ),
    );
  }

  void _importConfig() {
    final ctx = _navKey.currentContext;
    if (ctx == null) return;
    final textCtrl = TextEditingController();
    if (!Platform.isAndroid && !Platform.isIOS) {
      try {
        final f = File(_backupFilePath());
        if (f.existsSync()) textCtrl.text = f.readAsStringSync();
      } catch (_) {}
    }

    String? errorMsg;
    showDialog<void>(
      context: ctx,
      builder: (dctx) => StatefulBuilder(
        builder: (dctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF171A1F),
          title: Text(JbdI18n.tr(_lang, 'import_backup'), style: const TextStyle(color: Colors.white)),
          content: SizedBox(
            width: 480,
            child: TextField(
              controller: textCtrl,
              maxLines: 12,
              onChanged: (_) {
                if (errorMsg != null) setDialogState(() => errorMsg = null);
              },
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.white),
              decoration: InputDecoration(
                hintText: '{"registers": {"cell_ovp_mv": 4180}}',
                errorText: errorMsg,
                errorMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dctx), child: Text(JbdI18n.tr(_lang, 'cancel'))),
            FilledButton(
              onPressed: () {
                try {
                  final decoded = jsonDecode(textCtrl.text) as Map<String, dynamic>;
                  final regsMap = (decoded['registers'] as Map<String, dynamic>?) ?? decoded;
                  var applied = 0;
                  setState(() {
                    for (final r in JbdProtocol.eepromRegisters) {
                      final v = regsMap[r.key];
                      if (v is num && v >= r.minVal && v <= r.maxVal) {
                        final enc = JbdProtocol.encodeRegister(r, v.toDouble());
                        if (enc != _rawEeprom[r.reg]) {
                          _dirtyRegs[r.reg] = enc;
                        } else {
                          _dirtyRegs.remove(r.reg);
                        }
                        if (r.section != 'Flags') {
                          final txt = r.step >= 1
                              ? v.round().toString()
                              : v.toDouble().toStringAsFixed(r.step < 0.1 ? 2 : 1);
                          final existing = _regControllers[r.reg];
                          if (existing != null) {
                            existing.text = txt;
                          } else {
                            _regControllers[r.reg] = TextEditingController(text: txt);
                          }
                        }
                        applied++;
                      }
                    }
                    _statusMsg = 'Imported $applied register(s) (review & Save to BMS)';
                  });
                  _showNotice('Imported $applied register(s) (review & Save to BMS)');
                  Navigator.pop(dctx);
                } catch (e) {
                  final msg = 'Invalid JSON: $e';
                  setState(() => _statusMsg = 'Import error: $e');
                  setDialogState(() => errorMsg = msg);
                }
              },
              child: Text(JbdI18n.tr(_lang, 'apply')),
            ),
          ],
        ),
      ),
    ).whenComplete(textCtrl.dispose);
  }

  void _onRegEdited(int reg, int rawVal) {
    setState(() {
      if (rawVal != _rawEeprom[reg]) {
        _dirtyRegs[reg] = rawVal;
      } else {
        _dirtyRegs.remove(reg);
      }
    });
  }

  Future<void> _sendControl(String action) async {
    if (!_ble.isConnected) return;
    setState(() => _busy = true);
    try {
      await _ble.sendControl(action);
      await _refreshSnapshot();
      setState(() => _statusMsg = 'Sent: $action');
    } catch (e) {
      setState(() => _statusMsg = 'Control error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendRawHex() async {
    if (!_ble.isConnected) return;
    final parts = _rawHexCtrl.text.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return;
    try {
      final bytes = Uint8List.fromList(parts.map((h) => int.parse(h, radix: 16)).toList());
      final rx = await _ble.sendRaw(bytes);
      setState(() {
        _statusMsg = 'RX: ${rx.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}';
      });
    } catch (e) {
      setState(() => _statusMsg = 'Raw error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = BmsController(
      ble: _ble,
      lang: _lang,
      style: _style,
      devices: _devices,
      selectedDeviceId: _selectedDeviceId,
      lastDeviceId: _lastDeviceId,
      lastDeviceName: _lastDeviceName,
      scanning: _scanning,
      busy: _busy,
      statusMsg: _statusMsg,
      basic: _basic,
      cells: _cells,
      hw: _hw,
      sessionMaxV: _sessionMaxV,
      sessionMinV: _sessionMinV,
      sessionMaxChgA: _sessionMaxChgA,
      sessionMaxDsgA: _sessionMaxDsgA,
      rawEeprom: _rawEeprom,
      dirtyRegs: _dirtyRegs,
      regControllers: _regControllers,
      rawHexCtrl: _rawHexCtrl,
      onToggleScan: _toggleScan,
      onConnectDevice: _connectDevice,
      onDisconnect: _disconnect,
      onToggleMos: _toggleMos,
      onResetSession: _resetSession,
      onReadEeprom: _readEeprom,
      onWriteEeprom: _writeEeprom,
      onExportConfig: _exportConfig,
      onImportConfig: _importConfig,
      onRegEdited: _onRegEdited,
      onSendControl: _sendControl,
      onSendRawHex: _sendRawHex,
      onLangChanged: _setLang,
      onStyleChanged: _setStyle,
      onRootBack: _handleRootBack,
    );

    return MaterialApp(
      navigatorKey: _navKey,
      scaffoldMessengerKey: _messengerKey,
      title: 'OpenJBD',
      debugShowCheckedModeBanner: false,
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyleFor(_style),
        child: switch (_style) {
          AppStyle.overkill => OverkillShell(ctrl: ctrl),
          AppStyle.jkBms => JkBmsShell(ctrl: ctrl),
          AppStyle.xiaoxiang => XiaoXiangShell(ctrl: ctrl),
          AppStyle.xiaoxiangClassic => XiaoXiangClassicShell(ctrl: ctrl),
        },
      ),
    );
  }
}
