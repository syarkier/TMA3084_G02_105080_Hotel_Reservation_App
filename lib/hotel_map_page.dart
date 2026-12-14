import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';

import 'geo.dart';
import 'hotel.dart';
import 'location_service.dart';
import 'map_config.dart';

class HotelMapPage extends StatefulWidget {
  const HotelMapPage({
    super.key,
    required this.hotels,
    this.tileKey = mapTilerKey,
    this.location = const GeolocatorLocationService(),
  });

  /// Hotels from Firestore, shown as markers.
  final Stream<List<Hotel>> hotels;

  /// MapTiler key. When empty, the map draws markers but no tiles.
  final String tileKey;

  /// Where the device is. Tests pass a fake.
  final LocationService location;

  @override
  State<HotelMapPage> createState() => _HotelMapPageState();
}

class _HotelMapPageState extends State<HotelMapPage> {
  late final MapController _map;
  Hotel? _selected;
  List<Hotel> _hotels = const [];
  LatLng? _me;
  String? _message;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _map = MapController();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    _map.move(_map.camera.center, _map.camera.zoom + delta);
  }

  void _rotate() {
    _map.rotate(_map.camera.rotation + 45);
  }

  void _backToFcsit() {
    _map.rotate(0);
    _map.move(fcsit, fcsitZoom);
    setState(() => _selected = null);
  }

  Future<void> _locateMe() async {
    setState(() {
      _locating = true;
      _message = null;
    });
    LocationResult result;
    try {
      result = await widget.location.current();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _message = 'Could not get your location. Try again.';
      });
      return;
    }
    if (!mounted) return;
    setState(() => _locating = false);

    switch (result) {
      case LocationFound(:final latitude, :final longitude):
        final here = LatLng(latitude, longitude);
        final nearest = findNearestHotel(latitude, longitude, _hotels);
        setState(() {
          _me = here;
          _selected = nearest?.hotel;
          _message = nearest == null
              ? 'No hotels to compare yet.'
              : 'Nearest hotel: ${nearest.hotel.name}, '
                  '${formatDistance(nearest.distanceKm)} away';
        });
        _map.move(here, 14);
      case LocationServiceOff():
        setState(() {
          _message = 'Turn on location (GPS) to find the nearest hotel.';
        });
      case LocationDenied(:final forever):
        setState(() {
          _message = forever
              ? 'Location permission is off. Turn it on in Settings > Apps > '
                  'hotel_reservation_app > Permissions.'
              : 'Location permission is off. '
                  'Allow location to find the nearest hotel.';
        });
    }
  }

  void _select(Hotel hotel, {double? zoom}) {
    setState(() => _selected = hotel);
    _map.move(
      LatLng(hotel.latitude, hotel.longitude),
      zoom ?? _map.camera.zoom,
    );
  }

  /// Usability fix: pins of hotels close together overlap at low zoom,
  /// so a list lets the guest pick any hotel without tapping a tiny pin.
  void _showHotelList() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Hotels')),
            if (_hotels.isEmpty) const ListTile(title: Text('No hotels yet.')),
            for (final hotel in _hotels)
              ListTile(
                leading: const Icon(Icons.hotel),
                title: Text(hotel.name),
                subtitle: Text('RM ${hotel.pricePerNight} / night'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _select(hotel, zoom: 16);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _mapButton(IconData icon, String tooltip, VoidCallback? onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: IconButton.filledTonal(
        tooltip: tooltip,
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }

  List<Marker> _markers(List<Hotel> hotels) {
    final me = _me;
    return [
      if (me != null)
        Marker(
          point: me,
          width: 28,
          height: 28,
          child: const Tooltip(
            message: 'You are here',
            child: Icon(Icons.my_location, color: Colors.blue, size: 28),
          ),
        ),
      const Marker(
        point: fcsit,
        width: 44,
        height: 44,
        child: Tooltip(
          message: 'FCSIT, UNIMAS',
          child: Icon(Icons.school, color: Colors.indigo, size: 36),
        ),
      ),
      for (final hotel in hotels)
        Marker(
          point: LatLng(hotel.latitude, hotel.longitude),
          width: 44,
          height: 44,
          child: Tooltip(
            message: hotel.name,
            child: GestureDetector(
              onTap: () => _select(hotel),
              child: Icon(
                Icons.location_pin,
                size: 40,
                color: hotel.id == _selected?.id ? Colors.orange : Colors.red,
              ),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Map')),
      body: StreamBuilder<List<Hotel>>(
        stream: widget.hotels,
        builder: (context, snapshot) {
          final hotels = snapshot.data ?? const <Hotel>[];
          _hotels = hotels;
          final message = _message;
          return Stack(
            children: [
              Positioned.fill(
                child: FlutterMap(
                  mapController: _map,
                  options: const MapOptions(
                    initialCenter: fcsit,
                    initialZoom: fcsitZoom,
                    minZoom: 8,
                    maxZoom: 19,
                  ),
                  children: [
                    if (widget.tileKey.isNotEmpty)
                      TileLayer(
                        urlTemplate: 'https://api.maptiler.com/maps/'
                            'openstreetmap/{z}/{x}/{y}.jpg'
                            '?key=${widget.tileKey}',
                        userAgentPackageName:
                            'com.example.hotel_reservation_app',
                      ),
                    MarkerLayer(rotate: true, markers: _markers(hotels)),
                  ],
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 72,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.tileKey.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'Map tiles are off: no MapTiler key. '
                            'Run with --dart-define-from-file=env.json',
                          ),
                        ),
                      ),
                    if (message != null)
                      Card(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(message),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Column(
                  children: [
                    _mapButton(Icons.add, 'Zoom in', () => _zoomBy(1)),
                    _mapButton(Icons.remove, 'Zoom out', () => _zoomBy(-1)),
                    _mapButton(Icons.rotate_right, 'Rotate 45°', _rotate),
                    _mapButton(Icons.school, 'Back to FCSIT', _backToFcsit),
                    _mapButton(Icons.list, 'Hotel list', _showHotelList),
                    _mapButton(
                      Icons.my_location,
                      'Locate me',
                      _locating ? null : _locateMe,
                    ),
                  ],
                ),
              ),
              if (selected != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 28,
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.hotel),
                      title: Text(selected.name),
                      subtitle: Text(
                        '${selected.address}\n'
                        'RM ${selected.pricePerNight} / night',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        tooltip: 'Close',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _selected = null),
                      ),
                    ),
                  ),
                ),
              const Positioned(
                left: 4,
                bottom: 4,
                child: ColoredBox(
                  color: Colors.white70,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '© MapTiler © OpenStreetMap contributors',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
