import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_gate.dart';

import 'fake_ai_service.dart';

Future<void> pumpGate(
  WidgetTester tester,
  MockFirebaseAuth auth, [
  FakeFirebaseFirestore? firestore,
]) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: AuthGate(
        auth: auth,
        firestore: firestore ?? FakeFirebaseFirestore(),
        aiService: FakeAiService(answer: 'Hello from the fake AI'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

MockFirebaseAuth signedInAuth() => MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'user-1', email: 'ali@unimas.my'),
    );

void main() {
  testWidgets('signed out: the login screen is shown', (tester) async {
    await pumpGate(tester, MockFirebaseAuth());

    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    expect(find.text('Book a Room'), findsNothing);
  });

  testWidgets('signed in: the booking form shows the user email',
      (tester) async {
    await pumpGate(tester, signedInAuth());

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Signed in as ali@unimas.my'), findsOneWidget);
  });

  testWidgets('Log out returns to the login screen', (tester) async {
    final auth = signedInAuth();
    await pumpGate(tester, auth);
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNull);
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
  });

  testWidgets('a booking is saved to reservations for the signed-in user',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    await pumpGate(tester, signedInAuth(), firestore);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest name'),
      'Ali Hassan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '0123456789',
    );
    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    final docs = (await firestore.collection('reservations').get()).docs;
    expect(docs, hasLength(1));
    expect(docs.first.data()['userId'], 'user-1');
    expect(docs.first.data()['guestName'], 'Ali Hassan');
  });

  testWidgets('Ask AI opens the AI screen', (tester) async {
    await pumpGate(tester, signedInAuth());
    await tester.tap(find.byTooltip('Ask AI'));
    await tester.pumpAndSettle();

    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('Hotel map opens the map screen', (tester) async {
    await pumpGate(tester, signedInAuth());
    await tester.tap(find.byTooltip('Hotel map'));
    await tester.pumpAndSettle();

    expect(find.text('Hotel Map'), findsOneWidget);
  });
}
