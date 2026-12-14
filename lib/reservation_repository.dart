import 'package:cloud_firestore/cloud_firestore.dart';

import 'reservation.dart';

/// Writes bookings to the `reservations` collection.
class ReservationRepository {
  ReservationRepository(this._db);

  final FirebaseFirestore _db;

  Future<void> add(
    Reservation reservation, {
    required String userId,
    String? email,
  }) {
    return _db.collection('reservations').add({
      ...reservation.toMap(),
      'userId': userId,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
