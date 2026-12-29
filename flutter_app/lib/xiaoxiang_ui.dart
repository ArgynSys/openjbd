import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'inside_about_sheet.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

/// Modern light OpenJBD interface with monitoring and configuration views.
class XiaoXiangShell extends StatefulWidget {
  final BmsController ctrl;
  const XiaoXiangShell({super.key, required this.ctrl});

  @override
  State<XiaoXiangShell> createState() => _XiaoXiangShellState();
}

class _XiaoXiangShellState extends State<XiaoXiangShell> {
  int _tabIdx = 0; // 0: RT, 1: Control, 2: Parameter, 3: BLE, 4: UI / About
  String? _openParamSection;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const _cyan = Color(0xFF00BCE4);
  static const _bg = Color(0xFFF5F7FA);
  static const _card = Color(0xFFFFFFFF);
  static const _text = Color(0xFF1F2937);
  static const _muted = Color(0xFF6B7280);
  static const _divider = Color(0xFFE5E7EB);

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    final titles = [t('tab_monitor'), t('service_actions'), t('tab_settings'), 'BLE', t('ui_and_about')];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_tabIdx == 2 && _openParamSection != null) {
          setState(() => _openParamSection = null);
        } else if (_tabIdx != 0) {
          setState(() => _tabIdx = 0);
        } else {
          c.onRootBack();
        }
      },
      child: Theme(
      data: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.light(primary: _cyan, surface: _card),
        useMaterial3: true,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _cyan,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: (_tabIdx == 2 && _openParamSection != null)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => setState(() => _openParamSection = null),
                )
              : null,
          title: Text(
            (_tabIdx == 2 && _openParamSection != null) ? t('sec_$_openParamSection') : titles[_tabIdx],
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          actions: [
            TextButton.icon(
              onPressed: () => showInsideOutModal(context, c),
              icon: const Icon(Icons.layers_outlined, color: Colors.white, size: 18),
              label: const Text('UI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        body: Column(
          children: [
            if (c.busy)
              const LinearProgressIndicator(minHeight: 2, color: _cyan, backgroundColor: _bg),
            Expanded(
              child: IndexedStack(
                index: _tabIdx,
                children: [
                  _buildRtPage(c),
                  _buildControlPage(c),
                  _buildParameterPage(c),
                  _buildDevicesPage(c),
                  InsideOutHubView(ctrl: c),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tabIdx,
          onTap: (i) => setState(() => _tabIdx = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: _card,
          selectedItemColor: _cyan,
          unselectedItemColor: _muted,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.speed), label: t('tab_monitor')),
            BottomNavigationBarItem(icon: const Icon(Icons.tune), label: t('tab_control')),
            BottomNavigationBarItem(icon: const Icon(Icons.hexagon_outlined), label: t('tab_parameter')),
            BottomNavigationBarItem(icon: const Icon(Icons.bluetooth), label: t('tab_ble')),
            BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: t('tab_ui_about')),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildRtPage(BmsController c) {
    final b = c.basic;
    final minV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a < v ? a : v);
    final maxV = c.cells.isEmpty ? 0.0 : c.cells.reduce((a, v) => a > v ? a : v);
    final deltaMv = (maxV - minV) * 1000.0;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _divider),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 104,
                height: 104,
                child: CustomPaint(
                  painter: _ArcGaugePainter(
                    fraction: ((b?.rsoc ?? 0) / 100.0).clamp(0.0, 1.0),
                    trackColor: const Color(0xFFE0F7FC),
                    fillColor: _cyan,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${b?.rsoc ?? '--'}%',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _text)),
                        const Text('SOC', style: TextStyle(fontSize: 11, color: _muted)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${b?.voltageV.toStringAsFixed(2) ?? '--'} V',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: _cyan)),
                    const SizedBox(height: 4),
                    Text(
                      b == null
                          ? '-- A  •  -- W'
                          : '${b.currentA >= 0 ? '+' : ''}${b.currentA.toStringAsFixed(2)} A  •  ${b.powerW.toStringAsFixed(1)} W',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      b == null
                          ? '-- / -- Ah'
                          : '${b.remainingAh.toStringAsFixed(2)} / ${b.nominalAh.toStringAsFixed(2)} Ah  •  ${t('cycles')}: ${b.cycles}',
                      style: const TextStyle(fontSize: 12, color: _muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _divider)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(t('protections'), style: const TextStyle(fontWeight: FontWeight.w700, color: _text)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      b == null
                          ? '--'
                          : (b.protections.isEmpty
                              ? t('no_prot')
                              : b.protections.map((x) => JbdI18n.trProt(c.lang, x)).join(', ')),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: b == null ? _muted : (b.protections.isEmpty ? Colors.green : Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 18),
              Text(t('temps'), style: const TextStyle(fontWeight: FontWeight.w700, color: _text)),
              const SizedBox(height: 6),
              b == null || b.tempsC.isEmpty
                  ? const Text('--', style: TextStyle(fontFamily: 'monospace', color: _muted))
                  : Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (var i = 0; i < b.tempsC.length; i++)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _bg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _divider),
                            ),
                            child: Text(
                              'T${i + 1}: ${b.tempsC[i].toStringAsFixed(1)}°C',
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.w600, color: _text),
                            ),
                          ),
                      ],
                    ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (c.cells.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              '${t('cells')} (${c.cells.length}S)  •  Δ ${deltaMv.toStringAsFixed(1)} mV  •  ${minV.toStringAsFixed(3)}V .. ${maxV.toStringAsFixed(3)}V',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _text),
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 165,
              mainAxisExtent: 60,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: c.cells.length,
            itemBuilder: (_, idx) {
              final v = c.cells[idx];
              final isMin = v == minV;
              final isMax = v == maxV;
              final isBal = b?.balanceCells.contains(idx + 1) ?? false;
              final pct = ((v - 2.8) / (4.25 - 2.8)).clamp(0.0, 1.0);
              return Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isMin ? Colors.orange : (isMax ? _cyan : _divider)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('C${(idx + 1).toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 11, color: _muted, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        if (isBal || isMin || isMax)
                          Text(
                            [if (isBal) 'BAL', if (isMin) 'MIN', if (isMax) 'MAX'].join(' '),
                            style: TextStyle(fontSize: 10, color: isMin ? Colors.orange : _cyan, fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
                    Text('${v.toStringAsFixed(3)} V',
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.w700, color: _text)),
                    const Spacer(),
                    LinearProgressIndicator(value: pct, minHeight: 4, backgroundColor: _bg, color: _cyan),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildControlPage(BmsController c) {
    final b = c.basic;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _divider)),
          child: Column(
            children: [
              SwitchListTile(
                title: Text(t('charge'), style: const TextStyle(fontWeight: FontWeight.w600, color: _text)),
                value: b?.chargeMosOn ?? false,
                activeThumbColor: _cyan,
                onChanged: b == null ? null : (v) => c.onToggleMos(true, v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(t('discharge'), style: const TextStyle(fontWeight: FontWeight.w600, color: _text)),
                value: b?.dischargeMosOn ?? false,
                activeThumbColor: _cyan,
                onChanged: b == null ? null : (v) => c.onToggleMos(false, v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final action in ['clear_protection', 'open_balance', 'reset_capacity', 'reboot', 'sleep'])
              OutlinedButton(
                onPressed: c.busy || !c.ble.isConnected ? null : () => c.onSendControl(action),
                style: OutlinedButton.styleFrom(
                  foregroundColor: (action == 'reboot' || action == 'sleep') ? Colors.red : _text,
                  side: BorderSide(color: (action == 'reboot' || action == 'sleep') ? Colors.red : _divider),
                ),
                child: Text(t(action)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(t('raw_console'), style: const TextStyle(fontWeight: FontWeight.w700, color: _text)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: c.rawHexCtrl,
                decoration: const InputDecoration(
                  hintText: 'dd a5 03 00 ff fd 77',
                  filled: true,
                  fillColor: _card,
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white),
              onPressed: c.ble.isConnected ? c.onSendRawHex : null,
              child: Text(t('send_hex')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: 180,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(8), border: Border.all(color: _divider)),
          child: ListView.builder(
            itemCount: c.ble.txRxLog.length,
            itemBuilder: (_, i) {
              final e = c.ble.txRxLog[c.ble.txRxLog.length - 1 - i];
              return Text('${e.dir}: ${e.hex}',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: e.dir == 'TX' ? _cyan : Colors.green));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildParameterPage(BmsController c) {
    if (_openParamSection != null) {
      return _buildXiaoXiangSectionDetail(c, _openParamSection!);
    }

    const menuItems = <(String, IconData)>[
      ('System', Icons.assignment_outlined),
      ('Protection', Icons.shield_outlined),
      ('Current', Icons.bolt_outlined),
      ('Temperature', Icons.thermostat_outlined),
      ('Balance', Icons.balance_outlined),
      ('Capacity', Icons.battery_charging_full_outlined),
      ('Flags', Icons.view_in_ar_outlined),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white),
                onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
                icon: const Icon(Icons.download, size: 18),
                label: Text(t('read_eeprom')),
              ),
              OutlinedButton.icon(
                onPressed: c.onExportConfig,
                icon: const Icon(Icons.save_outlined, size: 16),
                label: Text(t('export_backup')),
              ),
              OutlinedButton.icon(
                onPressed: c.onImportConfig,
                icon: const Icon(Icons.folder_open, size: 16),
                label: Text(t('import_backup')),
              ),
              if (c.dirtyRegs.isNotEmpty)
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                  onPressed: c.busy ? null : c.onWriteEeprom,
                  icon: const Icon(Icons.upload, size: 18),
                  label: Text('${t('save_eeprom')} (${c.dirtyRegs.length})'),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: c.lang == 'ru'
                  ? 'Поиск: имя, key, 0x14...'
                  : (c.lang == 'zh' ? '搜索：名称、key、0x14...' : 'Search: name, key, 0x14...'),
              prefixIcon: const Icon(Icons.search, size: 18, color: _muted),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
              isDense: true,
              filled: true,
              fillColor: _card,
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _divider),
              ),
            ),
          ),
        ),
        Expanded(
          child: Material(
            color: _card,
            child: _searchQuery.isNotEmpty
                ? _buildSearchResults(c)
                : ListView.separated(
              itemCount: menuItems.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: _divider),
              itemBuilder: (_, idx) {
                final (sec, icon) = menuItems[idx];
                return ListTile(
                  leading: Icon(icon, color: _text),
                  title: Text(t('sec_$sec'), style: const TextStyle(fontSize: 15, color: _text)),
                  trailing: const Icon(Icons.chevron_right, size: 14, color: _muted),
                  onTap: () {
                    if (c.rawEeprom.isEmpty && c.ble.isConnected && !c.busy) {
                      c.onReadEeprom();
                    }
                    setState(() => _openParamSection = sec);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(BmsController c) {
    final q = _searchQuery;
    final matches = JbdProtocol.eepromRegisters.where((r) {
      final hex = '0x${r.reg.toRadixString(16).toLowerCase().padLeft(2, '0')}';
      final enTitle = JbdI18n.trReg('en', r.key).$1.toLowerCase();
      final ruTitle = JbdI18n.trReg('ru', r.key).$1.toLowerCase();
      final zhTitle = JbdI18n.trReg('zh', r.key).$1.toLowerCase();
      return r.key.toLowerCase().contains(q) ||
          hex.contains(q) ||
          r.reg.toString() == q ||
          r.section.toLowerCase().contains(q) ||
          enTitle.contains(q) ||
          ruTitle.contains(q) ||
          zhTitle.contains(q);
    }).toList();

    if (matches.isEmpty) {
      return Center(
        child: Text(
          c.lang == 'ru' ? 'Ничего не найдено' : (c.lang == 'zh' ? '无匹配项' : 'No matching parameters'),
          style: const TextStyle(color: _muted),
        ),
      );
    }

    return ListView.separated(
      itemCount: matches.length,
      separatorBuilder: (_, _) => const Divider(height: 1, color: _divider),
      itemBuilder: (_, idx) {
        final r = matches[idx];
        final hex = '0x${r.reg.toRadixString(16).toUpperCase().padLeft(2, '0')}';
        final (title, _) = JbdI18n.trReg(c.lang, r.key);
        final raw = c.dirtyRegs[r.reg] ?? c.rawEeprom[r.reg];
        final valText = raw == null
            ? '--'
            : '${r.step >= 1 ? JbdProtocol.decodeRegister(r, raw).round() : JbdProtocol.decodeRegister(r, raw).toStringAsFixed(r.step < 0.1 ? 2 : 1)} ${r.unit}';
        final isHigh = r.section == 'Protection' || r.section == 'Current' || r.section == 'Temperature';
        return ListTile(
          dense: true,
          title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _text)),
          subtitle: Text(
            '$hex • ${r.key} • ${r.section}${isHigh ? ' • HIGH' : ''}',
            style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: _muted),
          ),
          trailing: Text(
            valText,
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w700,
              color: c.dirtyRegs.containsKey(r.reg) ? Colors.deepOrange : _cyan,
            ),
          ),
          onTap: () {
            if (c.rawEeprom.isEmpty && c.ble.isConnected && !c.busy) {
              c.onReadEeprom();
            }
            setState(() => _openParamSection = r.section);
          },
        );
      },
    );
  }

  Widget _buildXiaoXiangSectionDetail(BmsController c, String section) {
    if (c.rawEeprom.isEmpty) {
      return Center(
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white),
          onPressed: c.busy || !c.ble.isConnected ? null : c.onReadEeprom,
          child: Text(t('read_eeprom')),
        ),
      );
    }

    return Column(
      children: [
        if (c.dirtyRegs.isNotEmpty)
          Container(
            width: double.infinity,
            color: Colors.amber.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Text('${c.dirtyRegs.length} changed', style: const TextStyle(fontWeight: FontWeight.w600, color: _text)),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white),
                  onPressed: c.busy ? null : c.onWriteEeprom,
                  child: Text(t('save_eeprom')),
                ),
              ],
            ),
          ),
        Expanded(
          child: section == 'Flags'
              ? _buildXiaoXiangFlags(c)
              : ListView(
                  padding: const EdgeInsets.all(10),
                  children: [
                    for (final r in JbdProtocol.eepromRegisters.where((x) => x.section == section))
                      if (c.regControllers.containsKey(r.reg))
                        _buildXiaoXiangInputRow(c, r),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildXiaoXiangInputRow(BmsController c, RegisterDef r) {
    final ctrl = c.regControllers[r.reg]!;
    final (label, hint) = JbdI18n.trReg(c.lang, r.key);
    final isDirty = c.dirtyRegs.containsKey(r.reg);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDirty ? _cyan : _divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _text)),
                if (hint.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(hint, style: const TextStyle(fontSize: 11, color: _muted)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 90,
            child: TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDirty ? _cyan : _text),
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
          SizedBox(width: 38, child: Text(r.unit, style: const TextStyle(fontSize: 12, color: _muted))),
        ],
      ),
    );
  }

  Widget _buildXiaoXiangFlags(BmsController c) {
    final funcRaw = c.dirtyRegs[29] ?? c.rawEeprom[29] ?? 0;
    final ntcRaw = c.dirtyRegs[30] ?? c.rawEeprom[30] ?? 0;
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        for (final (bit, key) in JbdProtocol.functionBits)
          Builder(builder: (_) {
            final (label, hint) = JbdI18n.trFunc(c.lang, key);
            return Card(
              color: _card,
              child: SwitchListTile(
                title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: _text)),
                subtitle: hint.isEmpty ? null : Text(hint, style: const TextStyle(fontSize: 12, color: _muted)),
                value: ((funcRaw >> bit) & 1) == 1,
                activeThumbColor: _cyan,
                onChanged: (v) {
                  final next = v ? (funcRaw | (1 << bit)) : (funcRaw & ~(1 << bit));
                  c.onRegEdited(29, next);
                },
              ),
            );
          }),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < 8; i++)
              FilterChip(
                label: Text('NTC ${i + 1}'),
                selected: ((ntcRaw >> i) & 1) == 1,
                selectedColor: _cyan.withValues(alpha: 0.2),
                onSelected: (v) {
                  final next = v ? (ntcRaw | (1 << i)) : (ntcRaw & ~(1 << i));
                  c.onRegEdited(30, next);
                },
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(t('ntc_note'), style: const TextStyle(fontSize: 12, color: Colors.orange)),
        ),
      ],
    );
  }

  Widget _buildDevicesPage(BmsController c) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white),
                onPressed: c.scanning ? null : c.onToggleScan,
                icon: const Icon(Icons.bluetooth_searching),
                label: Text(c.scanning ? '...' : t('scan')),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(c.statusMsg, style: const TextStyle(color: _muted, fontSize: 12))),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: c.devices.length,
            itemBuilder: (_, i) {
              final d = c.devices[i];
              final isConn = c.ble.isConnected && c.ble.deviceId == d.deviceId;
              return Card(
                color: _card,
                child: ListTile(
                  leading: Icon(Icons.bluetooth, color: isConn ? Colors.green : _cyan),
                  title: Text(d.name ?? '(unnamed)', style: const TextStyle(fontWeight: FontWeight.w600, color: _text)),
                  subtitle: Text('${d.deviceId}  •  ${d.rssi ?? '--'} dBm', style: const TextStyle(color: _muted)),
                  trailing: isConn
                      ? TextButton(onPressed: c.onDisconnect, child: Text(t('disconnect')))
                      : FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white),
                          onPressed: () {
                            c.onConnectDevice(d.deviceId);
                            setState(() => _tabIdx = 0);
                          },
                          child: Text(t('connect')),
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  final double fraction;
  final Color trackColor;
  final Color fillColor;

  _ArcGaugePainter({required this.fraction, required this.trackColor, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;
    final rect = Rect.fromLTWH(6, 6, size.width - 12, size.height - 12);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);
    canvas.drawArc(rect, startAngle, sweepTotal * fraction, false, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter old) => old.fraction != fraction;
}
