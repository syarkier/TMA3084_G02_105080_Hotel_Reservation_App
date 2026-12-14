import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/geo.dart';
import 'package:hotel_reservation_app/hotel.dart';

const fcsitLat = 1.46829;
const fcsitLng = 110.42905;

Hotel hotel(String name, double lat, double lng) => Hotel(
      id: name,
      name: name,
      address: '',
      latitude: lat,
      longitude: lng,
      pricePerNight: 100,
    );

void main() {
  group('distanceKm', () {
    test('a point is 0 km from itself', () {
      expect(distanceKm(fcsitLat, fcsitLng, fcsitLat, fcsitLng), 0);
    });

    test('one degree of latitude is about 111 km', () {
      expect(distanceKm(1, 110, 2, 110), closeTo(111.2, 0.1));
    });
  });

  group('findNearestHotel', () {
    test('picks the closest hotel', () {
      final nearest = findNearestHotel(fcsitLat, fcsitLng, [
        hotel('Far', 1.5590, 110.3447),
        hotel('Near', 1.4700, 110.4300),
      ]);

      expect(nearest!.hotel.name, 'Near');
      expect(nearest.distanceKm, lessThan(1));
    });

    test('returns null when there are no hotels', () {
      expect(findNearestHotel(fcsitLat, fcsitLng, []), isNull);
    });
  });

  group('formatDistance', () {
    test('under 1 km is shown in metres', () {
      expect(formatDistance(0.85), '850 m');
    });

    test('1 km or more is shown in km with one decimal', () {
      expect(formatDistance(3.456), '3.5 km');
      expect(formatDistance(12), '12.0 km');
    });
  });
}
