import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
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
  runApp(const OpenJbdApp());
}

class OpenJbdApp extends StatefulWidget {
  const OpenJbdApp({super.key});

  @override
  State<OpenJbdApp> createState() => _OpenJbdAppState();
}

class _OpenJbdAppState extends State<OpenJbdApp> {
  final JbdBleClient _ble = JbdBleClient();
  AppStyle _style = AppStyle.overkill;
  String _lang = 'ru';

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

  @override
  void initState() {
    super.initState();
    _statusMsg = JbdI18n.tr(_lang, 'tap_scan');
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
      onRegEdited: _onRegEdited,
      onSendControl: _sendControl,
      onSendRawHex: _sendRawHex,
      onLangChanged: (l) => setState(() => _lang = l),
      onStyleChanged: (s) => setState(() => _style = s),
    );

    return MaterialApp(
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
