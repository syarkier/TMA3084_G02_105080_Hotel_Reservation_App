import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/reservation.dart';
import 'package:hotel_reservation_app/reservation_repository.dart';
import 'package:hotel_reservation_app/room_type.dart';

void main() {
  test('add saves the booking with the user id and email', () async {
    final db = FakeFirebaseFirestore();
    final reservation = Reservation(
      guestName: 'Ali Hassan',
      phone: '0123456789',
      checkIn: DateTime(2026, 12, 20),
      guests: 2,
      room: RoomPreference.double,
      breakfast: false,
    );

    await ReservationRepository(db).add(
      reservation,
      userId: 'user-1',
      email: 'ali@unimas.my',
    );

    final docs = (await db.collection('reservations').get()).docs;
    expect(docs, hasLength(1));
    final data = docs.first.data();
    expect(data['userId'], 'user-1');
    expect(data['email'], 'ali@unimas.my');
    expect(data['guestName'], 'Ali Hassan');
    expect(data['room'], 'double');
    expect(data['createdAt'], isNotNull);
  });
}
