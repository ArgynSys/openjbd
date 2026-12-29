import 'dart:typed_data';

class JbdProtocol {
  static const String jbdServiceUuid = '0000ff00-0000-1000-8000-00805f9b34fb';
  static const String jbdReadUuid = '0000ff01-0000-1000-8000-00805f9b34fb';
  static const String jbdWriteUuid = '0000ff02-0000-1000-8000-00805f9b34fb';

  static const String altServiceUuid = '0000ffe0-0000-1000-8000-00805f9b34fb';
  static const String altCharUuid = '0000ffe1-0000-1000-8000-00805f9b34fb';

  static const List<String> protectionNames = [
    'Cell Overvoltage',
    'Cell Undervoltage',
    'Pack Overvoltage',
    'Pack Undervoltage',
    'Charge Overtemp',
    'Charge Lowtemp',
    'Discharge Overtemp',
    'Discharge Lowtemp',
    'Charge Overcurrent',
    'Discharge Overcurrent',
    'Short Circuit',
    'IC Error',
    'Software Lock MOS',
  ];

  static int calcRequestCrc(int cmd, List<int> payload) {
    final sum = payload.fold<int>(0, (a, b) => a + (b & 0xFF)) + payload.length + (cmd & 0xFF);
    return (~sum + 1) & 0xFFFF;
  }

  static int calcResponseCrc(int status, List<int> payload) {
    final sum = payload.fold<int>(0, (a, b) => a + (b & 0xFF)) + payload.length + (status & 0xFF);
    return (~sum + 1) & 0xFFFF;
  }

  static Uint8List buildFrame(int rwMode, int cmd, [List<int> payload = const []]) {
    final crc = calcRequestCrc(cmd, payload);
    final out = Uint8List(7 + payload.length);
    out[0] = 0xDD;
    out[1] = rwMode & 0xFF;
    out[2] = cmd & 0xFF;
    out[3] = payload.length & 0xFF;
    for (var i = 0; i < payload.length; i++) {
      out[4 + i] = payload[i] & 0xFF;
    }
    out[4 + payload.length] = (crc >> 8) & 0xFF;
    out[5 + payload.length] = crc & 0xFF;
    out[6 + payload.length] = 0x77;
    return out;
  }

  static ({int cmd, int status, Uint8List payload}) verifyResponse(Uint8List frame) {
    if (frame.length < 7 || frame[0] != 0xDD || frame.last != 0x77) {
      throw FormatException('Invalid JBD frame');
    }
    final cmd = frame[1] & 0xFF;
    final status = frame[2] & 0xFF;
    final len = frame[3] & 0xFF;
    if (frame.length != 7 + len) {
      throw FormatException('Length mismatch: expected ${7 + len}, got ${frame.length}');
    }
    final payload = frame.sublist(4, 4 + len);
    final expected = calcResponseCrc(status, payload);
    final actual = ((frame[4 + len] & 0xFF) << 8) | (frame[5 + len] & 0xFF);
    if (expected != actual) {
      throw FormatException('CRC mismatch');
    }
    return (cmd: cmd, status: status, payload: payload);
  }

  static BasicInfo parseBasicInfo(Uint8List p) {
    if (p.length < 23) throw FormatException('Basic info too short: ${p.length}');
    final bd = ByteData.sublistView(p);
    final vRaw = bd.getUint16(0, Endian.big);
    final cRaw = bd.getInt16(2, Endian.big);
    final remRaw = bd.getUint16(4, Endian.big);
    final nomRaw = bd.getUint16(6, Endian.big);
    final cycles = bd.getUint16(8, Endian.big);
    final dateRaw = bd.getUint16(10, Endian.big);
    final balLow = bd.getUint16(12, Endian.big);
    final balHigh = bd.getUint16(14, Endian.big);
    final protRaw = bd.getUint16(16, Endian.big);
    final swRaw = p[18] & 0xFF;
    final rsoc = p[19] & 0xFF;
    final fet = p[20] & 0xFF;
    final cells = p[21] & 0xFF;
    final ntcCount = p[22] & 0xFF;

    final temps = <double>[];
    for (var i = 0; i < ntcCount; i++) {
      final off = 23 + i * 2;
      if (off + 2 <= p.length) {
        final rawT = bd.getUint16(off, Endian.big);
        temps.add((rawT - 2731) / 10.0);
      }
    }

    final balMask = (balHigh << 16) | balLow;
    final balCells = [for (var i = 0; i < cells; i++) if (((balMask >> i) & 1) == 1) i + 1];
    final prots = [
      for (var i = 0; i < protectionNames.length; i++)
        if (((protRaw >> i) & 1) == 1) protectionNames[i]
    ];

    final year = (dateRaw >> 9) + 2000;
    final month = (dateRaw >> 5) & 0x0F;
    final day = dateRaw & 0x1F;
    final swHex = swRaw.toRadixString(16).padLeft(2, '0');

    final voltageV = vRaw / 100.0;
    final currentA = cRaw / 100.0;

    return BasicInfo(
      voltageV: voltageV,
      currentA: currentA,
      powerW: voltageV * currentA,
      remainingAh: remRaw / 100.0,
      nominalAh: nomRaw / 100.0,
      cycles: cycles,
      productionDate:
          '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
      rsoc: rsoc,
      chargeMosOn: (fet & 0x01) != 0,
      dischargeMosOn: (fet & 0x02) != 0,
      cellCount: cells,
      tempsC: temps,
      protections: prots,
      balanceCells: balCells,
      swVersion: '${swHex[0]}.${swHex.substring(1)}',
    );
  }

  static List<double> parseCells(Uint8List p) {
    final bd = ByteData.sublistView(p);
    final out = <double>[];
    for (var i = 0; i + 2 <= p.length; i += 2) {
      out.add(bd.getUint16(i, Endian.big) / 1000.0);
    }
    return out;
  }

  static const eepromBatches = <(int, int)>[
    (0, 4),
    (6, 2),
    (8, 8),
    (16, 16),
    (34, 6),
    (44, 12),
    (106, 8),
    (121, 2),
  ];

  static const eepromRegisters = <RegisterDef>[
    // Protection - Voltage
    RegisterDef(16, 'pack_ovp_v', 'Protection', 'V', RegCodec.mv10, 10.0, 120.0, 0.01),
    RegisterDef(17, 'pack_ovp_rel_v', 'Protection', 'V', RegCodec.mv10, 10.0, 120.0, 0.01),
    RegisterDef(18, 'pack_uvp_v', 'Protection', 'V', RegCodec.mv10, 5.0, 120.0, 0.01),
    RegisterDef(19, 'pack_uvp_rel_v', 'Protection', 'V', RegCodec.mv10, 5.0, 120.0, 0.01),
    RegisterDef(20, 'cell_ovp_mv', 'Protection', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(21, 'cell_ovp_rel_mv', 'Protection', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(22, 'cell_uvp_mv', 'Protection', 'mV', RegCodec.u16, 1500, 4000, 1),
    RegisterDef(23, 'cell_uvp_rel_mv', 'Protection', 'mV', RegCodec.u16, 1500, 4000, 1),
    RegisterDef(38, 'cell_ovp2_mv', 'Protection', 'mV', RegCodec.u16, 2000, 4600, 1),
    RegisterDef(39, 'cell_uvp2_mv', 'Protection', 'mV', RegCodec.u16, 1500, 4000, 1),
    RegisterDef(48, 'pack_uvp_delay_s', 'Protection', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(49, 'pack_ovp_delay_s', 'Protection', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(50, 'cell_uvp_delay_s', 'Protection', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(51, 'cell_ovp_delay_s', 'Protection', 's', RegCodec.u16, 0, 255, 1),

    // Current
    RegisterDef(24, 'chg_oc_a', 'Current', 'A', RegCodec.ca10, 0.1, 500.0, 0.1),
    RegisterDef(52, 'chg_oc_delay_s', 'Current', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(53, 'chg_oc_rel_s', 'Current', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(25, 'dsg_oc_a', 'Current', 'A', RegCodec.sca10, -500.0, 500.0, 0.1),
    RegisterDef(54, 'dsg_oc_delay_s', 'Current', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(55, 'dsg_oc_rel_s', 'Current', 's', RegCodec.u16, 0, 255, 1),

    // Temperature
    RegisterDef(8, 'chg_ot_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 120.0, 0.5),
    RegisterDef(9, 'chg_ot_rel_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 120.0, 0.5),
    RegisterDef(45, 'chg_ot_delay_s', 'Temperature', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(10, 'chg_lt_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 80.0, 0.5),
    RegisterDef(11, 'chg_lt_rel_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 80.0, 0.5),
    RegisterDef(44, 'chg_lt_delay_s', 'Temperature', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(12, 'dsg_ot_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 120.0, 0.5),
    RegisterDef(13, 'dsg_ot_rel_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 120.0, 0.5),
    RegisterDef(47, 'dsg_ot_delay_s', 'Temperature', 's', RegCodec.u16, 0, 255, 1),
    RegisterDef(14, 'dsg_lt_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 80.0, 0.5),
    RegisterDef(15, 'dsg_lt_rel_c', 'Temperature', '°C', RegCodec.tempK10, -40.0, 80.0, 0.5),
    RegisterDef(46, 'dsg_lt_delay_s', 'Temperature', 's', RegCodec.u16, 0, 255, 1),

    // Balance
    RegisterDef(26, 'bal_start_mv', 'Balance', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(27, 'bal_delta_mv', 'Balance', 'mV', RegCodec.u16, 1, 500, 1),

    // Capacity & SOC curve
    RegisterDef(0, 'design_cap_ah', 'Capacity', 'Ah', RegCodec.ca10, 0.1, 650.0, 0.1),
    RegisterDef(1, 'cycle_cap_ah', 'Capacity', 'Ah', RegCodec.ca10, 0.1, 650.0, 0.1),
    RegisterDef(2, 'full_chg_mv', 'Capacity', 'mV', RegCodec.u16, 2500, 4500, 1),
    RegisterDef(3, 'eod_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4000, 1),
    RegisterDef(106, 'cap_90_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(34, 'cap_80_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(107, 'cap_70_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(35, 'cap_60_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(108, 'cap_50_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(36, 'cap_40_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(109, 'cap_30_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(37, 'cap_20_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),
    RegisterDef(110, 'cap_10_mv', 'Capacity', 'mV', RegCodec.u16, 2000, 4500, 1),

    // System
    RegisterDef(31, 'cell_series', 'System', 'S', RegCodec.u16, 3, 30, 1),
    RegisterDef(28, 'shunt_mohm', 'System', 'mΩ', RegCodec.tenths, 0.1, 5.0, 0.1),
    RegisterDef(121, 'idle_current_ma', 'System', 'mA', RegCodec.u16, 50, 5000, 10),
    RegisterDef(122, 'sleep_time_s', 'System', 's', RegCodec.u16, 10, 255, 1),
    RegisterDef(113, 'cap_interval_s', 'System', 's', RegCodec.u16, 600, 65535, 10),
    RegisterDef(7, 'cycle_count', 'System', 'cycles', RegCodec.u16, 0, 65535, 1),
    RegisterDef(6, 'serial_number', 'System', '', RegCodec.u16, 0, 65535, 1),

    // Flags
    RegisterDef(29, 'function_config', 'Flags', 'hex', RegCodec.bitmask16, 0, 65535, 1),
    RegisterDef(30, 'ntc_config', 'Flags', 'hex', RegCodec.bitmask16, 0, 65535, 1),
  ];

  static const functionBits = <(int, String)>[
    (0, 'switch_en'),
    (1, 'load_en'),
    (2, 'balance_en'),
    (3, 'chg_balance'),
    (4, 'led_en'),
    (5, 'led_num_en'),
    (6, 'fcc_en'),
    (7, 'rtc_en'),
    (8, 'shake_en'),
    (9, 'gps_en'),
    (10, 'beep_en'),
  ];

  static double decodeRegister(RegisterDef r, int rawU16) {
    switch (r.codec) {
      case RegCodec.u16:
      case RegCodec.bitmask16:
        return rawU16.toDouble();
      case RegCodec.s16:
        return rawU16.toSigned(16).toDouble();
      case RegCodec.mv10:
      case RegCodec.ca10:
        return (rawU16 / 100.0);
      case RegCodec.sca10:
        return (rawU16.toSigned(16) / 100.0);
      case RegCodec.tempK10:
        return ((rawU16 - 2731) / 10.0);
      case RegCodec.tenths:
        return (rawU16 / 10.0);
    }
  }

  static int encodeRegister(RegisterDef r, double value) {
    switch (r.codec) {
      case RegCodec.u16:
      case RegCodec.bitmask16:
        return value.round() & 0xFFFF;
      case RegCodec.s16:
        return value.round().toSigned(16) & 0xFFFF;
      case RegCodec.mv10:
      case RegCodec.ca10:
        return (value * 100.0).round() & 0xFFFF;
      case RegCodec.sca10:
        return (value * 100.0).round().toSigned(16) & 0xFFFF;
      case RegCodec.tempK10:
        return (value * 10.0 + 2731.0).round() & 0xFFFF;
      case RegCodec.tenths:
        return (value * 10.0).round() & 0xFFFF;
    }
  }
}

enum RegCodec { u16, s16, mv10, ca10, sca10, tempK10, tenths, bitmask16 }

class RegisterDef {
  final int reg;
  final String key;
  final String section;
  final String unit;
  final RegCodec codec;
  final double minVal;
  final double maxVal;
  final double step;

  const RegisterDef(
    this.reg,
    this.key,
    this.section,
    this.unit,
    this.codec,
    this.minVal,
    this.maxVal,
    this.step,
  );
}

class BasicInfo {
  final double voltageV;
  final double currentA;
  final double powerW;
  final double remainingAh;
  final double nominalAh;
  final int cycles;
  final String productionDate;
  final int rsoc;
  final bool chargeMosOn;
  final bool dischargeMosOn;
  final int cellCount;
  final List<double> tempsC;
  final List<String> protections;
  final List<int> balanceCells;
  final String swVersion;

  const BasicInfo({
    required this.voltageV,
    required this.currentA,
    required this.powerW,
    required this.remainingAh,
    required this.nominalAh,
    required this.cycles,
    required this.productionDate,
    required this.rsoc,
    required this.chargeMosOn,
    required this.dischargeMosOn,
    required this.cellCount,
    required this.tempsC,
    required this.protections,
    required this.balanceCells,
    required this.swVersion,
  });
}
