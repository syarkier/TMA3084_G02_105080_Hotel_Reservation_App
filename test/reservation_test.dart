import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/reservation.dart';
import 'package:hotel_reservation_app/room_type.dart';

void main() {
  test('toMap holds every booking field', () {
    final checkIn = DateTime(2026, 12, 20);
    final map = Reservation(
      guestName: 'Ali Hassan',
      phone: '0123456789',
      checkIn: checkIn,
      guests: 3,
      room: RoomPreference.family,
      breakfast: true,
    ).toMap();

    expect(map, {
      'guestName': 'Ali Hassan',
      'phone': '0123456789',
      'checkIn': checkIn,
      'guests': 3,
      'room': 'family',
      'breakfast': true,
    });
  });
}
