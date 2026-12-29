import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'inside_about_sheet.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

/// Authentic XiaoXiang BMS 3.1.1026 UI ported from decompiled XML/Java/assets:
/// - Left navigation Drawer (menu.xml) with extracted PNG icons & menu_connected_bg.png
/// - Original main_board_bg.png blue-teal background
/// - Ported GaugeView (outer 270° arc, 60 radial ticks, needle, italicized SOC%, bottom capacity arc)
/// - 3 staggered colored circles (#41A8FD Temp, #FFA500 Rem. Ah, #7CCD7C Current)
/// - 2 translucent 4-column summary rows (baseinfo_1 & baseinfo_2)
class XiaoXiangClassicShell extends StatefulWidget {
  final BmsController ctrl;
  const XiaoXiangClassicShell({super.key, required this.ctrl});

  @override
  State<XiaoXiangClassicShell> createState() => _XiaoXiangClassicShellState();
}

class _XiaoXiangClassicShellState extends State<XiaoXiangClassicShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _pageIdx = 0; // 0: Dashboard, 1: Cells, 2: Params, 3: Devices, 4: About/InsideOut
  String? _openParamSection;

  static const _listBg = Color(0xFFF5F5F5);
  static const _textDark = Color(0xFF3E3E39);
  static const _green = Color(0xFF75B640);
  static const _red = Color(0xFFE12328);
  static const _blue = Color(0xFF4F9EF6);

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  Widget _uiBtn(BmsController c, {bool light = false}) {
    return TextButton.icon(
      onPressed: () => showInsideOutModal(context, c),
      icon: Icon(Icons.layers_outlined, size: 16, color: light ? Colors.white : _blue),
      label: Text('UI', style: TextStyle(color: light ? Colors.white : _blue, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }

  Widget _assetIcon(String name, double size, IconData fallback, {Color? color}) {
    return Image.asset(
      'assets/xiaoxiang/$name',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(fallback, size: size, color: color ?? _textDark),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    final isDashboard = _pageIdx == 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDashboard ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDashboard ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: isDashboard ? const Color(0xFF0D4A8C) : _listBg,
        systemNavigationBarIconBrightness: isDashboard ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: isDashboard ? const Color(0xFF0D4A8C) : _listBg,
        drawer: _buildDrawer(c),
        body: SafeArea(
          child: Column(
            children: [
              if (c.busy)
                const LinearProgressIndicator(minHeight: 2, color: Colors.white, backgroundColor: Color(0xFF0D4A8C)),
              Expanded(
                child: IndexedStack(
                  index: _pageIdx,
                  children: [
                    _buildDashboard(c),
                    _buildCellsPage(c),
                    _buildParamsPage(c),
                    _buildDevicesPage(c),
                    Column(
                      children: [
                        _subHeader(c, t('ui_and_about')),
                        Expanded(child: InsideOutHubView(ctrl: c)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BmsController c) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 190,
            decoration: const BoxDecoration(
              color: Color(0xFF1E75AD),
              image: DecorationImage(
                image: AssetImage('assets/xiaoxiang/menu_connected_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _assetIcon(
                  c.ble.isConnected ? 'con_state_linked.png' : 'con_state_unlinked.png',
                  74,
                  c.ble.isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _pageIdx = 3);
                  },
                  child: Text(c.ble.isConnected ? (c.hw ?? t('connected')) : t('connect')),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerRow('dashboard.png', Icons.speed, t('tab_monitor'), 0),
                _drawerRow('battery_state_ico.png', Icons.battery_std, t('cells'), 1),
                _drawerRow('param_list_ico.png', Icons.list_alt, t('tab_settings'), 2),
                _drawerRow('param_setting_ico.png', Icons.bluetooth, t('scan'), 3),
                _drawerRow('aboutus.png', Icons.info_outline, t('ui_and_about'), 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerRow(String img, IconData fallback, String label, int page) {
    return Column(
      children: [
        ListTile(
          leading: _assetIcon(img, 22, fallback),
          title: Text(label, style: const TextStyle(color: Color(0xFF6B6B6B), fontSize: 15)),
          selected: _pageIdx == page,
          onTap: () {
            Navigator.pop(context);
            setState(() => _pageIdx = page);
          },
        ),
        const Divider(height: 1, color: Color(0xFFE5E5E5)),
      ],
    );
  }

  Widget _subHeader(BmsController c, String title, {Widget? trailing}) {
    return Container(
      height: 50,
      color: _listBg,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: _textDark),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _textDark)),
          ),
          ?trailing,
          _uiBtn(c),
        ],
      ),
    );
  }

  // 1. Authentic frag_dashboard.xml
  Widget _buildDashboard(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    final diffMv = (maxV - minV) * 1000.0;
    final avgTemp = b == null || b.tempsC.isEmpty
        ? '-'
        : (b.tempsC.reduce((a, v) => a + v) / b.tempsC.length).toStringAsFixed(1);

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/xiaoxiang/main_board_bg.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  icon: _assetIcon('menu_btn_ico.png', 24, Icons.menu, color: Colors.white),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      c.ble.isConnected ? (c.hw ?? 'OpenJBD') : 'OpenJBD',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                _uiBtn(c, light: true),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                // Ported GaugeView (240x240)
                Center(
                  child: SizedBox(
                    width: 240,
                    height: 240,
                    child: CustomPaint(
                      painter: _XiaoXiangGaugePainter(socPercent: b?.rsoc ?? 0),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${b?.rsoc ?? 0}%',
                              style: const TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.w300,
                                fontStyle: FontStyle.italic,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${b?.voltageV.toStringAsFixed(2) ?? '0.00'} V',
                              style: const TextStyle(fontSize: 18, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 3 staggered colored circles (#41A8FD Temp, #FFA500 Rem.Ah, #7CCD7C Current)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ovalStat(avgTemp, '°C', const Color(0xFF41A8FD)),
                      Padding(
                        padding: const EdgeInsets.only(top: 22),
                        child: _ovalStat(b?.remainingAh.toStringAsFixed(1) ?? '-', 'Ah', const Color(0xFFFFA500)),
                      ),
                      _ovalStat(b?.currentA.toStringAsFixed(1) ?? '-', 'A', const Color(0xFF7CCD7C)),
                    ],
                  ),
                ),

                // baseinfo_1
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white24)),
                  ),
                  child: Row(
                    children: [
                      _fourCol('Capacity (Ah)', b?.nominalAh.toStringAsFixed(1) ?? '-'),
                      Container(width: 1, height: 28, color: Colors.white24),
                      _fourCol(t('power'), b != null ? '${b.powerW.toStringAsFixed(1)}W' : '-'),
                      Container(width: 1, height: 28, color: Colors.white24),
                      _fourCol('V Range', c.cells.isEmpty ? '-' : '${minV.toStringAsFixed(2)}~${maxV.toStringAsFixed(2)}'),
                      Container(width: 1, height: 28, color: Colors.white24),
                      _fourCol('Diff', c.cells.isEmpty ? '-' : '${diffMv.toStringAsFixed(0)}mV'),
                    ],
                  ),
                ),

                // baseinfo_2
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text(t('charge'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            Switch(
                              value: b?.chargeMosOn ?? false,
                              activeThumbColor: Colors.white,
                              activeTrackColor: _green,
                              onChanged: b == null ? null : (v) => c.onToggleMos(true, v),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(t('discharge'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            Switch(
                              value: b?.dischargeMosOn ?? false,
                              activeThumbColor: Colors.white,
                              activeTrackColor: _green,
                              onChanged: b == null ? null : (v) => c.onToggleMos(false, v),
                            ),
                          ],
                        ),
                      ),
                      _fourCol(
                        t('protections'),
                        b == null ? '-' : (b.protections.isEmpty ? 'OK' : '${b.protections.length}!'),
                      ),
                      _fourCol('Balance', b == null ? '-' : (b.balanceCells.isEmpty ? 'OFF' : '${b.balanceCells.length}C')),
                    ],
                  ),
                ),

                // 2-column cell voltage grid
                if (c.cells.isNotEmpty)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 30,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: c.cells.length,
                    itemBuilder: (_, idx) {
                      final v = c.cells[idx];
                      final isBal = b?.balanceCells.contains(idx + 1) ?? false;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Text('#${idx + 1}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            const Spacer(),
                            Text(
                              '${v.toStringAsFixed(3)}V${isBal ? ' *' : ''}',
                              style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          // Bottom 3-icon toolbar from frag_dashboard.xml
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => setState(() => _pageIdx = 2),
                  icon: _assetIcon('healthcheck.png', 28, Icons.settings, color: Colors.white),
                ),
                IconButton(
                  onPressed: () => setState(() => _pageIdx = 1),
                  icon: _assetIcon('up.png', 28, Icons.keyboard_arrow_up, color: Colors.white),
                ),
                IconButton(
                  onPressed: () => setState(() => _pageIdx = 4),
                  icon: _assetIcon('timeline1.png', 28, Icons.info_outline, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ovalStat(String val, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 74,
          height: 74,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Text(val, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }

  Widget _fourCol(String label, String val) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(val, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // 2. Cells list
  Widget _buildCellsPage(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    return Column(
      children: [
        _subHeader(
          c,
          t('cells'),
          trailing: c.cells.isEmpty
              ? null
              : Text('Δ ${((maxV - minV) * 1000).toStringAsFixed(1)} mV', style: const TextStyle(color: _blue)),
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

  // 3. Parameters list using extracted list_icon_enter_normal.png
  Widget _buildParamsPage(BmsController c) {
    if (_openParamSection != null) {
      final sec = _openParamSection!;
      return Column(
        children: [
          Container(
            height: 50,
            color: _listBg,
            padding: const EdgeInsets.symmetric(horizontal: 6),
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
                    style: FilledButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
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
                      style: FilledButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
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
                            return Material(
                              color: Colors.white,
                              child: SwitchListTile(
                                title: Text(label, style: const TextStyle(color: _textDark)),
                                subtitle: hint.isEmpty ? null : Text(hint, style: const TextStyle(fontSize: 11)),
                                value: ((funcRaw >> bit) & 1) == 1,
                                activeThumbColor: _blue,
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
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                              ),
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
        _subHeader(
          c,
          t('tab_settings'),
          trailing: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
            child: Text(t('read_eeprom')),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: cats.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, idx) {
              final sec = cats[idx];
              return Material(
                color: Colors.white,
                child: ListTile(
                  title: Text(t('sec_$sec'), style: const TextStyle(color: _textDark)),
                  trailing: _assetIcon('list_icon_enter_normal.png', 16, Icons.chevron_right, color: Colors.grey),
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
        _subHeader(
          c,
          t('scan'),
          trailing: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: c.scanning ? null : c.onToggleScan,
            child: Text(c.scanning ? '...' : t('scan')),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: c.devices.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final d = c.devices[i];
              return Material(
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.bluetooth, color: _blue),
                  title: Text(d.name ?? '(unnamed)', style: const TextStyle(color: _textDark)),
                  subtitle: Text('${d.deviceId}  •  ${d.rssi ?? '--'} dBm', style: const TextStyle(color: Colors.grey)),
                  onTap: () {
                    c.onConnectDevice(d.deviceId);
                    setState(() => _pageIdx = 0);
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

/// Port of `com.jiabaida.bms.view.GaugeView`:
/// - Outer 270° arc (#7AC5CD track / #00FFFF active)
/// - 60 radial tick marks inside
/// - Pointer needle (#00BFFF)
/// - Bottom capacity arc (47° start, 86° sweep, #7CFC00 / #87CEEB)
class _XiaoXiangGaugePainter extends CustomPainter {
  final int socPercent;
  _XiaoXiangGaugePainter({required this.socPercent});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final frac = (socPercent / 100.0).clamp(0.0, 1.0);

    const startRad = 135 * math.pi / 180;
    const totalRad = 270 * math.pi / 180;
    final activeRad = totalRad * frac;

    final outerRect = Rect.fromLTRB(12, 12, w - 12, h - 12);
    canvas.drawArc(
      outerRect,
      startRad,
      totalRad,
      false,
      Paint()
        ..color = const Color(0xFF7AC5CD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    if (activeRad > 0) {
      canvas.drawArc(
        outerRect,
        startRad,
        activeRad,
        false,
        Paint()
          ..color = const Color(0xFF00FFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10,
      );
    }

    // 60 radial tick lines
    final tickOuter = (w / 2) - 22;
    final tickInner = tickOuter - 12;
    const tickCount = 60;
    for (var i = 0; i <= tickCount; i++) {
      final a = startRad + (totalRad / tickCount) * i;
      final active = (i / tickCount) <= frac;
      final p1 = Offset(cx + math.cos(a) * tickInner, cy + math.sin(a) * tickInner);
      final p2 = Offset(cx + math.cos(a) * tickOuter, cy + math.sin(a) * tickOuter);
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = active ? const Color(0xFF00FFFF) : const Color(0xFF7AC5CD)
          ..strokeWidth = i % 10 == 0 ? 2.5 : 1.3,
      );
    }

    // Pointer needle (#00BFFF)
    final needleAngle = startRad + activeRad;
    final np1 = Offset(cx + math.cos(needleAngle) * (tickInner - 14), cy + math.sin(needleAngle) * (tickInner - 14));
    final np2 = Offset(cx + math.cos(needleAngle) * (w / 2 - 12), cy + math.sin(needleAngle) * (w / 2 - 12));
    canvas.drawLine(
      np1,
      np2,
      Paint()
        ..color = const Color(0xFF00BFFF)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Bottom capacity arc (47°..133°)
    final capRect = Rect.fromLTRB(12, 12, w - 12, h - 12);
    const capStart = 47 * math.pi / 180;
    const capSweep = 86 * math.pi / 180;
    canvas.drawArc(
      capRect,
      capStart,
      capSweep,
      false,
      Paint()
        ..color = const Color(0xFF87CEEB).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    canvas.drawArc(
      capRect,
      capStart + capSweep * (1 - frac),
      capSweep * frac,
      false,
      Paint()
        ..color = socPercent > 25 ? const Color(0xFF7CFC00) : const Color(0xFFFF3B30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
  }

  @override
  bool shouldRepaint(covariant _XiaoXiangGaugePainter old) => old.socPercent != socPercent;
}
