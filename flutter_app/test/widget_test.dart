import 'package:flutter_test/flutter_test.dart';
import 'package:openjbd_app/app_state.dart';
import 'package:openjbd_app/jbd_i18n.dart';
import 'package:openjbd_app/jbd_protocol.dart';
import 'package:openjbd_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('JbdProtocol buildFrame and register encode/decode roundtrip', () {
    final frame = JbdProtocol.buildFrame(0xA5, 0x03);
    expect(frame, [0xDD, 0xA5, 0x03, 0x00, 0xFF, 0xFD, 0x77]);

    final reg = JbdProtocol.eepromRegisters.firstWhere((r) => r.key == 'cell_ovp_mv');
    final encoded = JbdProtocol.encodeRegister(reg, 4180);
    expect(JbdProtocol.decodeRegister(reg, encoded), 4180);

    final tempReg = JbdProtocol.eepromRegisters.firstWhere((r) => r.key == 'chg_lt_c');
    final rawTemp = JbdProtocol.encodeRegister(tempReg, -5.0);
    expect(JbdProtocol.decodeRegister(tempReg, rawTemp), -5.0);
  });

  test('theme names are localized in all supported languages', () {
    const keys = [
      'theme_overkill',
      'theme_graphite',
      'theme_classic_blue',
      'theme_xiaoxiang',
    ];
    const expected = {
      'en': [
        'Solar Night',
        'Graphite',
        'Classic Blue',
        'Modern Light',
      ],
      'ru': [
        'Солнечная ночь',
        'Графит',
        'Классический синий',
        'Современный светлый',
      ],
      'zh': [
        '太阳之夜',
        '石墨',
        '经典蓝',
        '现代浅色',
      ],
    };

    for (final entry in expected.entries) {
      expect(keys.map((key) => JbdI18n.tr(entry.key, key)).toList(), entry.value);
    }
  });

  testWidgets('OpenJbdApp renders, switches all 4 UIs, persists selection, and shows About', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenJbdApp());
    await tester.pumpAndSettle();

    // Default skin is Solar Night
    expect(find.textContaining('OpenJBD'), findsWidgets);

    // Open the UI / About hub from the active theme control.
    await tester.tap(find.textContaining('Solar Night').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('ArgynSys'), findsWidgets);

    // Switch to Graphite
    await tester.tap(find.text('Graphite').first);
    await tester.pumpAndSettle();
    var prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ui_style'), AppStyle.jkBms.name);
    expect(find.text('Home'), findsOneWidget);

    // Open UI modal from Graphite and switch to Classic Blue
    await tester.tap(find.text('UI').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic Blue').first);
    await tester.pumpAndSettle();
    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ui_style'), AppStyle.xiaoxiangClassic.name);

    // Open UI modal from Classic Blue and switch to Modern Light
    await tester.tap(find.text('UI').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modern Light').first);
    await tester.pumpAndSettle();
    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ui_style'), AppStyle.xiaoxiang.name);
    expect(find.text('Parameter'), findsOneWidget);
  });
}
