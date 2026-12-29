import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'extracted_icons.dart';
import 'inside_about_sheet.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

/// Authentic Overkill Solar v2.0.4 UI ported from decompiled JS/assets:
/// - Real extracted TTF glyphs (AntDesign, FontAwesome5 Solid, Entypo) + leaf.png
/// - Exact SwGeneric pill switch, BatteryDisplay blue fill box, full-width Battery cell bars
/// - 6-tab bottom bar: DEVICES | HOME | SETTINGS | RAW | TOOLBOX | UI/ABOUT
/// - Working Ohm's Law Calculator on TOOLBOX tab
class OverkillShell extends StatefulWidget {
  final BmsController ctrl;
  const OverkillShell({super.key, required this.ctrl});

  @override
  State<OverkillShell> createState() => _OverkillShellState();
}

class _OverkillShellState extends State<OverkillShell> {
  int _tabIdx = 1; // 0: DEVICES, 1: HOME, 2: SETTINGS, 3: SERVICE, 4: TOOLBOX, 5: UI/ABOUT

  static const _bg = Color(0xFF000000);
  static const _bar = Color(0xFF333333);
  static const _border = Color(0xFF666666);
  static const _gold = Color(0xFFE0C200);
  static const _blue = Color(0xFF0038CC);
  static const _text = Color(0xFFE8E8E8);
  static const _muted = Color(0xFF9A9A9A);

  // Ohm's Law calculator controllers
  final _ampsCtrl = TextEditingController();
  final _voltsCtrl = TextEditingController();
  final _wattsCtrl = TextEditingController();
  final _ohmsCtrl = TextEditingController();
  final List<String> _ohmOrder = [];

  @override
  void dispose() {
    _ampsCtrl.dispose();
    _voltsCtrl.dispose();
    _wattsCtrl.dispose();
    _ohmsCtrl.dispose();
    super.dispose();
  }

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  Widget _titleBar(String text, {Widget? trailing}) {
    return Container(
      width: double.infinity,
      height: 28,
      color: _bar,
      padding: const EdgeInsets.only(left: 10, right: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFCCCCCC)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _uiPillButton(BmsController c) {
    return InkWell(
      onTap: () => showInsideOutModal(context, c),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: _gold),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(ExtractedIcons.skin, size: 12, color: _gold),
            const SizedBox(width: 4),
            Text(
              '${c.styleLabel} ▾',
              style: const TextStyle(fontSize: 11, color: _gold, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    return Theme(
      data: ThemeData.dark(useMaterial3: true),
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Column(
            children: [
              if (c.busy)
                const LinearProgressIndicator(minHeight: 2, color: _gold, backgroundColor: _bg),
              Expanded(
                child: IndexedStack(
                  index: _tabIdx,
                  children: [
                    _buildDevicesPage(c),
                    _buildHomePage(c),
                    _buildSettingsPage(c),
                    _buildServicePage(c),
                    _buildToolboxPage(),
                    InsideOutHubView(ctrl: c),
                  ],
                ),
              ),
            ],
          ),
        ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: _bg,
          border: Border(top: BorderSide(color: Color(0xFF262626))),
        ),
        child: BottomNavigationBar(
          currentIndex: _tabIdx,
          onTap: (i) => setState(() => _tabIdx = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: _bg,
          selectedItemColor: Colors.white,
          unselectedItemColor: const Color(0xFF808080),
          selectedFontSize: 10,
          unselectedFontSize: 10,
          items: const [
            BottomNavigationBarItem(icon: Icon(ExtractedIcons.faLink, size: 18), label: 'DEVICES'),
            BottomNavigationBarItem(icon: Icon(ExtractedIcons.entypoGauge, size: 20), label: 'HOME'),
            BottomNavigationBarItem(icon: Icon(ExtractedIcons.faSlidersH, size: 18), label: 'SETTINGS'),
            BottomNavigationBarItem(icon: Icon(ExtractedIcons.faCrosshairs, size: 18), label: 'RAW'),
            BottomNavigationBarItem(icon: Icon(ExtractedIcons.faToolbox, size: 18), label: 'TOOLBOX'),
            BottomNavigationBarItem(icon: Icon(ExtractedIcons.faLifeRing, size: 18), label: 'UI / ABOUT'),
          ],
        ),
      ),
      ),
    );
  }

  // 1. DEVICES SCREEN (gold-bordered cards with 5 progressive vertical signal bars)
  Widget _buildDevicesPage(BmsController c) {
    return Column(
      children: [
        _titleBar('Devices', trailing: _uiPillButton(c)),
        Expanded(
          child: c.devices.isEmpty
              ? Center(
                  child: Text(
                    c.scanning ? 'Scanning for devices...' : t('tap_scan'),
                    style: const TextStyle(color: _muted, fontSize: 15),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: c.devices.length,
                  itemBuilder: (_, i) {
                    final d = c.devices[i];
                    final isConn = c.ble.isConnected && c.ble.deviceId == d.deviceId;
                    final rssi = d.rssi ?? -95;
                    final bars = ((80 + rssi) / 10).round().clamp(1, 5);
                    return InkWell(
                      onTap: () {
                        c.onConnectDevice(d.deviceId);
                        setState(() => _tabIdx = 1);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: _bg,
                          border: Border.all(color: isConn ? Colors.greenAccent : _gold, width: 1.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    for (var bIdx = 0; bIdx < 5; bIdx++)
                                      Container(
                                        width: 4,
                                        height: 7.0 + bIdx * 5.0,
                                        margin: const EdgeInsets.only(right: 2),
                                        color: bIdx < bars ? Colors.white : const Color(0xFF333333),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${rssi}dB', style: const TextStyle(fontSize: 12, color: _text)),
                              ],
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d.name ?? '(unnamed)',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                                  ),
                                  const SizedBox(height: 2),
                                  Text('MAC: ${d.deviceId}', style: const TextStyle(fontSize: 12, color: _muted)),
                                ],
                              ),
                            ),
                            if (isConn)
                              TextButton(
                                onPressed: c.onDisconnect,
                                child: Text(t('disconnect'), style: const TextStyle(color: _gold)),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFF1F1F1F)))),
          child: Row(
            children: [
              Text(c.scanning ? 'Scanning for devices' : 'Scan paused', style: const TextStyle(color: _text, fontSize: 14)),
              const Spacer(),
              _OverkillSwitch(value: c.scanning, onChanged: (_) => c.onToggleScan()),
            ],
          ),
        ),
      ],
    );
  }

  // 2. HOME SCREEN (BatteryDisplay blue fill box + full-width horizontal blue cell bars)
  Widget _buildHomePage(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    final minIdx = c.cells.isEmpty ? 0 : c.cells.indexOf(minV) + 1;
    final maxIdx = c.cells.isEmpty ? 0 : c.cells.indexOf(maxV) + 1;
    final deltaMv = (maxV - minV) * 1000.0;
    final socFrac = ((b?.rsoc ?? 0) / 100.0).clamp(0.0, 1.0);

    return Stack(
      children: [
        ListView(
          children: [
            _titleBar(
              c.ble.isConnected ? '${c.hw ?? 'JBD'} (v${c.basic?.swVersion ?? ''})' : '(OpenJBD)',
              trailing: _uiPillButton(c),
            ),
            _infoRow('Last Updated', c.ble.isConnected ? 'Live' : ''),
            // BatteryDisplay Hero
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    child: Column(
                      children: [
                        Text(t('charge'), style: const TextStyle(fontSize: 12, color: _muted)),
                        Text(
                          '>>>',
                          style: TextStyle(
                            fontSize: 22,
                            color: (b?.chargeMosOn ?? false) ? const Color(0xFF478A41) : const Color(0xFF444444),
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _OverkillSwitch(
                          value: b?.chargeMosOn ?? false,
                          onChanged: b == null ? null : (v) => c.onToggleMos(true, v),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          b == null ? '' : '${b.currentA >= 0 ? '+' : ''}${b.currentA.toStringAsFixed(2)}A',
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: _text),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 82,
                          decoration: BoxDecoration(
                            border: Border.all(color: _border, width: 1.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Stack(
                              children: [
                                FractionallySizedBox(
                                  widthFactor: socFrac,
                                  heightFactor: 1,
                                  child: Container(color: _blue),
                                ),
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('${b?.rsoc ?? 0}%',
                                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
                                      Text('${b?.voltageV.toStringAsFixed(2) ?? '0.00'} V',
                                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                                      Text(
                                        b == null
                                            ? '0.0Ah of 0Ah'
                                            : '${b.remainingAh.toStringAsFixed(1)}Ah of ${b.nominalAh.toStringAsFixed(1)}Ah',
                                        style: const TextStyle(fontSize: 11, color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${t('power')}: ${b?.powerW.toStringAsFixed(1) ?? '0.0'} W',
                          style: const TextStyle(fontSize: 20, color: _muted),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 78,
                    child: Column(
                      children: [
                        Text(t('discharge'), style: const TextStyle(fontSize: 12, color: _muted)),
                        Text(
                          '<<<',
                          style: TextStyle(
                            fontSize: 22,
                            color: (b?.dischargeMosOn ?? false) ? const Color(0xFF478A41) : const Color(0xFF444444),
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _OverkillSwitch(
                          value: b?.dischargeMosOn ?? false,
                          onChanged: b == null ? null : (v) => c.onToggleMos(false, v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Alarms
            _titleBar(t('protections')),
            if (b != null && b.protections.isNotEmpty)
              for (final p in b.protections)
                Container(
                  width: double.infinity,
                  color: const Color(0xFF440A0A),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Text(JbdI18n.trProt(c.lang, p), style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                )
            else if (b != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                child: Text(t('no_prot'), style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
              ),

            // Temperature
            _titleBar(t('temps')),
            if (b != null && b.tempsC.isNotEmpty)
              for (var i = 0; i < b.tempsC.length; i++)
                _infoRow('NTC ${i + 1}', '${b.tempsC[i].toStringAsFixed(1)} °C'),

            // Cells (full-width horizontal blue bars matching Overkill Battery component)
            _titleBar(
              c.cells.isEmpty
                  ? 'Cells'
                  : 'Cells Δ: ${deltaMv.toStringAsFixed(1)}mV, min[$minIdx]: ${minV.toStringAsFixed(3)}V, max[$maxIdx]: ${maxV.toStringAsFixed(3)}V',
            ),
            for (var i = 0; i < c.cells.length; i++)
              () {
                final v = c.cells[i];
                final isBal = b?.balanceCells.contains(i + 1) ?? false;
                final pct = ((v - 2.8) / (4.25 - 2.8)).clamp(0.03, 1.0);
                return SizedBox(
                  height: 25,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text(
                          '${i + 1}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12, color: _muted),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            FractionallySizedBox(
                              widthFactor: pct,
                              child: Container(height: 21, color: _blue),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                '${v.toStringAsFixed(3)} V',
                                style: const TextStyle(fontSize: 12, color: Colors.white, fontFamily: 'monospace'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 34,
                        child: Text(
                          'Bal',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: isBal ? _gold : const Color(0xFF555555)),
                        ),
                      ),
                    ],
                  ),
                );
              }(),

            // Session Values
            _titleBar('Session Values'),
            _infoRow('max Volts', c.sessionMaxV != null ? '${c.sessionMaxV!.toStringAsFixed(2)} V' : 'NA'),
            _infoRow('min Volts', c.sessionMinV != null ? '${c.sessionMinV!.toStringAsFixed(2)} V' : 'NA'),
            _infoRow('max Charge', c.sessionMaxChgA != null ? '${c.sessionMaxChgA!.toStringAsFixed(2)} A' : 'NA'),
            _infoRow('max Discharge', c.sessionMaxDsgA != null ? '${c.sessionMaxDsgA!.toStringAsFixed(2)} A' : 'NA'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
                  onPressed: c.onResetSession,
                  child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),

            // BMS Info
            _titleBar('BMS Info'),
            _infoRow('Firmware Version', b?.swVersion ?? 'NA'),
            _infoRow('Device Name', c.hw ?? 'NA'),
            _infoRow('Manufact. date', b?.productionDate ?? 'NA'),
            _infoRow('Battery Cycles', b != null ? '${b.cycles}' : '0'),
            const SizedBox(height: 16),
          ],
        ),
        if (!c.ble.isConnected)
          IgnorePointer(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.84),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _border),
                ),
                child: Text(
                  t('tap_scan'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white70),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _infoRow(String name, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Text(name, style: const TextStyle(fontSize: 13, color: _muted)),
          const Spacer(),
          Text(val, style: const TextStyle(fontSize: 13, color: _text)),
        ],
      ),
    );
  }

  // 3. SETTINGS SCREEN (4 extracted AntDesign top icon buttons + continuous vertical scroll)
  Widget _buildSettingsPage(BmsController c) {
    const order = ['System', 'Capacity', 'Balance', 'Protection', 'Current', 'Temperature'];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              _topIconBtn(ExtractedIcons.download, 'BMS read', c.busy || !c.ble.isConnected ? null : c.onReadEeprom),
              const SizedBox(width: 8),
              _topIconBtn(ExtractedIcons.folderopen, 'Open Config', c.onImportConfig),
              const Spacer(),
              _topIconBtn(ExtractedIcons.save, 'Save Config', c.rawEeprom.isEmpty && c.dirtyRegs.isEmpty ? null : c.onExportConfig),
              const SizedBox(width: 8),
              _topIconBtn(
                ExtractedIcons.upload,
                'BMS write',
                c.busy || c.dirtyRegs.isEmpty ? null : c.onWriteEeprom,
                invert: c.dirtyRegs.isNotEmpty,
              ),
            ],
          ),
        ),
        _infoRow('Last Updated', c.rawEeprom.isNotEmpty ? '${c.rawEeprom.length} regs' : ''),
        Expanded(
          child: c.rawEeprom.isEmpty
              ? Center(
                  child: c.ble.isConnected
                      ? OutlinedButton.icon(
                          onPressed: c.busy ? null : c.onReadEeprom,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _gold,
                            side: const BorderSide(color: _gold),
                          ),
                          icon: const Icon(ExtractedIcons.download, size: 16),
                          label: Text(t('read_eeprom')),
                        )
                      : Text(t('tap_scan'), style: const TextStyle(fontSize: 16, color: _muted)),
                )
              : ListView(
                  children: [
                    for (final sec in order) ...[
                      _titleBar(t('sec_$sec')),
                      for (final r in JbdProtocol.eepromRegisters.where((x) => x.section == sec))
                        if (c.regControllers.containsKey(r.reg)) _buildOverkillInputRow(c, r),
                    ],
                    _titleBar(t('sec_Flags')),
                    _buildOverkillFlags(c),
                    const SizedBox(height: 20),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _topIconBtn(IconData icon, String label, VoidCallback? onTap, {bool invert = false}) {
    final disabled = onTap == null;
    final fg = disabled ? const Color(0xFF6B6B6B) : (invert ? Colors.black : _gold);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: invert && !disabled ? _gold : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: [
            Icon(icon, color: fg, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: fg, fontWeight: invert ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }

  Widget _buildOverkillInputRow(BmsController c, RegisterDef r) {
    final ctrl = c.regControllers[r.reg]!;
    final (label, hint) = JbdI18n.trReg(c.lang, r.key);
    final isDirty = c.dirtyRegs.containsKey(r.reg);

    return Tooltip(
      message: hint,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: _muted))),
            SizedBox(
              width: 96,
              height: 30,
              child: TextField(
                controller: ctrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                style: TextStyle(fontSize: 14, color: isDirty ? _gold : _text),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: isDirty ? _gold : _border),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: _gold)),
                ),
                onChanged: (txt) {
                  final parsed = double.tryParse(txt.replaceAll(',', '.'));
                  if (parsed != null && parsed >= r.minVal && parsed <= r.maxVal) {
                    c.onRegEdited(r.reg, JbdProtocol.encodeRegister(r, parsed));
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(width: 40, child: Text(r.unit, style: const TextStyle(fontSize: 13, color: _muted))),
          ],
        ),
      ),
    );
  }

  Widget _buildOverkillFlags(BmsController c) {
    final funcRaw = c.dirtyRegs[29] ?? c.rawEeprom[29] ?? 0;
    final ntcRaw = c.dirtyRegs[30] ?? c.rawEeprom[30] ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (bit, key) in JbdProtocol.functionBits)
          Builder(builder: (_) {
            final (label, hint) = JbdI18n.trFunc(c.lang, key);
            final checked = ((funcRaw >> bit) & 1) == 1;
            return Tooltip(
              message: hint,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: _muted))),
                    _OverkillSwitch(
                      value: checked,
                      onChanged: (v) {
                        final next = v ? (funcRaw | (1 << bit)) : (funcRaw & ~(1 << bit));
                        c.onRegEdited(29, next);
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        _titleBar('NTC Enable'),
        for (var i = 0; i < 8; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text('NTC ${i + 1}', style: const TextStyle(fontSize: 14, color: _muted))),
                _OverkillSwitch(
                  value: ((ntcRaw >> i) & 1) == 1,
                  onChanged: (v) {
                    final next = v ? (ntcRaw | (1 << i)) : (ntcRaw & ~(1 << i));
                    c.onRegEdited(30, next);
                  },
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(t('ntc_note'), style: const TextStyle(fontSize: 12, color: _gold)),
        ),
      ],
    );
  }

  // 4. RAW & SERVICE
  Widget _buildServicePage(BmsController c) {
    return Column(
      children: [
        _titleBar('Service & Raw HEX', trailing: _uiPillButton(c)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final action in ['clear_protection', 'open_balance', 'reset_capacity', 'reboot', 'sleep'])
                    OutlinedButton(
                      onPressed: c.busy || !c.ble.isConnected ? null : () => c.onSendControl(action),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: (action == 'reboot' || action == 'sleep') ? Colors.redAccent : _border),
                        foregroundColor: (action == 'reboot' || action == 'sleep') ? Colors.redAccent : _text,
                      ),
                      child: Text(t(action)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: c.rawHexCtrl,
                      style: const TextStyle(color: _text, fontFamily: 'monospace'),
                      decoration: const InputDecoration(
                        hintText: 'dd a5 03 00 ff fd 77',
                        isDense: true,
                        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: _border)),
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: _gold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: c.ble.isConnected ? c.onSendRawHex : null,
                    style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
                    child: Text(t('send_hex')),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 260,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(border: Border.all(color: _border)),
                child: ListView.builder(
                  itemCount: c.ble.txRxLog.length,
                  itemBuilder: (_, i) {
                    final e = c.ble.txRxLog[c.ble.txRxLog.length - 1 - i];
                    return Text(
                      '${e.dir}: ${e.hex}',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: e.dir == 'TX' ? _gold : Colors.greenAccent),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 5. TOOLBOX (Ohm's Law Calculator with extracted leaf.png)
  void _onOhmChanged(String key) {
    _ohmOrder.remove(key);
    _ohmOrder.add(key);
    if (_ohmOrder.length > 2) _ohmOrder.removeAt(0);
    if (_ohmOrder.length < 2) return;

    double? parse(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.'));
    final vals = <String, double?>{
      'A': parse(_ampsCtrl),
      'V': parse(_voltsCtrl),
      'W': parse(_wattsCtrl),
      'O': parse(_ohmsCtrl),
    };
    final a = vals[_ohmOrder[0]];
    final b = vals[_ohmOrder[1]];
    if (a == null || b == null || a <= 0 || b <= 0) return;

    final pair = Set.of(_ohmOrder);
    double? i, v, w, r;
    if (pair.containsAll({'A', 'V'})) {
      i = vals['A'];
      v = vals['V'];
      w = v! * i!;
      r = v / i;
    } else if (pair.containsAll({'A', 'W'})) {
      i = vals['A'];
      w = vals['W'];
      v = w! / i!;
      r = w / (i * i);
    } else if (pair.containsAll({'A', 'O'})) {
      i = vals['A'];
      r = vals['O'];
      v = i! * r!;
      w = i * i * r;
    } else if (pair.containsAll({'V', 'W'})) {
      v = vals['V'];
      w = vals['W'];
      i = w! / v!;
      r = (v * v) / w;
    } else if (pair.containsAll({'V', 'O'})) {
      v = vals['V'];
      r = vals['O'];
      i = v! / r!;
      w = (v * v) / r;
    } else if (pair.containsAll({'W', 'O'})) {
      w = vals['W'];
      r = vals['O'];
      i = math.sqrt(w! / r!);
      v = math.sqrt(w * r);
    }
    String fmt(double? x) => x == null ? '' : x.toStringAsFixed(x >= 100 ? 1 : 3);
    if (!pair.contains('A')) _ampsCtrl.text = fmt(i);
    if (!pair.contains('V')) _voltsCtrl.text = fmt(v);
    if (!pair.contains('W')) _wattsCtrl.text = fmt(w);
    if (!pair.contains('O')) _ohmsCtrl.text = fmt(r);
  }

  Widget _buildToolboxPage() {
    return Column(
      children: [
        _titleBar("OHM'S LAW CALCULATOR"),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Image.asset(
                  'assets/overkill/leaf.png',
                  width: 72,
                  height: 72,
                  errorBuilder: (_, _, _) => const Icon(ExtractedIcons.faBolt, color: Colors.green, size: 48),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Enter any 2 values:', style: TextStyle(color: Colors.white, fontSize: 16)),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
                    onPressed: () {
                      _ampsCtrl.clear();
                      _voltsCtrl.clear();
                      _wattsCtrl.clear();
                      _ohmsCtrl.clear();
                      _ohmOrder.clear();
                    },
                    child: const Text('CLEAR', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _ohmRow('AMPS', _ampsCtrl, 'A'),
              _ohmRow('VOLTS', _voltsCtrl, 'V'),
              _ohmRow('WATTS', _wattsCtrl, 'W'),
              _ohmRow('OHMS', _ohmsCtrl, 'Ω'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ohmRow(String label, TextEditingController ctrl, String unit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(width: 72, child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 15))),
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 16),
              decoration: const InputDecoration(
                isDense: true,
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF478A41))),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: _gold)),
              ),
              onChanged: (_) => _onOhmChanged(unit == 'Ω' ? 'O' : unit),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 44,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(border: Border.all(color: _border)),
            child: Text(unit, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

/// Exact Overkill Solar `SwGeneric` rectangular pill toggle (48x24, radius 10).
class _OverkillSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _OverkillSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return GestureDetector(
      onTap: enabled ? () => onChanged!(!value) : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Container(
          width: 48,
          height: 24,
          decoration: BoxDecoration(
            color: value ? const Color(0xFFE0C200) : const Color(0xFF707070),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }
}
