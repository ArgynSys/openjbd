import 'package:flutter/material.dart';
import 'package:universal_ble/universal_ble.dart';
import 'jbd_ble.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

enum AppStyle { overkill, jkBms, xiaoxiangClassic, xiaoxiang }

class BmsController {
  final JbdBleClient ble;
  final String lang;
  final AppStyle style;
  final List<BleDevice> devices;
  final String? selectedDeviceId;
  final String? lastDeviceId;
  final String? lastDeviceName;
  final bool scanning;
  final bool busy;
  final String statusMsg;

  final BasicInfo? basic;
  final List<double> cells;
  final String? hw;
  final double? sessionMaxV;
  final double? sessionMinV;
  final double? sessionMaxChgA;
  final double? sessionMaxDsgA;

  final Map<int, int> rawEeprom;
  final Map<int, int> dirtyRegs;
  final Map<int, TextEditingController> regControllers;
  final TextEditingController rawHexCtrl;

  final VoidCallback onToggleScan;
  final ValueChanged<String> onConnectDevice;
  final VoidCallback onDisconnect;
  final Future<void> Function(bool isCharge, bool val) onToggleMos;
  final VoidCallback onResetSession;
  final VoidCallback onReadEeprom;
  final VoidCallback onWriteEeprom;
  final VoidCallback onExportConfig;
  final VoidCallback onImportConfig;
  final void Function(int reg, int rawVal) onRegEdited;
  final ValueChanged<String> onSendControl;
  final VoidCallback onSendRawHex;
  final ValueChanged<String> onLangChanged;
  final ValueChanged<AppStyle> onStyleChanged;
  final VoidCallback onRootBack;

  const BmsController({
    required this.ble,
    required this.lang,
    required this.style,
    required this.devices,
    required this.selectedDeviceId,
    this.lastDeviceId,
    this.lastDeviceName,
    required this.scanning,
    required this.busy,
    required this.statusMsg,
    required this.basic,
    required this.cells,
    required this.hw,
    required this.sessionMaxV,
    required this.sessionMinV,
    required this.sessionMaxChgA,
    required this.sessionMaxDsgA,
    required this.rawEeprom,
    required this.dirtyRegs,
    required this.regControllers,
    required this.rawHexCtrl,
    required this.onToggleScan,
    required this.onConnectDevice,
    required this.onDisconnect,
    required this.onToggleMos,
    required this.onResetSession,
    required this.onReadEeprom,
    required this.onWriteEeprom,
    required this.onExportConfig,
    required this.onImportConfig,
    required this.onRegEdited,
    required this.onSendControl,
    required this.onSendRawHex,
    required this.onLangChanged,
    required this.onStyleChanged,
    required this.onRootBack,
  });

  String get styleLabel {
    final key = switch (style) {
      AppStyle.overkill => 'theme_overkill',
      AppStyle.jkBms => 'theme_graphite',
      AppStyle.xiaoxiangClassic => 'theme_classic_blue',
      AppStyle.xiaoxiang => 'theme_xiaoxiang',
    };
    return JbdI18n.tr(lang, key);
  }
}
