import 'dart:async';
import 'dart:io' show Platform;
import 'dart:typed_data';
import 'package:universal_ble/universal_ble.dart';
import 'jbd_protocol.dart';

class JbdBleClient {
  String? _deviceId;
  String? _serviceUuid;
  String? _writeUuid;
  StreamSubscription<Uint8List>? _notifySub;
  StreamSubscription<bool>? _connSub;

  final List<int> _buf = [];
  int? _expectedLen;
  Completer<Uint8List>? _pending;
  Future<void> _queue = Future.value();

  final List<({String dir, String hex})> txRxLog = [];

  /// Called when the connected BMS disconnects unexpectedly.
  void Function()? onDisconnected;

  bool get isConnected => _deviceId != null && _writeUuid != null;
  String? get deviceId => _deviceId;

  /// Verifies runtime BLE permissions and checks Bluetooth adapter state.
  /// Returns `null` when ready to scan, or a user-facing error message.
  Future<String?> ensureReadyForScan() async {
    try {
      final has = await UniversalBle.hasPermissions();
      if (!has) {
        await UniversalBle.requestPermissions();
      }
    } catch (e) {
      return 'Bluetooth permission required. Please grant Nearby devices / Location permission in system settings.';
    }

    try {
      var state = await UniversalBle.getBluetoothAvailabilityState();
      if (state == AvailabilityState.poweredOff && Platform.isAndroid) {
        try {
          await UniversalBle.enableBluetooth();
          await Future.delayed(const Duration(milliseconds: 600));
          state = await UniversalBle.getBluetoothAvailabilityState();
        } catch (_) {}
      }
      if (state == AvailabilityState.poweredOff) {
        return 'Bluetooth is turned off. Turn it on and try scanning again.';
      }
      if (state == AvailabilityState.unauthorized) {
        return 'Bluetooth permission denied. Allow access in app settings.';
      }
      if (state == AvailabilityState.unsupported) {
        return 'Bluetooth Low Energy is not supported on this device.';
      }
    } catch (_) {
      // Desktop backends may transiently report unknown; proceed to startScan().
    }

    return null;
  }

  Future<bool> ensurePermissions() async {
    return (await ensureReadyForScan()) == null;
  }

  Future<void> connect(String deviceId) async {
    await disconnect();
    await UniversalBle.connect(deviceId);
    final services = await UniversalBle.discoverServices(deviceId);

    String? svcUuid;
    String? rUuid;
    String? wUuid;

    for (final s in services) {
      final u = s.uuid.toLowerCase();
      if (u == JbdProtocol.jbdServiceUuid || u.endsWith('ff00')) {
        svcUuid = s.uuid;
        for (final c in s.characteristics) {
          final cu = c.uuid.toLowerCase();
          if (cu == JbdProtocol.jbdReadUuid || cu.endsWith('ff01')) rUuid = c.uuid;
          if (cu == JbdProtocol.jbdWriteUuid || cu.endsWith('ff02')) wUuid = c.uuid;
        }
        break;
      } else if (u == JbdProtocol.altServiceUuid || u.endsWith('ffe0')) {
        svcUuid = s.uuid;
        for (final c in s.characteristics) {
          final cu = c.uuid.toLowerCase();
          if (cu == JbdProtocol.altCharUuid || cu.endsWith('ffe1')) {
            rUuid = c.uuid;
            wUuid = c.uuid;
          }
        }
        break;
      }
    }

    if (svcUuid == null || rUuid == null || wUuid == null) {
      try {
        await UniversalBle.disconnect(deviceId);
      } catch (_) {}
      throw StateError('JBD GATT service not found on this device');
    }

    _deviceId = deviceId;
    _serviceUuid = svcUuid;
    _writeUuid = wUuid;

    await UniversalBle.subscribeNotifications(deviceId, svcUuid, rUuid);
    _notifySub = UniversalBle.characteristicValueStream(deviceId, rUuid).listen(_onNotify);
    _connSub = UniversalBle.connectionStream(deviceId).listen((connected) {
      if (!connected && _deviceId == deviceId) {
        _clearConnectionState();
        onDisconnected?.call();
      }
    });
    await Future.delayed(const Duration(milliseconds: 250));
  }

  void _clearConnectionState() {
    _notifySub?.cancel();
    _notifySub = null;
    _connSub?.cancel();
    _connSub = null;
    _deviceId = null;
    _serviceUuid = null;
    _writeUuid = null;
    _buf.clear();
    _expectedLen = null;
    final p = _pending;
    _pending = null;
    if (p != null && !p.isCompleted) {
      p.completeError(StateError('Disconnected'));
    }
  }

  void _onNotify(Uint8List data) {
    final p = _pending;
    if (p == null || p.isCompleted || data.isEmpty) return;
    if (_buf.isEmpty && data[0] != 0xDD) return;
    _buf.addAll(data);
    if (_buf.length >= 4 && _expectedLen == null) {
      _expectedLen = 7 + (_buf[3] & 0xFF);
    }
    final exp = _expectedLen;
    if (exp != null && _buf.length >= exp) {
      final frame = Uint8List.fromList(_buf.sublist(0, exp));
      _buf.clear();
      _expectedLen = null;
      p.complete(frame);
    }
  }

  Future<Uint8List> sendRaw(Uint8List frame) {
    final completer = Completer<Uint8List>();
    _queue = _queue.then((_) async {
      final dev = _deviceId;
      final svc = _serviceUuid;
      final w = _writeUuid;
      if (dev == null || svc == null || w == null) {
        throw StateError('Not connected');
      }
      _buf.clear();
      _expectedLen = null;
      final p = Completer<Uint8List>();
      _pending = p;
      _log('TX', frame);
      try {
        await UniversalBle.write(dev, svc, w, frame, withoutResponse: true);
      } catch (_) {
        // Some JBD clones / Android stacks require write-with-response.
        await UniversalBle.write(dev, svc, w, frame, withoutResponse: false);
      }
      final rx = await p.future.timeout(const Duration(seconds: 3));
      _log('RX', rx);
      completer.complete(rx);
    }).catchError((Object e, StackTrace st) {
      if (!completer.isCompleted) completer.completeError(e, st);
    });
    return completer.future;
  }

  void _log(String dir, Uint8List data) {
    final hex = data.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
    txRxLog.add((dir: dir, hex: hex));
    if (txRxLog.length > 200) txRxLog.removeAt(0);
  }

  Future<Uint8List> request(int rwMode, int cmd, [List<int> payload = const []]) async {
    final raw = await sendRaw(JbdProtocol.buildFrame(rwMode, cmd, payload));
    final res = JbdProtocol.verifyResponse(raw);
    if (res.cmd != cmd) throw StateError('Unexpected cmd ${res.cmd}');
    if (res.status != 0) throw StateError('BMS error status ${res.status}');
    return res.payload;
  }

  Future<({BasicInfo basic, List<double> cells, String? hw})> readSnapshot() async {
    final basicRaw = await request(0xA5, 0x03);
    final cellsRaw = await request(0xA5, 0x04);
    String? hw;
    try {
      final hwRaw = await request(0xA5, 0x05);
      hw = String.fromCharCodes(hwRaw.where((b) => b >= 32 && b < 127)).trim();
    } catch (_) {}
    return (
      basic: JbdProtocol.parseBasicInfo(basicRaw),
      cells: JbdProtocol.parseCells(cellsRaw),
      hw: hw,
    );
  }

  Future<Map<int, int>> readEeprom() async {
    final rawRegs = <int, int>{};
    for (final (start, count) in JbdProtocol.eepromBatches) {
      final resp = await request(0xA5, 0xFA, [(start >> 8) & 0xFF, start & 0xFF, count]);
      if (resp.length >= 3 + count * 2) {
        for (var i = 0; i < count; i++) {
          final hi = resp[3 + i * 2] & 0xFF;
          final lo = resp[3 + i * 2 + 1] & 0xFF;
          rawRegs[start + i] = (hi << 8) | lo;
        }
      }
    }
    return rawRegs;
  }

  Future<void> writeEeprom(Map<int, int> updates) async {
    if (updates.isEmpty) return;
    await request(0x5A, 0x00, [0x56, 0x78]);
    try {
      for (final e in updates.entries) {
        await request(0x5A, 0xFA, [
          (e.key >> 8) & 0xFF,
          e.key & 0xFF,
          0x01,
          (e.value >> 8) & 0xFF,
          e.value & 0xFF,
        ]);
      }
    } finally {
      await request(0x5A, 0x01, [0x28, 0x28]);
    }
  }

  Future<void> setMosfet(bool isCharge, bool enable) async {
    await request(0x5A, 0xFB, [isCharge ? 1 : 0, enable ? 0 : 1]);
  }

  Future<void> sendControl(String action) async {
    const payloads = <String, List<int>>{
      'reset_capacity': [0x01, 0x00],
      'clear_record': [0x02, 0x00],
      'reboot': [0x03, 0x00],
      'clear_protection': [0x04, 0x00],
      'sleep': [0x05, 0x00],
      'open_balance': [0x07, 0x00],
    };
    final p = payloads[action];
    if (p == null) throw ArgumentError('Unknown action: $action');
    await request(0x5A, 0x0A, p);
  }

  Future<void> disconnect() async {
    final dev = _deviceId;
    _clearConnectionState();
    if (dev != null) {
      try {
        await UniversalBle.disconnect(dev);
      } catch (_) {}
    }
  }
}
