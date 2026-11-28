import 'package:flutter_test/flutter_test.dart';
import 'package:pharmabridge_mobile/main.dart';

void main() {
  testWidgets('PharmaBridge splash screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const PharmaBridgeApp());

    expect(find.text('PharmaBridge BD'), findsOneWidget);
    expect(
      find.text('B2B pharmacy ordering, simplified'),
      findsOneWidget,
    );
  });
}
