import 'package:flutter_test/flutter_test.dart';
import 'package:openjbd_app/app_state.dart';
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

  testWidgets('OpenJbdApp renders, switches all 4 UIs, persists selection, and shows About', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenJbdApp());
    await tester.pumpAndSettle();

    // Default skin is Overkill Solar
    expect(find.textContaining('OpenJBD'), findsWidgets);

    // Open UI / About hub via Overkill UI pill
    await tester.tap(find.textContaining('UI: Overkill Solar').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('ArgynSys'), findsWidgets);

    // Switch to JK BMS
    await tester.tap(find.text('JK BMS').first);
    await tester.pumpAndSettle();
    var prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ui_style'), AppStyle.jkBms.name);
    expect(find.text('Home'), findsOneWidget);

    // Open UI modal from JK BMS and switch to XiaoXiang 3.1
    await tester.tap(find.text('UI').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('XiaoXiang 3.1').first);
    await tester.pumpAndSettle();
    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ui_style'), AppStyle.xiaoxiangClassic.name);

    // Open UI modal from XiaoXiang 3.1 and switch to XiaoXiang Modern
    await tester.tap(find.text('UI').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('XiaoXiang Modern').first);
    await tester.pumpAndSettle();
    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ui_style'), AppStyle.xiaoxiang.name);
    expect(find.text('Parameter'), findsOneWidget);
  });
}
