import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

/// Classic XiaoXiang BMS 3.1.1026 UI:
/// - Blue-to-teal gradient dashboard (#0D4A8C -> #1E75AD -> #63CDD9) with large white GaugeView
/// - Dark bottom bar (#272A2E) with #4F9EF6 active accent
/// - Clean white/light-gray (#F5F5F5) parameter list
class XiaoXiangClassicShell extends StatefulWidget {
  final BmsController ctrl;
  const XiaoXiangClassicShell({super.key, required this.ctrl});

  @override
  State<XiaoXiangClassicShell> createState() => _XiaoXiangClassicShellState();
}

class _XiaoXiangClassicShellState extends State<XiaoXiangClassicShell> {
  int _tabIdx = 0; // 0: Dashboard, 1: Cells, 2: Params, 3: Devices
  String? _openParamSection;

  static const _bottomBg = Color(0xFF272A2E);
  static const _bottomActive = Color(0xFF4F9EF6);
  static const _bottomMuted = Color(0xFF9DA0A4);
  static const _listBg = Color(0xFFF5F5F5);
  static const _textDark = Color(0xFF3E3E39);
  static const _green = Color(0xFF75B640);
  static const _red = Color(0xFFE12328);

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  Widget _menuBtn(BmsController c, Color iconColor) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: iconColor),
      onSelected: (val) {
        if (val == 'style:overkill') c.onStyleChanged(AppStyle.overkill);
        if (val == 'style:jkBms') c.onStyleChanged(AppStyle.jkBms);
        if (val == 'style:xiaoxiang') c.onStyleChanged(AppStyle.xiaoxiang);
        if (val == 'style:xiaoxiangClassic') c.onStyleChanged(AppStyle.xiaoxiangClassic);
        if (val.startsWith('lang:')) c.onLangChanged(val.substring(5));
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'style:overkill', child: Text('Overkill Solar')),
        const PopupMenuItem(value: 'style:jkBms', child: Text('JK BMS')),
        const PopupMenuItem(value: 'style:xiaoxiangClassic', child: Text('XiaoXiang 3.1 (Classic)')),
        const PopupMenuItem(value: 'style:xiaoxiang', child: Text('XiaoXiang (New)')),
        const PopupMenuDivider(),
        for (final (code, name) in JbdI18n.languages)
          PopupMenuItem(value: 'lang:$code', child: Text('$name${c.lang == code ? ' ✓' : ''}')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    return Scaffold(
      backgroundColor: _tabIdx == 0 ? const Color(0xFF0D4A8C) : _listBg,
      body: SafeArea(
        child: IndexedStack(
          index: _tabIdx,
          children: [
            _buildDashboard(c),
            _buildCellsPage(c),
            _buildParamsPage(c),
            _buildDevicesPage(c),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIdx,
        onTap: (i) => setState(() => _tabIdx = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: _bottomBg,
        selectedItemColor: _bottomActive,
        unselectedItemColor: _bottomMuted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.speed), label: t('tab_monitor')),
          BottomNavigationBarItem(icon: const Icon(Icons.battery_std), label: t('cells')),
          BottomNavigationBarItem(icon: const Icon(Icons.settings), label: t('tab_settings')),
          BottomNavigationBarItem(icon: const Icon(Icons.bluetooth), label: t('scan')),
        ],
      ),
    );
  }

  // 1. Classic Blue-Teal Gradient Dashboard + White GaugeView
  Widget _buildDashboard(BmsController c) {
    final b = c.basic;
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/xiaoxiang_bg.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const SizedBox(width: 40),
                Expanded(
                  child: Center(
                    child: Text(
                      c.ble.isConnected ? (c.hw ?? 'OpenJBD') : 'OpenJBD',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                _menuBtn(c, Colors.white),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                const SizedBox(height: 10),
                Center(
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: CustomPaint(
                      painter: _ClassicGaugePainter(fraction: ((b?.rsoc ?? 0) / 100.0).clamp(0.0, 1.0)),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${b?.rsoc ?? 0}%',
                              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w300, color: Colors.white),
                            ),
                            Text(
                              '${b?.voltageV.toStringAsFixed(2) ?? '0.00'} V',
                              style: const TextStyle(fontSize: 18, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _metricTile('${b?.currentA.toStringAsFixed(2) ?? '0.00'} A', t('charge')),
                    _metricTile('${b?.powerW.toStringAsFixed(1) ?? '0.0'} W', t('power')),
                    _metricTile(
                      b == null ? '-- Ah' : '${b.remainingAh.toStringAsFixed(1)}/${b.nominalAh.toStringAsFixed(1)}Ah',
                      '${t('cycles')}: ${b?.cycles ?? 0}',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(t('charge'), style: const TextStyle(color: Colors.white, fontSize: 15)),
                          const Spacer(),
                          Switch(
                            value: b?.chargeMosOn ?? false,
                            activeThumbColor: Colors.white,
                            activeTrackColor: _green,
                            onChanged: b == null ? null : (v) => c.onToggleMos(true, v),
                          ),
                          const SizedBox(width: 16),
                          Text(t('discharge'), style: const TextStyle(color: Colors.white, fontSize: 15)),
                          const Spacer(),
                          Switch(
                            value: b?.dischargeMosOn ?? false,
                            activeThumbColor: Colors.white,
                            activeTrackColor: _green,
                            onChanged: b == null ? null : (v) => c.onToggleMos(false, v),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${t('temps')}: ${b == null || b.tempsC.isEmpty ? '--' : b.tempsC.map((v) => '${v.toStringAsFixed(1)}°C').join('  |  ')}',
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          b == null
                              ? '${t('protections')}: --'
                              : (b.protections.isEmpty
                                  ? t('no_prot')
                                  : b.protections.map((x) => JbdI18n.trProt(c.lang, x)).join(', ')),
                          style: TextStyle(
                            color: b != null && b.protections.isNotEmpty ? const Color(0xFFFFB4B4) : Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricTile(String val, String label) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  // 2. Cells & Controls
  Widget _buildCellsPage(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    return Column(
      children: [
        Container(
          color: _listBg,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Text(t('cells'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _textDark)),
              const Spacer(),
              if (c.cells.isNotEmpty)
                Text('Δ ${((maxV - minV) * 1000).toStringAsFixed(1)} mV', style: const TextStyle(color: _bottomActive)),
              _menuBtn(c, _textDark),
            ],
          ),
        ),
        Expanded(
          child: c.cells.isEmpty
              ? Center(child: Text(t('tap_scan'), style: const TextStyle(color: Colors.grey)))
              : ListView.separated(
                  itemCount: c.cells.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, idx) {
                    final v = c.cells[idx];
                    final isMin = v == minV;
                    final isMax = v == maxV;
                    final isBal = b?.balanceCells.contains(idx + 1) ?? false;
                    return Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          Text('Cell ${idx + 1}', style: const TextStyle(fontSize: 14, color: _textDark)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: ((v - 2.8) / (4.25 - 2.8)).clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: _listBg,
                              color: isMin ? _red : _green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${v.toStringAsFixed(3)} V${isBal ? ' [BAL]' : ''}${isMax ? ' MAX' : (isMin ? ' MIN' : '')}',
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 14, color: _textDark),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // 3. Parameters (Classic #F5F5F5 list -> detail)
  Widget _buildParamsPage(BmsController c) {
    if (_openParamSection != null) {
      final sec = _openParamSection!;
      return Column(
        children: [
          Container(
            color: _listBg,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: _textDark),
                  onPressed: () => setState(() => _openParamSection = null),
                ),
                Text(t('sec_$sec'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _textDark)),
                const Spacer(),
                if (c.dirtyRegs.isNotEmpty)
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _bottomActive, foregroundColor: Colors.white),
                    onPressed: c.busy ? null : c.onWriteEeprom,
                    child: Text(t('save_eeprom')),
                  ),
              ],
            ),
          ),
          Expanded(
            child: c.rawEeprom.isEmpty
                ? Center(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _bottomActive, foregroundColor: Colors.white),
                      onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
                      child: Text(t('read_eeprom')),
                    ),
                  )
                : ListView(
                    children: [
                      if (sec == 'Flags') ...[
                        for (final (bit, key) in JbdProtocol.functionBits)
                          Builder(builder: (_) {
                            final (label, hint) = JbdI18n.trFunc(c.lang, key);
                            final funcRaw = c.dirtyRegs[29] ?? c.rawEeprom[29] ?? 0;
                            return Container(
                              color: Colors.white,
                              child: SwitchListTile(
                                title: Text(label, style: const TextStyle(color: _textDark)),
                                subtitle: hint.isEmpty ? null : Text(hint, style: const TextStyle(fontSize: 11)),
                                value: ((funcRaw >> bit) & 1) == 1,
                                activeThumbColor: _bottomActive,
                                onChanged: (v) {
                                  c.onRegEdited(29, v ? (funcRaw | (1 << bit)) : (funcRaw & ~(1 << bit)));
                                },
                              ),
                            );
                          }),
                      ] else
                        for (final r in JbdProtocol.eepromRegisters.where((x) => x.section == sec))
                          if (c.regControllers.containsKey(r.reg))
                            Container(
                              color: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(JbdI18n.trReg(c.lang, r.key).$1, style: const TextStyle(color: _textDark)),
                                  ),
                                  SizedBox(
                                    width: 90,
                                    child: TextField(
                                      controller: c.regControllers[r.reg],
                                      style: const TextStyle(color: _textDark),
                                      decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                                      onChanged: (txt) {
                                        final parsed = double.tryParse(txt.replaceAll(',', '.'));
                                        if (parsed != null && parsed >= r.minVal && parsed <= r.maxVal) {
                                          c.onRegEdited(r.reg, JbdProtocol.encodeRegister(r, parsed));
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  SizedBox(width: 36, child: Text(r.unit, style: const TextStyle(color: Colors.grey))),
                                ],
                              ),
                            ),
                    ],
                  ),
          ),
        ],
      );
    }

    const cats = ['System', 'Protection', 'Current', 'Temperature', 'Balance', 'Capacity', 'Flags'];
    return Column(
      children: [
        Container(
          color: _listBg,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Text(t('tab_settings'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _textDark)),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _bottomActive, foregroundColor: Colors.white),
                onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
                child: Text(t('read_eeprom')),
              ),
              _menuBtn(c, _textDark),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: cats.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, idx) {
              final sec = cats[idx];
              return Container(
                color: Colors.white,
                child: ListTile(
                  title: Text(t('sec_$sec'), style: const TextStyle(color: _textDark)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () {
                    if (c.rawEeprom.isEmpty && c.ble.isConnected && !c.busy) c.onReadEeprom();
                    setState(() => _openParamSection = sec);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // 4. Devices
  Widget _buildDevicesPage(BmsController c) {
    return Column(
      children: [
        Container(
          color: _listBg,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _bottomActive, foregroundColor: Colors.white),
                onPressed: c.scanning ? null : c.onToggleScan,
                child: Text(c.scanning ? '...' : t('scan')),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(c.statusMsg, style: const TextStyle(color: Colors.grey, fontSize: 12))),
              _menuBtn(c, _textDark),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: c.devices.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final d = c.devices[i];
              return Container(
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.bluetooth, color: _bottomActive),
                  title: Text(d.name ?? '(unnamed)', style: const TextStyle(color: _textDark)),
                  subtitle: Text('${d.deviceId}  •  ${d.rssi ?? '--'} dBm', style: const TextStyle(color: Colors.grey)),
                  onTap: () {
                    c.onConnectDevice(d.deviceId);
                    setState(() => _tabIdx = 0);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ClassicGaugePainter extends CustomPainter {
  final double fraction;
  _ClassicGaugePainter({required this.fraction});

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;
    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    final bg = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final fg = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepTotal, false, bg);
    canvas.drawArc(rect, startAngle, sweepTotal * fraction, false, fg);
  }

  @override
  bool shouldRepaint(covariant _ClassicGaugePainter old) => old.fraction != fraction;
}
