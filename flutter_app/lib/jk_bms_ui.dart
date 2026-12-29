import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'inside_about_sheet.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

/// Graphite-themed OpenJBD interface for monitoring and configuration.
class JkBmsShell extends StatefulWidget {
  final BmsController ctrl;
  const JkBmsShell({super.key, required this.ctrl});

  @override
  State<JkBmsShell> createState() => _JkBmsShellState();
}

class _JkBmsShellState extends State<JkBmsShell> {
  int _tabIdx = 1; // 0: Status, 1: Home, 2: Settings, 3: UI / About

  static const _bg = Color(0xFF000000);
  static const _topBar = Color(0xFF122029);
  static const _card = Color(0xFF2F2F2F);
  static const _bottomBar = Color(0xFF333333);
  static const _green = Color(0xFF19FF01);
  static const _blue = Color(0xFF95CDFC);
  static const _red = Color(0xFFFF1616);
  static const _amber = Color(0xFFF6A826);
  static const _muted = Color(0xFF9E9E9E);

  void Function(void Function())? _bleModalSetState;

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  @override
  void didUpdateWidget(covariant JkBmsShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final refresh = _bleModalSetState;
    if (refresh != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _bleModalSetState != null) {
          _bleModalSetState?.call(() {});
        }
      });
    }
  }

  void _showBleModal(BmsController c) {
    if (!c.scanning && c.devices.isEmpty) c.onToggleScan();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _card,
      builder: (_) => Theme(
        data: ThemeData.dark(useMaterial3: true),
        child: StatefulBuilder(
          builder: (ctx, setModalState) {
            _bleModalSetState = setModalState;
            final cur = widget.ctrl;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    cur.scanning ? 'Scanning...' : t('scan'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      cur.onToggleScan();
                      setModalState(() {});
                    },
                    child: Text(cur.scanning ? 'Stop' : t('scan'), style: const TextStyle(color: _green)),
                  ),
                ),
                if (cur.ble.isConnected)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.link_off, color: _red),
                    title: Text(
                      '${t('disconnect')} (${cur.hw ?? cur.ble.deviceId ?? ''})',
                      style: const TextStyle(color: _red, fontWeight: FontWeight.w600),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      cur.onDisconnect();
                    },
                  ),
                if (cur.scanning)
                  const LinearProgressIndicator(minHeight: 2, color: _green, backgroundColor: Colors.white12),
                const Divider(height: 1, color: Colors.white12),
                SizedBox(
                  height: 260,
                  child: cur.devices.isEmpty
                      ? Center(child: Text(cur.statusMsg, style: const TextStyle(color: _muted)))
                      : ListView.builder(
                          itemCount: cur.devices.length,
                          itemBuilder: (_, i) {
                            final d = cur.devices[i];
                            final isConn = cur.ble.isConnected && cur.ble.deviceId == d.deviceId;
                            return ListTile(
                              leading: Icon(
                                isConn ? Icons.bluetooth_connected : Icons.bluetooth,
                                color: isConn ? _green : Colors.white70,
                              ),
                              title: Text(d.name ?? '(unnamed)', style: const TextStyle(color: Colors.white)),
                              subtitle: Text(
                                '${d.deviceId} • ${d.rssi ?? '--'} dBm',
                                style: const TextStyle(color: _muted),
                              ),
                              onTap: () {
                                Navigator.pop(ctx);
                                cur.onConnectDevice(d.deviceId);
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    ).whenComplete(() => _bleModalSetState = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    final topPad = MediaQuery.paddingOf(context).top;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_tabIdx != 1) {
          setState(() => _tabIdx = 1);
        } else {
          c.onRootBack();
        }
      },
      child: Theme(
      data: ThemeData.dark(useMaterial3: true),
      child: Scaffold(
        backgroundColor: _bg,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              color: _topBar,
              padding: EdgeInsets.only(top: topPad, left: 6, right: 6),
              height: 46 + topPad,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.bluetooth, color: c.ble.isConnected ? _green : Colors.white),
                    onPressed: () => _showBleModal(c),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        c.ble.isConnected ? '${c.hw ?? 'JBD'} • SW ${c.basic?.swVersion ?? ''}' : 'OpenJBD',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => showInsideOutModal(context, c),
                    child: const Text('UI', style: TextStyle(color: _green, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    tooltip: t('ui_and_about'),
                    onPressed: () => showInsideOutModal(context, c),
                  ),
                ],
              ),
            ),
            if (c.busy)
              const LinearProgressIndicator(minHeight: 2, color: _green, backgroundColor: _topBar),
            Expanded(
              child: IndexedStack(
                index: _tabIdx,
                children: [
                  _buildStatusPage(c),
                  _buildHomePage(c),
                  _buildSettingsPage(c),
                  InsideOutHubView(ctrl: c),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: _bottomBar,
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Row(
          children: [
            for (final (idx, icon, label) in [
              (0, Icons.tune, t('cells')),
              (1, Icons.home_outlined, t('tab_home')),
              (2, Icons.settings_outlined, t('tab_settings_short')),
              (3, Icons.info_outline, t('tab_about')),
            ])
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tabIdx = idx),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Icon(icon, size: 22, color: _tabIdx == idx ? _green : _muted),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          color: _tabIdx == idx ? _green : _muted,
                          fontWeight: _tabIdx == idx ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 3,
                        width: double.infinity,
                        color: _tabIdx == idx ? _green : Colors.transparent,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      ),
      ),
    );
  }

  // 1. STATUS PAGE (Cells + MOSFETs)
  Widget _buildStatusPage(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Expanded(
                child: SwitchListTile(
                  dense: true,
                  title: Text(t('charge'), style: const TextStyle(color: Colors.white)),
                  value: b?.chargeMosOn ?? false,
                  activeThumbColor: Colors.white,
                  activeTrackColor: _green,
                  onChanged: b == null ? null : (v) => c.onToggleMos(true, v),
                ),
              ),
              Expanded(
                child: SwitchListTile(
                  dense: true,
                  title: Text(t('discharge'), style: const TextStyle(color: Colors.white)),
                  value: b?.dischargeMosOn ?? false,
                  activeThumbColor: Colors.white,
                  activeTrackColor: _green,
                  onChanged: b == null ? null : (v) => c.onToggleMos(false, v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (c.cells.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170,
              mainAxisExtent: 46,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: c.cells.length,
            itemBuilder: (_, idx) {
              final v = c.cells[idx];
              final isMin = v == minV;
              final isMax = v == maxV;
              final isBal = b?.balanceCells.contains(idx + 1) ?? false;
              final col = isMin ? _red : (isMax ? _blue : _green);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isBal ? _green : Colors.white12),
                ),
                child: Row(
                  children: [
                    Text('${idx + 1}', style: const TextStyle(color: _muted, fontSize: 12)),
                    const Spacer(),
                    Text(
                      '${v.toStringAsFixed(3)}V${isBal ? ' *' : ''}',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.w700, color: col),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // 2. HOME PAGE (dual-ring gradient gauge + 3-line 4-column metric cards)
  Widget _buildHomePage(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    final diffV = maxV - minV;
    final highT = b == null || b.tempsC.isEmpty ? 0.0 : b.tempsC.reduce((a, v) => a > v ? a : v);
    final soc = b?.rsoc ?? 0;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      children: [
        Row(
          children: [
            _statusCol('Chg', b?.chargeMosOn ?? false, t('charge')),
            Container(width: 1, height: 28, color: Colors.white12),
            _statusCol('Dsg', b?.dischargeMosOn ?? false, t('discharge')),
            Container(width: 1, height: 28, color: Colors.white12),
            _statusCol('Bal.', (b?.balanceCells.isNotEmpty ?? false), t('sec_Balance')),
          ],
        ),
        const SizedBox(height: 12),

        // Dual-ring gauge with '0' and '100' labels
        Center(
          child: SizedBox(
            width: 236,
            height: 236,
            child: CustomPaint(
              painter: _JkGaugePainter(fraction: (soc / 100.0).clamp(0.0, 1.0)),
              child: Align(
                alignment: const Alignment(0, -0.14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$soc%',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: soc < 25 ? const Color(0xFFFF9F1C) : _green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _pill('${b?.voltageV.toStringAsFixed(2) ?? '0.00'}V'),
                    const SizedBox(height: 4),
                    _pill('${b?.currentA.toStringAsFixed(2) ?? '0.00'}A'),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Status banner: green check when Normal, amber warning when protections active or disconnected
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: b == null
                ? const Color(0xFF4D3200)
                : (b.protections.isNotEmpty ? _amber : const Color(0xFF143A1C)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                (b != null && b.protections.isEmpty)
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                color: (b != null && b.protections.isEmpty) ? _green : Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  b == null
                      ? t('tap_scan')
                      : (b.protections.isEmpty
                          ? t('no_prot')
                          : b.protections.map((x) => JbdI18n.trProt(c.lang, x)).join(', ')),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Card 1: 3-line 4-column metrics
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              _quadCol(maxV.toStringAsFixed(3), 'High Cell(V)', 'Highest Cell Voltage', _blue),
              _vDiv(),
              _quadCol(minV.toStringAsFixed(3), 'Low Cell(V)', 'Lowest Cell Voltage', _red),
              _vDiv(),
              _quadCol(diffV.toStringAsFixed(3), 'Volt.-Diff(V)', 'Voltage Difference', _green),
              _vDiv(),
              _quadCol('${b?.balanceCells.length ?? 0}', 'Bal. Cells', 'Active Balance', _green),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Card 2: 3-line 4-column metrics
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              _quadCol(b?.nominalAh.toStringAsFixed(1) ?? '0.0', 'Capacity(Ah)', 'Nominal Capacity', _green),
              _vDiv(),
              _quadCol(b?.remainingAh.toStringAsFixed(1) ?? '0.0', 'Rem. Cap.(Ah)', 'Remaining Capacity', _green),
              _vDiv(),
              _quadCol(highT.toStringAsFixed(1), 'High Temp.(°C)', 'Highest Temp.', _green),
              _vDiv(),
              _quadCol('${b?.cellCount ?? 0}S', 'Pack Type', 'Series Cells', _green),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Card 3: Current | Power | Bar | Status
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Current (A): ', style: TextStyle(color: _muted, fontSize: 13)),
                  Text(b?.currentA.toStringAsFixed(2) ?? '0.00',
                      style: const TextStyle(color: _green, fontSize: 14, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Text('Power (W): ', style: TextStyle(color: _muted, fontSize: 13)),
                  Text(b?.powerW.toStringAsFixed(1) ?? '0.0',
                      style: const TextStyle(color: _green, fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (soc / 100.0).clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: Colors.black,
                color: Colors.cyanAccent,
              ),
              const SizedBox(height: 8),
              Text(
                'Status: ${b == null ? 'Idle' : (b.currentA > 0.1 ? 'Charging' : (b.currentA < -0.1 ? 'Discharging' : 'Idle'))}',
                style: const TextStyle(color: _green, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusCol(String code, bool on, String sub) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$code ', style: const TextStyle(color: _muted, fontSize: 13)),
              Icon(Icons.circle, size: 7, color: on ? _green : _red),
              Text(on ? ' ON' : ' OFF',
                  style: TextStyle(color: on ? _green : _red, fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
          Text(sub, style: const TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      width: 98,
      padding: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: _green.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _quadCol(String val, String title, String sub, Color col) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: TextStyle(fontFamily: 'monospace', fontSize: 15, fontWeight: FontWeight.w700, color: col)),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center),
          Text(sub, style: const TextStyle(fontSize: 8.5, color: _muted),
              textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _vDiv() => Container(width: 1, height: 38, color: Colors.white12);

  // 3. SETTINGS PAGE (master Balancer toggle + 2-part rows with left label & right pill card)
  Widget _buildSettingsPage(BmsController c) {
    if (c.rawEeprom.isEmpty) {
      return Center(
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.black),
          onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
          child: Text(t('read_eeprom')),
        ),
      );
    }

    final funcRaw = c.dirtyRegs[29] ?? c.rawEeprom[29] ?? 0;
    final balEnabled = ((funcRaw >> 2) & 1) == 1;
    const order = ['Balance', 'Protection', 'Current', 'Temperature', 'Capacity', 'System'];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _card, foregroundColor: _green),
                onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
                child: Text(t('read_eeprom')),
              ),
              OutlinedButton(
                onPressed: c.onExportConfig,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, side: const BorderSide(color: Colors.white24)),
                child: Text(t('export_backup')),
              ),
              OutlinedButton(
                onPressed: c.onImportConfig,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, side: const BorderSide(color: Colors.white24)),
                child: Text(t('import_backup')),
              ),
              if (c.dirtyRegs.isNotEmpty)
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.black),
                  onPressed: c.busy ? null : c.onWriteEeprom,
                  child: Text('${t('save_eeprom')} (${c.dirtyRegs.length})'),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              // Master Balancer card with green ON pill toggle
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.circle, color: Colors.white, size: 8),
                    const SizedBox(width: 8),
                    const Text('Balancer', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        final next = balEnabled ? (funcRaw & ~(1 << 2)) : (funcRaw | (1 << 2));
                        c.onRegEdited(29, next);
                      },
                      child: Container(
                        width: 64,
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: balEnabled ? const Color(0xFF143D1B) : const Color(0xFF3A3A3A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: balEnabled ? _green : Colors.white24),
                        ),
                        child: Row(
                          mainAxisAlignment: balEnabled ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                          children: [
                            if (balEnabled)
                              const Text('ON', style: TextStyle(color: _green, fontSize: 11, fontWeight: FontWeight.w700)),
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: balEnabled ? _green : Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            ),
                            if (!balEnabled)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Text('OFF', style: TextStyle(color: Colors.white70, fontSize: 10)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              for (final sec in order) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_drop_down, color: _green, size: 20),
                      Text(t('sec_$sec'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                for (final r in JbdProtocol.eepromRegisters.where((x) => x.section == sec))
                  if (c.regControllers.containsKey(r.reg)) _jkSettingTwoPartRow(c, r),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _jkSettingTwoPartRow(BmsController c, RegisterDef r) {
    final ctrl = c.regControllers[r.reg]!;
    final (label, hint) = JbdI18n.trReg(c.lang, r.key);
    final isDirty = c.dirtyRegs.containsKey(r.reg);

    return Tooltip(
      message: hint,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 10.5, height: 1.2),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(
                      child: RichText(
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(text: r.key, style: const TextStyle(color: Colors.white, fontSize: 12)),
                            if (r.unit.isNotEmpty)
                              TextSpan(
                                text: ' (${r.unit}):',
                                style: const TextStyle(color: _green, fontSize: 12, fontWeight: FontWeight.w600),
                              )
                            else
                              const TextSpan(text: ':', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: 82,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(18)),
                      child: TextField(
                        controller: ctrl,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        style: TextStyle(color: isDirty ? Colors.amberAccent : _green, fontSize: 13.5, fontWeight: FontWeight.w600),
                        decoration: const InputDecoration(isDense: true, border: InputBorder.none),
                        onChanged: (txt) {
                          final parsed = double.tryParse(txt.replaceAll(',', '.'));
                          if (parsed != null && parsed >= r.minVal && parsed <= r.maxVal) {
                            c.onRegEdited(r.reg, JbdProtocol.encodeRegister(r, parsed));
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: isDirty && !c.busy ? c.onWriteEeprom : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: isDirty ? _green : const Color(0xFF555555),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'OK',
                          style: TextStyle(
                            color: isDirty ? Colors.black : Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JkGaugePainter extends CustomPainter {
  final double fraction;
  _JkGaugePainter({required this.fraction});

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = math.pi * 0.72;
    const sweepTotal = math.pi * 1.56;
    final outer = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    final inner = Rect.fromLTWH(26, 26, size.width - 52, size.height - 52);

    canvas.drawArc(
      outer,
      startAngle,
      sweepTotal,
      false,
      Paint()
        ..color = const Color(0xFF2E2E2E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    if (fraction > 0) {
      final sweep = sweepTotal * fraction;
      final gradient = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepTotal,
        colors: fraction < 0.25
            ? const [Color(0xFFFF9F1C), Color(0xFFFFC107)]
            : const [Color(0xFF2EE64B), Color(0xFF00D4FF)],
      );
      canvas.drawArc(
        outer,
        startAngle,
        sweep,
        false,
        Paint()
          ..shader = gradient.createShader(outer)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawArc(
      inner,
      startAngle,
      sweepTotal,
      false,
      Paint()
        ..color = const Color(0xFF2EE64B).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Draw '0' and '100' labels below inner arc ends, clear of center pills
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rLbl = (size.width / 2) - 24;
    void drawLbl(String txt, double ang) {
      final tp = TextPainter(
        text: TextSpan(text: txt, style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = cx + math.cos(ang) * rLbl - tp.width / 2;
      final dy = cy + math.sin(ang) * rLbl - tp.height / 2 + 12;
      tp.paint(canvas, Offset(dx, dy));
    }

    drawLbl('0', startAngle - 0.08);
    drawLbl('100', startAngle + sweepTotal + 0.08);
  }

  @override
  bool shouldRepaint(covariant _JkGaugePainter old) => old.fraction != fraction;
}
