import 'package:flutter_test/flutter_test.dart';
import 'package:humapay/main.dart';

void main() {
  testWidgets('HumaPay app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HumaPayApp());
  });
}
