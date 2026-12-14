import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/reservation.dart';
import 'package:hotel_reservation_app/room_type.dart';

Future<void> pumpForm(
  WidgetTester tester,
  Future<void> Function(Reservation) onReserve,
) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: BookingFormPage(onReserve: onReserve)),
  );
}

Future<void> fillValidForm(WidgetTester tester) async {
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
  await tester.tap(find.text('Family'));
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();
}

void main() {
  testWidgets('a valid booking is passed to onReserve', (tester) async {
    Reservation? saved;
    await pumpForm(tester, (r) async => saved = r);
    await fillValidForm(tester);
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.guestName, 'Ali Hassan');
    expect(saved!.phone, '0123456789');
    expect(saved!.room, RoomPreference.family);
    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('a failed save shows an error and stays on the form',
      (tester) async {
    await pumpForm(tester, (r) async => throw Exception('offline'));
    await fillValidForm(tester);
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save your booking. Try again.'),
        findsOneWidget);
    expect(find.text('Choose Your Room'), findsNothing);
  });
}
