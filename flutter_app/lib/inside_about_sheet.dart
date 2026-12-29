import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'jbd_i18n.dart';
import 'jbd_protocol.dart';

/// Opens the universal UI Skin / Language / About / Internals hub as a modal sheet.
void showInsideOutModal(BuildContext context, BmsController ctrl) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101010),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => Theme(
        data: ThemeData.dark(useMaterial3: true),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFF2C2C2C))),
              ),
              child: Row(
                children: [
                  const Icon(Icons.palette_outlined, color: Color(0xFFD4B800), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      JbdI18n.tr(ctrl.lang, 'ui_and_about'),
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InsideOutHubView(
                ctrl: ctrl,
                scrollController: scrollCtrl,
                onStylePicked: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Embeddable "Inside-Out / UI Skin / About" hub shared across all 4 BMS UIs.
class InsideOutHubView extends StatefulWidget {
  final BmsController ctrl;
  final ScrollController? scrollController;
  final VoidCallback? onStylePicked;

  const InsideOutHubView({
    super.key,
    required this.ctrl,
    this.scrollController,
    this.onStylePicked,
  });

  @override
  State<InsideOutHubView> createState() => _InsideOutHubViewState();
}

class _InsideOutHubViewState extends State<InsideOutHubView> {
  bool _showRegisters = false;

  String t(String k) => JbdI18n.tr(widget.ctrl.lang, k);

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    const repoUrl = 'https://github.com/ArgynSys/openjbd';

    final skins = <(AppStyle, String, Color, Color)>[
      (
        AppStyle.overkill,
        t('theme_overkill'),
        const Color(0xFF000000),
        const Color(0xFFD4B800),
      ),
      (
        AppStyle.jkBms,
        t('theme_graphite'),
        const Color(0xFF0E1A1A),
        const Color(0xFF2EE64B),
      ),
      (
        AppStyle.xiaoxiangClassic,
        t('theme_classic_blue'),
        const Color(0xFF1E75AD),
        const Color(0xFF00FFFF),
      ),
      (
        AppStyle.xiaoxiang,
        t('theme_xiaoxiang'),
        const Color(0xFF00BCE4),
        Colors.white,
      ),
    ];

    return Theme(
      data: ThemeData.dark(useMaterial3: true),
      child: Container(
        color: const Color(0xFF0D0F12),
        child: ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.all(14),
          children: [
            // 1. UI Skin selector
            Text(t('pick_ui_title'), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 10.0;
                final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 360.0;
                final chipWidth = maxW >= 300 ? (maxW - spacing) / 2 : maxW;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final (style, name, bg, accent) in skins)
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          c.onStyleChanged(style);
                          widget.onStylePicked?.call();
                        },
                        child: Container(
                          width: chipWidth,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF171A1F),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: c.style == style ? accent : const Color(0xFF2E343D),
                              width: c.style == style ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: accent, width: 2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12.5, height: 1.2),
                                  maxLines: 2,
                                ),
                              ),
                              if (c.style == style) ...[
                                const SizedBox(width: 4),
                                Icon(Icons.check, color: accent, size: 16),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),

          const SizedBox(height: 16),
          // 2. Language selector
          Text(t('pick_lang_title'), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (code, label) in JbdI18n.languages)
                ChoiceChip(
                  label: Text(label),
                  selected: c.lang == code,
                  backgroundColor: const Color(0xFF171A1F),
                  selectedColor: const Color(0xFFD4B800).withValues(alpha: 0.25),
                  checkmarkColor: const Color(0xFFD4B800),
                  side: BorderSide(
                    color: c.lang == code ? const Color(0xFFD4B800) : const Color(0xFF2E343D),
                  ),
                  labelStyle: TextStyle(
                    color: c.lang == code ? const Color(0xFFD4B800) : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => c.onLangChanged(code),
                ),
            ],
          ),

          const SizedBox(height: 18),
          // 3. About ArgynSys & OpenJBD
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF171A1F),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2E343D)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFFD4B800), size: 18),
                    const SizedBox(width: 8),
                    Text(t('about_title'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(t('about_body'), style: const TextStyle(color: Color(0xFFD0D5DC), fontSize: 13, height: 1.45)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.code, color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: SelectableText(repoUrl, style: TextStyle(color: Color(0xFF60A5FA), fontSize: 12)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(text: repoUrl));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Copied: github.com/ArgynSys/openjbd')),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 14),
                      label: Text(t('copy')),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          // 4. BMS Inside-Out (protocol, JSON backup, 0x0A service, raw hex, 56-register table)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF171A1F),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2E343D)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('inside_out_title'), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  t('inside_out_desc'),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Color(0xFF9AA2AD), height: 1.45),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: c.onExportConfig,
                      icon: const Icon(Icons.save_outlined, size: 16),
                      label: Text(t('export_backup')),
                    ),
                    OutlinedButton.icon(
                      onPressed: c.onImportConfig,
                      icon: const Icon(Icons.folder_open_outlined, size: 16),
                      label: Text(t('import_backup')),
                    ),
                    for (final action in ['clear_protection', 'open_balance', 'reset_capacity', 'reboot', 'sleep'])
                      OutlinedButton(
                        onPressed: c.busy || !c.ble.isConnected ? null : () => c.onSendControl(action),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: (action == 'reboot' || action == 'sleep') ? Colors.redAccent : Colors.white,
                          side: BorderSide(
                            color: (action == 'reboot' || action == 'sleep') ? Colors.redAccent : const Color(0xFF3A414C),
                          ),
                        ),
                        child: Text(t(action)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: c.rawHexCtrl,
                        style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
                        decoration: const InputDecoration(
                          hintText: 'dd a5 03 00 ff fd 77',
                          hintStyle: TextStyle(color: Color(0xFF555E6B)),
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: c.ble.isConnected ? c.onSendRawHex : null,
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD4B800), foregroundColor: Colors.black),
                      child: Text(t('send_hex')),
                    ),
                  ],
                ),
                if (c.ble.txRxLog.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    height: 130,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF2E343D)),
                    ),
                    child: ListView.builder(
                      itemCount: c.ble.txRxLog.length,
                      itemBuilder: (_, i) {
                        final e = c.ble.txRxLog[c.ble.txRxLog.length - 1 - i];
                        return Text(
                          '${e.dir}: ${e.hex}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: e.dir == 'TX' ? const Color(0xFFD4B800) : const Color(0xFF6FD966),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => setState(() => _showRegisters = !_showRegisters),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(_showRegisters ? Icons.expand_less : Icons.expand_more, color: const Color(0xFFD4B800)),
                        const SizedBox(width: 4),
                        Text(
                          '56 EEPROM Registers Map (${c.rawEeprom.length} loaded)',
                          style: const TextStyle(color: Color(0xFFD4B800), fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showRegisters)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF2E343D)),
                    ),
                    child: Column(
                      children: [
                        for (final r in JbdProtocol.eepromRegisters)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 44,
                                  child: Text(
                                    '0x${r.reg.toRadixString(16).toUpperCase().padLeft(2, '0')}',
                                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Color(0xFFD4B800)),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    r.key,
                                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.white70),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  () {
                                    final raw = c.dirtyRegs[r.reg] ?? c.rawEeprom[r.reg];
                                    if (raw == null) return '--';
                                    final dec = JbdProtocol.decodeRegister(r, raw);
                                    final decStr = r.step >= 1
                                        ? dec.round().toString()
                                        : dec.toStringAsFixed(r.step < 0.1 ? 2 : 1);
                                    return '0x${raw.toRadixString(16).toUpperCase().padLeft(4, '0')} ($decStr ${r.unit})';
                                  }(),
                                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Color(0xFF6FD966)),
                                ),
                              ],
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
      ),
    );
  }
}
