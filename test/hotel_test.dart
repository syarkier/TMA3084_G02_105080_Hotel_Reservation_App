import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';

void main() {
  test('reads a complete hotel document', () {
    final hotel = Hotel.tryFromMap('h1', {
      'name': 'Riverside Hotel',
      'address': 'Kuching',
      'latitude': 1.5577,
      'longitude': 110.3446,
      'pricePerNight': 250,
    });

    expect(hotel, isNotNull);
    expect(hotel!.id, 'h1');
    expect(hotel.name, 'Riverside Hotel');
    expect(hotel.latitude, 1.5577);
    expect(hotel.pricePerNight, 250);
  });

  test('whole-number coordinates become doubles and a missing price is 0', () {
    final hotel = Hotel.tryFromMap('h2', {
      'name': 'Test Inn',
      'latitude': 1,
      'longitude': 110,
    });

    expect(hotel!.latitude, 1.0);
    expect(hotel.longitude, 110.0);
    expect(hotel.pricePerNight, 0);
    expect(hotel.address, '');
  });

  test('a document without coordinates is skipped', () {
    expect(Hotel.tryFromMap('h3', {'name': 'No Location'}), isNull);
    expect(
      Hotel.tryFromMap('h4', {
        'name': 'Text Location',
        'latitude': '1.55',
        'longitude': '110.34',
      }),
      isNull,
    );
  });
}
