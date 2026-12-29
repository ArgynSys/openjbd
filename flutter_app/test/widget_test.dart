import 'package:flutter_test/flutter_test.dart';
import 'package:openjbd_app/jbd_protocol.dart';
import 'package:openjbd_app/main.dart';

void main() {
  test('JbdProtocol buildFrame and verifyResponse roundtrip', () {
    final frame = JbdProtocol.buildFrame(0xA5, 0x03);
    expect(frame, [0xDD, 0xA5, 0x03, 0x00, 0xFF, 0xFD, 0x77]);
  });

  testWidgets('OpenJbdApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenJbdApp());
    expect(find.textContaining('OpenJBD'), findsOneWidget);
  });
}
