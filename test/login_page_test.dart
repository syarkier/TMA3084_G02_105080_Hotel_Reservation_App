import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/login_page.dart';

Future<MockFirebaseAuth> pumpLogin(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = MockFirebaseAuth(mockUser: MockUser(email: 'ali@unimas.my'));
  await tester.pumpWidget(MaterialApp(home: LoginPage(auth: auth)));
  return auth;
}

Finder field(String label) => find.widgetWithText(TextFormField, label);
Finder loginButton() => find.widgetWithText(FilledButton, 'Login');

void main() {
  testWidgets('empty login shows the email and password errors', (
    tester,
  ) async {
    await pumpLogin(tester);
    await tester.tap(loginButton());
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
  });

  testWidgets('valid details sign the user in', (tester) async {
    final auth = await pumpLogin(tester);
    await tester.enterText(field('Email'), 'ali@unimas.my');
    await tester.enterText(field('Password'), 'abc123');
    await tester.tap(loginButton());
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNotNull);
    expect(auth.currentUser!.email, 'ali@unimas.my');
  });

  testWidgets('Create an account opens the New Account screen', (tester) async {
    await pumpLogin(tester);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('New Account'), findsOneWidget);
  });
}
