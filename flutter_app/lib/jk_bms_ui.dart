import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

/// JK BMS UI (from user screenshots):
/// - Pure black #000000 background, #0E1A1A top bar with Bluetooth icon + burger menu
/// - Dual-ring circular SOC gauge (green/cyan/orange arc, 55.55V & 0.00A pills inside)
/// - Two 4-column dark-gray cards (#1E1E1E) for High/Low/Diff/Cap/Temp
/// - Settings rows with rounded black value pills (#2EE64B text) + circular OK buttons
/// - Bottom bar (#1A1A1A) with Status | Home | Settings (#2EE64B active)
class JkBmsShell extends StatefulWidget {
  final BmsController ctrl;
  const JkBmsShell({super.key, required this.ctrl});

  @override
  State<JkBmsShell> createState() => _JkBmsShellState();
}

class _JkBmsShellState extends State<JkBmsShell> {
  int _tabIdx = 1; // 0: Status, 1: Home, 2: Settings

  static const _bg = Color(0xFF000000);
  static const _topBar = Color(0xFF0E1A1A);
  static const _card = Color(0xFF1E1E1E);
  static const _bottomBar = Color(0xFF1A1A1A);
  static const _green = Color(0xFF2EE64B);
  static const _blue = Color(0xFF4DA6FF);
  static const _red = Color(0xFFFF4D4D);
  static const _amber = Color(0xFFB37400);
  static const _muted = Color(0xFF9E9E9E);

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  Widget _burgerMenu(BmsController c) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.menu, color: Colors.white),
      color: _card,
      onSelected: (val) {
        if (val == 'style:overkill') c.onStyleChanged(AppStyle.overkill);
        if (val == 'style:jkBms') c.onStyleChanged(AppStyle.jkBms);
        if (val == 'style:xiaoxiangClassic') c.onStyleChanged(AppStyle.xiaoxiangClassic);
        if (val == 'style:xiaoxiang') c.onStyleChanged(AppStyle.xiaoxiang);
        if (val.startsWith('lang:')) c.onLangChanged(val.substring(5));
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'style:jkBms', child: Text('JK BMS', style: TextStyle(color: _green))),
        const PopupMenuItem(value: 'style:overkill', child: Text('Overkill Solar', style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 'style:xiaoxiangClassic', child: Text('XiaoXiang 3.1 (Classic)', style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 'style:xiaoxiang', child: Text('XiaoXiang (New)', style: TextStyle(color: Colors.white))),
        const PopupMenuDivider(),
        for (final (code, name) in JbdI18n.languages)
          PopupMenuItem(
            value: 'lang:$code',
            child: Text('$name${c.lang == code ? ' ✓' : ''}', style: const TextStyle(color: Colors.white)),
          ),
      ],
    );
  }

  void _showBleModal(BmsController c) {
    if (!c.scanning && c.devices.isEmpty) c.onToggleScan();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _card,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(t('scan'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              trailing: TextButton(
                onPressed: () {
                  c.onToggleScan();
                  setModalState(() {});
                },
                child: Text(c.scanning ? 'Stop' : t('scan'), style: const TextStyle(color: _green)),
              ),
            ),
            const Divider(height: 1, color: Colors.white12),
            SizedBox(
              height: 260,
              child: c.devices.isEmpty
                  ? Center(child: Text(c.statusMsg, style: const TextStyle(color: _muted)))
                  : ListView.builder(
                      itemCount: c.devices.length,
                      itemBuilder: (_, i) {
                        final d = c.devices[i];
                        return ListTile(
                          leading: const Icon(Icons.bluetooth, color: _green),
                          title: Text(d.name ?? '(unnamed)', style: const TextStyle(color: Colors.white)),
                          subtitle: Text('${d.deviceId} • ${d.rssi ?? '--'} dBm', style: const TextStyle(color: _muted)),
                          onTap: () {
                            Navigator.pop(ctx);
                            c.onConnectDevice(d.deviceId);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar (#0E1A1A) with Bluetooth icon left, name/uptime center, burger menu right
            Container(
              height: 46,
              color: _topBar,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.bluetooth, color: c.ble.isConnected ? _green : Colors.white),
                    onPressed: () => _showBleModal(c),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        c.ble.isConnected ? '${c.hw ?? 'JBD'} • SW ${c.basic?.swVersion ?? ''}' : 'OpenJBD (Tap BT)',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  _burgerMenu(c),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tabIdx,
                children: [
                  _buildStatusPage(c),
                  _buildHomePage(c),
                  _buildSettingsPage(c),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIdx,
        onTap: (i) => setState(() => _tabIdx = i),
        backgroundColor: _bottomBar,
        selectedItemColor: _green,
        unselectedItemColor: _muted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.tune), label: t('cells')),
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: t('tab_monitor')),
          BottomNavigationBarItem(icon: const Icon(Icons.settings_outlined), label: t('tab_settings')),
        ],
      ),
    );
  }

  // 1. STATUS PAGE (Cells + MOSFETs + Service)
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

  // 2. HOME PAGE (1:1 JK BMS screenshots)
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
        // Top Chg / Dsg / Bal status row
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

        // Dual-ring Gauge
        Center(
          child: SizedBox(
            width: 210,
            height: 210,
            child: CustomPaint(
              painter: _JkGaugePainter(fraction: (soc / 100.0).clamp(0.0, 1.0)),
              child: Center(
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
        const SizedBox(height: 10),

        // Amber alert / status banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: (b != null && b.protections.isNotEmpty) ? _amber : const Color(0xFF4D3200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white70, size: 18),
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

        // Card 1: High Cell | Low Cell | Volt. Diff | Bal. Curr
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              _quadCol(maxV.toStringAsFixed(3), 'High Cell(V)', _blue),
              _vDiv(),
              _quadCol(minV.toStringAsFixed(3), 'Low Cell(V)', _red),
              _vDiv(),
              _quadCol(diffV.toStringAsFixed(3), 'Volt. Diff(V)', _green),
              _vDiv(),
              _quadCol('${b?.balanceCells.length ?? 0}', 'Bal. Cells', _green),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Card 2: Capacity | Rem. Cap | High Temp | Cell Count
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              _quadCol(b?.nominalAh.toStringAsFixed(1) ?? '0.0', 'Capacity(Ah)', _green),
              _vDiv(),
              _quadCol(b?.remainingAh.toStringAsFixed(1) ?? '0.0', 'Rem. Cap.(Ah)', _green),
              _vDiv(),
              _quadCol(highT.toStringAsFixed(1), 'High Temp.(°C)', _green),
              _vDiv(),
              _quadCol('${b?.cellCount ?? 0}S', 'Pack Type', _green),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Card 3: Current | Power | Status
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Current (A): ', style: const TextStyle(color: _muted, fontSize: 13)),
                  Text(b?.currentA.toStringAsFixed(2) ?? '0.00', style: const TextStyle(color: _green, fontSize: 14, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('Power (W): ', style: const TextStyle(color: _muted, fontSize: 13)),
                  Text(b?.powerW.toStringAsFixed(1) ?? '0.0', style: const TextStyle(color: _green, fontSize: 14, fontWeight: FontWeight.w700)),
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
              Text(on ? ' ON' : ' OFF', style: TextStyle(color: on ? _green : _red, fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
          Text(sub, style: const TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      width: 96,
      padding: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: _green.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600))),
    );
  }

  Widget _quadCol(String val, String label, Color col) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: TextStyle(fontFamily: 'monospace', fontSize: 16, fontWeight: FontWeight.w700, color: col)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: _muted), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _vDiv() => Container(width: 1, height: 34, color: Colors.white12);

  // 3. SETTINGS PAGE (JK BMS pill rows with OK buttons)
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

    const order = ['Balance', 'Protection', 'Current', 'Temperature', 'Capacity', 'System'];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _card, foregroundColor: _green),
                onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
                child: Text(t('read_eeprom')),
              ),
              const Spacer(),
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
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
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
                  if (c.regControllers.containsKey(r.reg)) _jkSettingPillRow(c, r),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _jkSettingPillRow(BmsController c, RegisterDef r) {
    final ctrl = c.regControllers[r.reg]!;
    final (label, hint) = JbdI18n.trReg(c.lang, r.key);
    final isDirty = c.dirtyRegs.containsKey(r.reg);

    return Tooltip(
      message: hint,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(24)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$label${r.unit.isNotEmpty ? ' (${r.unit})' : ''}:',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            Container(
              width: 94,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(18)),
              child: TextField(
                controller: ctrl,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                style: TextStyle(color: isDirty ? Colors.amberAccent : _green, fontSize: 14, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(isDense: true, border: InputBorder.none),
                onChanged: (txt) {
                  final parsed = double.tryParse(txt.replaceAll(',', '.'));
                  if (parsed != null && parsed >= r.minVal && parsed <= r.maxVal) {
                    c.onRegEdited(r.reg, JbdProtocol.encodeRegister(r, parsed));
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: isDirty && !c.busy ? c.onWriteEeprom : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isDirty ? _green : const Color(0xFF4A4A4A),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text('OK', style: TextStyle(color: isDirty ? Colors.black : Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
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
    final outer = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    final inner = Rect.fromLTWH(22, 22, size.width - 44, size.height - 44);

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
    canvas.drawArc(
      outer,
      startAngle,
      sweepTotal * fraction,
      false,
      Paint()
        ..color = fraction < 0.25 ? const Color(0xFFFF9F1C) : const Color(0xFF2EE64B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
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
  }

  @override
  bool shouldRepaint(covariant _JkGaugePainter old) => old.fraction != fraction;
}
