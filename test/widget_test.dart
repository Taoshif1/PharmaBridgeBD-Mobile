import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmabridge_mobile/main.dart';
import 'package:pharmabridge_mobile/screens/admin_login_screen.dart';
import 'package:pharmabridge_mobile/screens/sign_in_screen.dart';

Future<void> openSignIn(WidgetTester tester) async {
  await tester.pumpWidget(const PharmaBridgeApp());
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Splash screen opens the two-role sign-in screen',
      (WidgetTester tester) async {
    await openSignIn(tester);

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.text('PharmaBridge BD'), findsOneWidget);
    expect(find.text('BUYER SIGN IN'), findsOneWidget);
    expect(find.text('Continue as Buyer'), findsOneWidget);
    expect(find.text('Admin Login'), findsOneWidget);
    expect(find.text('Delivery agent'), findsNothing);
    expect(find.text('Register here'), findsNothing);
  });

  testWidgets('Admin login option opens the Admin sign-in form',
      (WidgetTester tester) async {
    await openSignIn(tester);

    await tester.tap(find.text('Admin Login'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.text('Admin sign in'), findsOneWidget);
    expect(find.text('Admin email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
