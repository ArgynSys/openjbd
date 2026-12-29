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
  runApp(const OpenJbdApp());
}

class OpenJbdApp extends StatefulWidget {
  const OpenJbdApp({super.key});

  @override
  State<OpenJbdApp> createState() => _OpenJbdAppState();
}

class _OpenJbdAppState extends State<OpenJbdApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final JbdBleClient _ble = JbdBleClient();
  AppStyle _style = AppStyle.overkill;
  String _lang = _detectInitialLang();

  final List<BleDevice> _devices = [];
  String? _selectedDeviceId;
  bool _scanning = false;
  bool _busy = false;
  String _statusMsg = '';

  StreamSubscription<BleDevice>? _scanSub;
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

  @override
  void initState() {
    super.initState();
    _statusMsg = JbdI18n.tr(_lang, 'tap_scan');
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStyle = prefs.getString('ui_style');
      final savedLang = prefs.getString('ui_lang');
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
      });
    } catch (_) {}
  }

  Future<void> _setStyle(AppStyle s) async {
    setState(() => _style = s);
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
    _scanSub?.cancel();
    _ble.disconnect();
    _rawHexCtrl.dispose();
    for (final c in _regControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _toggleScan() async {
    if (_scanning) {
      try {
        await UniversalBle.stopScan();
      } catch (_) {}
      setState(() {
        _scanning = false;
        _statusMsg = 'Found ${_devices.length} device(s)';
      });
      return;
    }

    await _ble.ensurePermissions();
    setState(() {
      _devices.clear();
      _scanning = true;
      _statusMsg = 'Scanning BLE...';
    });
    _scanSub?.cancel();
    _scanSub = UniversalBle.scanStream.listen((dev) {
      if (_devices.any((d) => d.deviceId == dev.deviceId)) return;
      final isJbd = dev.services.any((u) {
        final low = u.toLowerCase();
        return low.contains('ff00') || low.contains('ffe0');
      });
      if (isJbd || (dev.name?.isNotEmpty ?? false)) {
        setState(() {
          _devices.add(dev);
          _selectedDeviceId ??= dev.deviceId;
        });
      }
    });
    try {
      await UniversalBle.startScan();
    } catch (e) {
      setState(() => _statusMsg = 'Scan error: $e');
    }
  }

  Future<void> _connectDevice(String deviceId) async {
    if (_scanning) {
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
      _pollTimer?.cancel();
      _pollTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
        if (!_busy && _ble.isConnected) _refreshSnapshot();
      });
      setState(() => _statusMsg = '${JbdI18n.tr(_lang, 'connected')}: $deviceId');
    } catch (e) {
      setState(() => _statusMsg = 'Connect failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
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
      setState(() => _statusMsg = 'MOSFET error: $e');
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
    setState(() => _busy = true);
    try {
      await _ble.writeEeprom(Map.of(_dirtyRegs));
      if (!mounted) return;
      await _readEeprom();
      setState(() => _statusMsg = JbdI18n.tr(_lang, 'saved_ok'));
    } catch (e) {
      setState(() => _statusMsg = 'EEPROM write error: $e');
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
            child: const Text('Copy'),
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
          TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('Close')),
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

    showDialog<void>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        backgroundColor: const Color(0xFF171A1F),
        title: Text(JbdI18n.tr(_lang, 'import_backup'), style: const TextStyle(color: Colors.white)),
        content: SizedBox(
          width: 480,
          child: TextField(
            controller: textCtrl,
            maxLines: 12,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.white),
            decoration: const InputDecoration(
              hintText: '{"registers": {"cell_ovp_mv": 4180}}',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('Cancel')),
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
                Navigator.pop(dctx);
              } catch (e) {
                setState(() => _statusMsg = 'Import error: $e');
              }
            },
            child: const Text('Apply'),
          ),
        ],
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
    );

    return MaterialApp(
      navigatorKey: _navKey,
      title: 'OpenJBD',
      debugShowCheckedModeBanner: false,
      home: switch (_style) {
        AppStyle.overkill => OverkillShell(ctrl: ctrl),
        AppStyle.jkBms => JkBmsShell(ctrl: ctrl),
        AppStyle.xiaoxiang => XiaoXiangShell(ctrl: ctrl),
        AppStyle.xiaoxiangClassic => XiaoXiangClassicShell(ctrl: ctrl),
      },
    );
  }
}
