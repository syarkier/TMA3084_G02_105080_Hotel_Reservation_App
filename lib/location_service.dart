import 'package:geolocator/geolocator.dart';

/// What happened when the app asked for the device location.
sealed class LocationResult {
  const LocationResult();
}

class LocationFound extends LocationResult {
  const LocationFound(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// Location services (GPS) are switched off on the device.
class LocationServiceOff extends LocationResult {
  const LocationServiceOff();
}

/// The user refused location permission.
class LocationDenied extends LocationResult {
  const LocationDenied({this.forever = false});

  /// True when the user chose "Don't allow" permanently.
  final bool forever;
}

/// The map depends on this only, so tests can use a fake location.
abstract class LocationService {
  Future<LocationResult> current();
}

/// Reads the real GPS position with geolocator (Lesson 10, slide 46).
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationResult> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationServiceOff();
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationDenied();
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationDenied(forever: true);
    }
    final position = await Geolocator.getCurrentPosition();
    return LocationFound(position.latitude, position.longitude);
  }
}
