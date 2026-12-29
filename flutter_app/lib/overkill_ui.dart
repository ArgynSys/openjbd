import 'package:flutter/material.dart';
import 'app_state.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

class OverkillShell extends StatefulWidget {
  final BmsController ctrl;
  const OverkillShell({super.key, required this.ctrl});

  @override
  State<OverkillShell> createState() => _OverkillShellState();
}

class _OverkillShellState extends State<OverkillShell> {
  int _tabIdx = 1; // 0: DEVICES, 1: HOME, 2: SETTINGS, 3: SERVICE

  static const _bg = Color(0xFF000000);
  static const _bar = Color(0xFF2C2C2C);
  static const _border = Color(0xFF3A3A3A);
  static const _gold = Color(0xFFD4B800);
  static const _text = Color(0xFFE0E0E0);
  static const _muted = Color(0xFF8C8C8C);

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  Widget _titleBar(String text) {
    return Container(
      width: double.infinity,
      color: _bar,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _muted)),
    );
  }

  Widget _buildMenuButton(BmsController c) {
    return PopupMenuButton<String>(
      tooltip: 'Theme / Language',
      icon: const Icon(Icons.menu, color: _gold, size: 20),
      color: const Color(0xFF141414),
      onSelected: (val) {
        if (val == 'style:overkill') c.onStyleChanged(AppStyle.overkill);
        if (val == 'style:jkBms') c.onStyleChanged(AppStyle.jkBms);
        if (val == 'style:xiaoxiangClassic') c.onStyleChanged(AppStyle.xiaoxiangClassic);
        if (val == 'style:xiaoxiang') c.onStyleChanged(AppStyle.xiaoxiang);
        if (val.startsWith('lang:')) c.onLangChanged(val.substring(5));
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'style:overkill', child: Text('Overkill Solar', style: TextStyle(color: _gold))),
        const PopupMenuItem(value: 'style:jkBms', child: Text('JK BMS', style: TextStyle(color: _text))),
        const PopupMenuItem(value: 'style:xiaoxiangClassic', child: Text('XiaoXiang 3.1 (Classic)', style: TextStyle(color: _text))),
        const PopupMenuItem(value: 'style:xiaoxiang', child: Text('XiaoXiang (New)', style: TextStyle(color: _text))),
        const PopupMenuDivider(),
        for (final (code, name) in JbdI18n.languages)
          PopupMenuItem(
            value: 'lang:$code',
            child: Text(name, style: TextStyle(color: c.lang == code ? _gold : _text)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: IndexedStack(
          index: _tabIdx,
          children: [
            _buildDevicesPage(c),
            _buildHomePage(c),
            _buildSettingsPage(c),
            _buildServicePage(c),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIdx,
        onTap: (i) => setState(() => _tabIdx = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: _bg,
        selectedItemColor: Colors.white,
        unselectedItemColor: _muted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.link), label: 'DEVICES'),
          BottomNavigationBarItem(icon: const Icon(Icons.speed), label: 'HOME'),
          BottomNavigationBarItem(icon: const Icon(Icons.tune), label: 'SETTINGS'),
          BottomNavigationBarItem(icon: const Icon(Icons.build_outlined), label: 'SERVICE'),
        ],
      ),
    );
  }

  // 1. DEVICES SCREEN (gold-bordered device cards + bottom Scanning switch)
  Widget _buildDevicesPage(BmsController c) {
    return Column(
      children: [
        _titleBar('Devices'),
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
                                Icon(Icons.signal_cellular_alt, color: isConn ? Colors.greenAccent : Colors.white, size: 28),
                                Text('${d.rssi ?? '--'}dB', style: const TextStyle(fontSize: 12, color: _text)),
                              ],
                            ),
                            const SizedBox(width: 18),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFF1A1A1A)))),
          child: Row(
            children: [
              Text(c.scanning ? 'Scanning for devices' : 'Scan paused', style: const TextStyle(color: _text, fontSize: 14)),
              const Spacer(),
              Switch(
                value: c.scanning,
                activeThumbColor: Colors.white,
                activeTrackColor: _gold,
                onChanged: (_) => c.onToggleScan(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 2. HOME SCREEN (Charge >>> | Box | <<< Discharge, Alarms, Temp, Cells, Session Values, BMS Info)
  Widget _buildHomePage(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    final minIdx = c.cells.isEmpty ? 0 : c.cells.indexOf(minV) + 1;
    final maxIdx = c.cells.isEmpty ? 0 : c.cells.indexOf(maxV) + 1;
    final deltaMv = (maxV - minV) * 1000.0;

    return Stack(
      children: [
        ListView(
          children: [
            // Overkill top micro-bar: (OpenJBD v3.8) + gold pencil menu
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
              child: Row(
                children: [
                  Text(
                    c.ble.isConnected ? '(${c.hw ?? 'JBD'} v${c.basic?.swVersion ?? ''})' : '(OpenJBD)',
                    style: const TextStyle(fontSize: 13, color: _muted),
                  ),
                  const Spacer(),
                  _buildMenuButton(c),
                ],
              ),
            ),
            _infoRow('Last Updated', c.ble.isConnected ? 'Live' : ''),
            // Hero block
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(t('charge'), style: const TextStyle(fontSize: 12, color: _muted)),
                        Text(
                          '>>>',
                          style: TextStyle(
                            fontSize: 22,
                            color: (b?.chargeMosOn ?? false) ? const Color(0xFF478A41) : const Color(0xFF444444),
                            letterSpacing: 2,
                          ),
                        ),
                        Switch(
                          value: b?.chargeMosOn ?? false,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _gold,
                          onChanged: b == null ? null : (v) => c.onToggleMos(true, v),
                        ),
                        Text(
                          b == null ? '' : '${b.currentA >= 0 ? '+' : ''}${b.currentA.toStringAsFixed(2)} A',
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 14, color: _text),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: _border),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            children: [
                              Text('${b?.rsoc ?? 0}%',
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: _text)),
                              Text('${b?.voltageV.toStringAsFixed(2) ?? '0.00'} V',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _text)),
                              Text(
                                b == null
                                    ? '0.0Ah of 0Ah'
                                    : '${b.remainingAh.toStringAsFixed(1)}Ah of ${b.nominalAh.toStringAsFixed(1)}Ah',
                                style: const TextStyle(fontSize: 12, color: _muted),
                              ),
                            ],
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
                  Expanded(
                    child: Column(
                      children: [
                        Text(t('discharge'), style: const TextStyle(fontSize: 12, color: _muted)),
                        Text(
                          '<<<',
                          style: TextStyle(
                            fontSize: 22,
                            color: (b?.dischargeMosOn ?? false) ? const Color(0xFF478A41) : const Color(0xFF444444),
                            letterSpacing: 2,
                          ),
                        ),
                        Switch(
                          value: b?.dischargeMosOn ?? false,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _gold,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                b == null
                    ? '--'
                    : (b.protections.isEmpty
                        ? t('no_prot')
                        : b.protections.map((x) => JbdI18n.trProt(c.lang, x)).join(', ')),
                style: TextStyle(
                  fontSize: 13,
                  color: b == null ? _muted : (b.protections.isEmpty ? Colors.greenAccent : Colors.redAccent),
                ),
              ),
            ),

            // Temperature
            _titleBar(t('temps')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                b == null || b.tempsC.isEmpty
                    ? '--'
                    : b.tempsC.asMap().entries.map((e) => 'T${e.key + 1}: ${e.value.toStringAsFixed(1)} °C').join('    '),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 14, color: _text),
              ),
            ),

            // Cells
            _titleBar(
              c.cells.isEmpty
                  ? 'Cells'
                  : 'Cells Δ: ${deltaMv.toStringAsFixed(1)}mV, min[$minIdx]: ${minV.toStringAsFixed(3)}V, max[$maxIdx]: ${maxV.toStringAsFixed(3)}V',
            ),
            if (c.cells.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 175,
                    mainAxisExtent: 32,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: c.cells.length,
                  itemBuilder: (_, idx) {
                    final v = c.cells[idx];
                    final isMin = v == minV;
                    final isMax = v == maxV;
                    final isBal = b?.balanceCells.contains(idx + 1) ?? false;
                    final pct = ((v - 2.8) / (4.25 - 2.8)).clamp(0.0, 1.0);
                    final fillCol = isBal
                        ? _gold
                        : (isMin ? Colors.orange : (isMax ? const Color(0xFF478A41) : const Color(0xFF518E64)));
                    return Row(
                      children: [
                        SizedBox(
                          width: 22,
                          child: Text(
                            '${idx + 1}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 12, color: _muted),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border.all(color: isBal ? _gold : _border),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Stack(
                              children: [
                                FractionallySizedBox(
                                  widthFactor: pct,
                                  child: Container(color: fillCol.withValues(alpha: 0.45)),
                                ),
                                Center(
                                  child: Text(
                                    '${v.toStringAsFixed(3)}V${isBal ? ' *' : ''}',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(width: 3, height: 10, color: _border),
                      ],
                    );
                  },
                ),
              ),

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
          const IgnorePointer(
            child: Center(
              child: Text('no connected BMS', style: TextStyle(fontSize: 22, color: Colors.white70)),
            ),
          ),
      ],
    );
  }

  Widget _infoRow(String name, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Row(
        children: [
          Text(name, style: const TextStyle(fontSize: 14, color: _muted)),
          const Spacer(),
          Text(val, style: const TextStyle(fontSize: 14, color: _text)),
        ],
      ),
    );
  }

  // 3. SETTINGS SCREEN (Top 4 icon buttons + continuous vertical scroll with #2C2C2C title bars)
  Widget _buildSettingsPage(BmsController c) {
    const order = ['System', 'Capacity', 'Balance', 'Protection', 'Current', 'Temperature'];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _topIconBtn(Icons.download, 'BMS read', c.busy || !c.ble.isConnected ? null : c.onReadEeprom),
              const SizedBox(width: 14),
              _topIconBtn(Icons.folder_open, 'Open Config', null),
              const Spacer(),
              _topIconBtn(Icons.save_outlined, 'Save Config', null),
              const SizedBox(width: 14),
              _topIconBtn(
                Icons.upload,
                'BMS write',
                c.busy || c.dirtyRegs.isEmpty ? null : c.onWriteEeprom,
                highlight: c.dirtyRegs.isNotEmpty,
              ),
            ],
          ),
        ),
        _infoRow('Last Updated', c.rawEeprom.isNotEmpty ? '${c.rawEeprom.length} regs' : ''),
        Expanded(
          child: c.rawEeprom.isEmpty
              ? Center(
                  child: Text(
                    c.ble.isConnected ? t('read_eeprom') : 'no connected BMS',
                    style: const TextStyle(fontSize: 18, color: _muted),
                  ),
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

  Widget _topIconBtn(IconData icon, String label, VoidCallback? onTap, {bool highlight = false}) {
    final col = onTap == null ? const Color(0xFF444444) : (highlight ? Colors.redAccent : _gold);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          children: [
            Icon(icon, color: col, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: col)),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: _muted))),
            SizedBox(
              width: 100,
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: _muted))),
                    Switch(
                      value: checked,
                      activeThumbColor: Colors.white,
                      activeTrackColor: _gold,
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Row(
              children: [
                Expanded(child: Text('NTC ${i + 1}', style: const TextStyle(fontSize: 14, color: _muted))),
                Switch(
                  value: ((ntcRaw >> i) & 1) == 1,
                  activeThumbColor: Colors.white,
                  activeTrackColor: _gold,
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

  // 4. SERVICE & CONSOLE
  Widget _buildServicePage(BmsController c) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _titleBar(t('service_actions')),
        const SizedBox(height: 10),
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
        _titleBar(t('raw_console')),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: c.rawHexCtrl,
                style: const TextStyle(color: _text),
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
          height: 220,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(border: Border.all(color: _border)),
          child: ListView.builder(
            itemCount: c.ble.txRxLog.length,
            itemBuilder: (_, i) {
              final e = c.ble.txRxLog[c.ble.txRxLog.length - 1 - i];
              return Text('${e.dir}: ${e.hex}',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: e.dir == 'TX' ? _gold : Colors.greenAccent));
            },
          ),
        ),
      ],
    );
  }
}
