import 'package:flutter_test/flutter_test.dart';
import 'package:pharmabridge_mobile/main.dart';

void main() {
  testWidgets('Splash screen navigates to sign in', (WidgetTester tester) async {
    await tester.pumpWidget(const PharmaBridgeApp());

    expect(find.text('PharmaBridge BD'), findsOneWidget);

    // Advance the test clock so the splash navigation timer can complete.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });
}
