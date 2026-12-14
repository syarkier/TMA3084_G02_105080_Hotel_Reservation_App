import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_gate.dart';

Future<void> pumpGate(WidgetTester tester, MockFirebaseAuth auth) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: AuthGate(auth: auth)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signed out: the login screen is shown', (tester) async {
    await pumpGate(tester, MockFirebaseAuth());

    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    expect(find.text('Book a Room'), findsNothing);
  });

  testWidgets('signed in: the booking form shows the user email', (
    tester,
  ) async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(email: 'ali@unimas.my'),
    );
    await pumpGate(tester, auth);

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Signed in as ali@unimas.my'), findsOneWidget);
  });

  testWidgets('Log out returns to the login screen', (tester) async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(email: 'ali@unimas.my'),
    );
    await pumpGate(tester, auth);
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNull);
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
  });
}
