import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel.dart';

/// Reads the `hotels` collection.
class HotelRepository {
  HotelRepository(this._db);

  final FirebaseFirestore _db;

  /// All hotels, sorted by name. Updates live when the collection changes.
  Stream<List<Hotel>> watchHotels() {
    return _db
        .collection('hotels')
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Hotel.tryFromMap(doc.id, doc.data()))
              .whereType<Hotel>()
              .toList(),
        );
  }
}
