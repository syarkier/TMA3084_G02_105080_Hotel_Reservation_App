import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel_repository.dart';

void main() {
  test('hotels come back sorted by name', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('hotels').add({
      'name': 'Pullman',
      'latitude': 1.5545,
      'longitude': 110.3530,
    });
    await db.collection('hotels').add({
      'name': 'Ainsley',
      'latitude': 1.5600,
      'longitude': 110.3400,
    });

    final hotels = await HotelRepository(db).watchHotels().first;

    expect(hotels.map((h) => h.name).toList(), ['Ainsley', 'Pullman']);
  });

  test('a hotel without coordinates is left out', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('hotels').add({
      'name': 'Good Hotel',
      'latitude': 1.55,
      'longitude': 110.35,
    });
    await db.collection('hotels').add({'name': 'Broken Hotel'});

    final hotels = await HotelRepository(db).watchHotels().first;

    expect(hotels.map((h) => h.name).toList(), ['Good Hotel']);
  });
}
