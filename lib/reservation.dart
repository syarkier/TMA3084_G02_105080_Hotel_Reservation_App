import 'room_type.dart';

/// The details a guest enters on the booking form.
class Reservation {
  const Reservation({
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.room,
    required this.breakfast,
  });

  final String guestName;
  final String phone;
  final DateTime checkIn;
  final int guests;
  final RoomPreference room;
  final bool breakfast;

  Map<String, dynamic> toMap() {
    return {
      'guestName': guestName,
      'phone': phone,
      'checkIn': checkIn,
      'guests': guests,
      'room': room.name,
      'breakfast': breakfast,
    };
  }
}
