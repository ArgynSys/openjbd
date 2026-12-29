import 'package:flutter/material.dart';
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

  test('navigation and copy labels are localized in all supported languages', () {
    const keys = [
      'copy',
      'close',
      'cancel',
      'apply',
      'tab_home',
      'tab_settings_short',
      'tab_about',
      'tab_control',
      'tab_parameter',
      'tab_ble',
      'tab_ui_about',
      'press_back_again',
    ];
    const expected = {
      'en': [
        'Copy',
        'Close',
        'Cancel',
        'Apply',
        'Home',
        'Settings',
        'About',
        'Control',
        'Parameter',
        'BLE',
        'UI / About',
        'Press Back again to exit',
      ],
      'ru': [
        'Копировать',
        'Закрыть',
        'Отмена',
        'Применить',
        'Главная',
        'Настройки',
        'О нас',
        'Управление',
        'Параметры',
        'BLE',
        'Вид / О нас',
        'Нажмите «Назад» ещё раз для выхода',
      ],
      'zh': [
        '复制',
        '关闭',
        '取消',
        '应用',
        '主页',
        '设置',
        '关于',
        '控制',
        '参数',
        '蓝牙',
        '界面/关于',
        '再按一次返回键退出',
      ],
    };

    for (final entry in expected.entries) {
      expect(keys.map((key) => JbdI18n.tr(entry.key, key)).toList(), entry.value);
    }
  });

  testWidgets('Modern Light bottom nav localizes labels in Russian and Chinese', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'ui_style': AppStyle.xiaoxiang.name,
      'ui_lang': 'ru',
    });
    await tester.pumpWidget(const OpenJbdApp());
    await tester.pumpAndSettle();

    expect(find.text('Монитор'), findsWidgets);
    expect(find.text('Управление'), findsOneWidget);
    expect(find.text('Параметры'), findsOneWidget);
    expect(find.text('Вид / О нас'), findsOneWidget);

    SharedPreferences.setMockInitialValues({
      'ui_style': AppStyle.xiaoxiang.name,
      'ui_lang': 'zh',
    });
    await tester.pumpWidget(const OpenJbdApp(key: ValueKey('zh')));
    await tester.pumpAndSettle();

    expect(find.text('控制'), findsOneWidget);
    expect(find.text('参数'), findsOneWidget);
    expect(find.text('蓝牙'), findsOneWidget);
    expect(find.text('界面/关于'), findsOneWidget);
  });

  testWidgets('Classic Blue drawer closes on pop instead of popping app route', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'ui_style': AppStyle.xiaoxiangClassic.name,
      'ui_lang': 'en',
    });
    await tester.pumpWidget(const OpenJbdApp());
    await tester.pumpAndSettle();

    final scaffoldState = tester.state<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    expect(scaffoldState.isDrawerOpen, isTrue);

    final popScope = tester.widget<PopScope<Object?>>(
      find.byWidgetPredicate((w) => w is PopScope).first,
    );
    expect(popScope.canPop, isFalse);
    popScope.onPopInvokedWithResult?.call(false, null);
    await tester.pumpAndSettle();
    expect(scaffoldState.isDrawerOpen, isFalse);
  });

  testWidgets('Import JSON shows inline error message for invalid JSON', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OpenJbdApp());
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Solar Night').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import JSON'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'not_valid_json');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Invalid JSON:'), findsOneWidget);
    expect(find.text('Apply'), findsOneWidget);
  });

  testWidgets('Back from secondary tab returns to Home and root back shows exit prompt', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'ui_style': AppStyle.overkill.name,
      'ui_lang': 'ru',
    });
    await tester.pumpWidget(const OpenJbdApp());
    await tester.pumpAndSettle();

    // Switch to SETTINGS tab
    await tester.tap(find.text('SETTINGS'));
    await tester.pumpAndSettle();

    // First Back from SETTINGS returns to HOME tab
    final popScope = tester.widget<PopScope<Object?>>(
      find.byWidgetPredicate((w) => w is PopScope).first,
    );
    expect(popScope.canPop, isFalse);
    popScope.onPopInvokedWithResult?.call(false, null);
    await tester.pumpAndSettle();
    expect(find.text('BMS Info'), findsOneWidget);

    // Back on HOME tab shows double-back exit SnackBar
    popScope.onPopInvokedWithResult?.call(false, null);
    await tester.pumpAndSettle();
    expect(find.text('Нажмите «Назад» ещё раз для выхода'), findsOneWidget);
  });
}
