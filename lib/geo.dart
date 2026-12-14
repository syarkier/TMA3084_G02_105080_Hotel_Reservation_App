import 'dart:math';

import 'hotel.dart';

/// Straight-line distance in kilometres between two points (haversine).
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  double rad(double degrees) => degrees * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return earthRadiusKm * 2 * atan2(sqrt(a), sqrt(1 - a));
}

class NearestHotel {
  const NearestHotel(this.hotel, this.distanceKm);

  final Hotel hotel;
  final double distanceKm;
}

/// The hotel closest to the given point, or null when there are no hotels.
NearestHotel? findNearestHotel(double lat, double lng, List<Hotel> hotels) {
  NearestHotel? best;
  for (final hotel in hotels) {
    final km = distanceKm(lat, lng, hotel.latitude, hotel.longitude);
    if (best == null || km < best.distanceKm) {
      best = NearestHotel(hotel, km);
    }
  }
  return best;
}

/// 0.85 becomes "850 m", 3.456 becomes "3.5 km".
String formatDistance(double km) {
  if (km < 1) return '${(km * 1000).round()} m';
  return '${km.toStringAsFixed(1)} km';
}
