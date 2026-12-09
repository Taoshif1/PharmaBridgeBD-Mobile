import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmabridge_mobile/main.dart';
import 'package:pharmabridge_mobile/screens/delivery_screens.dart';
import 'package:pharmabridge_mobile/screens/pharmacy_registration_screen.dart';

Future<void> openSignIn(WidgetTester tester) async {
  await tester.pumpWidget(const PharmaBridgeApp());
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pumpAndSettle();
}

Future<void> completeDemoOtp(WidgetTester tester) async {
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();

  await tester.enterText(find.byType(TextField).last, '1234');
  await tester.tap(find.text('Verify & continue'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Splash screen navigates to sign in', (WidgetTester tester) async {
    await openSignIn(tester);

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Pharmacy buyer'), findsOneWidget);
    expect(find.text('Delivery agent'), findsOneWidget);
  });

  testWidgets('Distributor Admin login option opens', (WidgetTester tester) async {
    await openSignIn(tester);

    await tester.tap(find.text('Distributor Admin Login'));
    await tester.pumpAndSettle();

    expect(find.text('Admin sign in'), findsOneWidget);
    expect(find.text('Admin email'), findsOneWidget);
  });

  testWidgets('Pharmacy registration opens', (WidgetTester tester) async {
    await openSignIn(tester);

    await tester.tap(find.text('Register here'));
    await tester.pumpAndSettle();

    expect(find.byType(PharmacyRegistrationScreen), findsOneWidget);
    expect(find.text('Business information'), findsOneWidget);
    expect(find.text('STEP 1 OF 4'), findsOneWidget);
  });

  testWidgets('Buyer can sign in with demo OTP', (WidgetTester tester) async {
    await openSignIn(tester);
    await completeDemoOtp(tester);

    expect(find.text('Active order'), findsOneWidget);
    expect(find.text('Browse categories'), findsOneWidget);
  });

  testWidgets('Delivery agent can open assigned jobs', (WidgetTester tester) async {
    await openSignIn(tester);

    await tester.tap(find.text('Delivery agent'));
    await tester.pumpAndSettle();
    await completeDemoOtp(tester);

    expect(find.byType(DeliveryJobsScreen), findsOneWidget);
    expect(find.text('Demo Rider (Training)'), findsOneWidget);
    expect(find.textContaining('J-201'), findsOneWidget);
    expect(find.textContaining('J-202'), findsOneWidget);
  });

  testWidgets('Delivery status and handoff require confirmations',
      (WidgetTester tester) async {
    await openSignIn(tester);

    await tester.tap(find.text('Delivery agent'));
    await tester.pumpAndSettle();
    await completeDemoOtp(tester);

    await tester.tap(find.textContaining('J-201'));
    await tester.pumpAndSettle();

    expect(find.text('Update to Arrived'), findsOneWidget);
    await tester.tap(find.text('Update to Arrived'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm handoff'), findsOneWidget);
    await tester.tap(find.text('Confirm handoff'));
    await tester.pumpAndSettle();

    expect(find.text('Handoff confirmation'), findsOneWidget);
    expect(find.textContaining('sealed boxes'), findsOneWidget);
    expect(find.textContaining('Collected'), findsOneWidget);

    await tester.tap(find.textContaining('sealed boxes'));
    await tester.tap(find.textContaining('Collected'));
    await tester.enterText(find.byType(TextField), 'Demo shop staff');
    await tester.tap(find.text('Confirm handoff'));
    await tester.pumpAndSettle();

    expect(find.text('Completed jobs'), findsOneWidget);
    expect(find.textContaining('Handed over'), findsOneWidget);
  });
}
