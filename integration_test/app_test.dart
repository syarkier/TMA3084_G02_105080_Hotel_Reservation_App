import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:integration_test/integration_test.dart';

import '../test/fake_ai_service.dart';

/// Runs the whole app on the emulator and follows real user flows.
/// Firebase and Gemini are replaced by fakes, so the test needs no
/// network and leaves no test data in the real project.
Future<FakeFirebaseFirestore> firestoreWithHotels() async {
  final db = FakeFirebaseFirestore();
  await db.collection('hotels').add({
    'name': 'Samarahan Inn',
    'address': 'Kota Samarahan',
    'latitude': 1.5000,
    'longitude': 110.4300,
    'pricePerNight': 120,
  });
  await db.collection('hotels').add({
    'name': 'Campus Lodge',
    'address': 'Near UNIMAS',
    'latitude': 1.4400,
    'longitude': 110.4000,
    'pricePerNight': 90,
  });
  return db;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new guest signs up and books a room', (tester) async {
    final firestore = await firestoreWithHotels();
    await tester.pumpWidget(
      HotelApp(
        auth: MockFirebaseAuth(),
        firestore: firestore,
        aiService: FakeAiService(answer: 'Hello'),
      ),
    );
    await tester.pumpAndSettle();

    // Sign up.
    await tapVisible(tester, find.text('Create an account'));
    await tester.enterText(field('Email'), 'tester@unimas.my');
    await tester.enterText(field('Password'), 'abc123');
    await tester.enterText(field('Confirm password'), 'abc123');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Create account'));
    expect(find.text('Book a Room'), findsOneWidget);

    // Book a family room.
    await tester.enterText(field('Guest name'), 'Ali Hassan');
    await tester.enterText(field('Phone number'), '0123456789');
    await tapVisible(tester, find.text('Choose check-in date'));
    await tapVisible(tester, find.text('OK'));
    await tapVisible(tester, find.text('Family'));
    await tapVisible(tester, find.byType(CheckboxListTile));
    await tapVisible(tester, find.text('Reserve'));

    expect(find.text('Choose Your Room'), findsOneWidget);
    final saved = await firestore.collection('reservations').get();
    expect(saved.docs, hasLength(1));
    expect(saved.docs.first.data()['room'], 'family');
  });

  testWidgets('a signed-in guest uses the map and Ask AI', (tester) async {
    await tester.pumpWidget(
      HotelApp(
        auth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'u1', email: 'tester@unimas.my'),
        ),
        firestore: await firestoreWithHotels(),
        aiService: FakeAiService(answer: 'Visit the Kuching Waterfront.'),
      ),
    );
    await tester.pumpAndSettle();

    // Open the map and pick a hotel.
    await tapVisible(tester, find.byTooltip('Hotel map'));
    expect(find.byTooltip('FCSIT, UNIMAS'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Samarahan Inn'));
    expect(find.textContaining('RM 120 / night'), findsOneWidget);

    // Back to the form, then ask the AI.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('Ask AI'));
    await tester.enterText(find.byType(TextField), 'What should I visit?');
    await tapVisible(tester, find.text('Ask'));
    expect(find.text('Visit the Kuching Waterfront.'), findsOneWidget);
  });
}
