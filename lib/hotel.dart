/// A hotel stored in the Firestore `hotels` collection.
class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.pricePerNight,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final int pricePerNight;

  /// Reads one Firestore document. Returns null when the document has no
  /// usable latitude or longitude, so one bad document cannot break the app.
  static Hotel? tryFromMap(String id, Map<String, dynamic> data) {
    final lat = data['latitude'];
    final lng = data['longitude'];
    if (lat is! num || lng is! num) return null;
    final price = data['pricePerNight'];
    return Hotel(
      id: id,
      name: data['name'] as String? ?? 'Unnamed hotel',
      address: data['address'] as String? ?? '',
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
      pricePerNight: price is num ? price.toInt() : 0,
    );
  }
}
