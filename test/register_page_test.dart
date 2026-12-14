import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/register_page.dart';

Future<MockFirebaseAuth> pumpRegister(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = MockFirebaseAuth();
  await tester.pumpWidget(MaterialApp(home: RegisterPage(auth: auth)));
  return auth;
}

Finder field(String label) => find.widgetWithText(TextFormField, label);
Finder createButton() => find.widgetWithText(FilledButton, 'Create account');

void main() {
  testWidgets('different passwords show "Passwords do not match"', (
    tester,
  ) async {
    await pumpRegister(tester);
    await tester.enterText(field('Email'), 'ali@unimas.my');
    await tester.enterText(field('Password'), 'abc123');
    await tester.enterText(field('Confirm password'), 'abc999');
    await tester.tap(createButton());
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('a short password is rejected', (tester) async {
    await pumpRegister(tester);
    await tester.enterText(field('Email'), 'ali@unimas.my');
    await tester.enterText(field('Password'), 'abc');
    await tester.enterText(field('Confirm password'), 'abc');
    await tester.tap(createButton());
    await tester.pump();

    expect(
      find.text('Password must have at least 6 characters'),
      findsOneWidget,
    );
  });

  testWidgets('valid details create the account', (tester) async {
    final auth = await pumpRegister(tester);
    await tester.enterText(field('Email'), 'ali@unimas.my');
    await tester.enterText(field('Password'), 'abc123');
    await tester.enterText(field('Confirm password'), 'abc123');
    await tester.tap(createButton());
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNotNull);
    expect(find.text('Account created'), findsOneWidget);
  });
}
