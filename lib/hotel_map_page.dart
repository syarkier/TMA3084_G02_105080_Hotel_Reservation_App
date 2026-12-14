import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';

import 'hotel.dart';
import 'map_config.dart';

class HotelMapPage extends StatefulWidget {
  const HotelMapPage({
    super.key,
    required this.hotels,
    this.tileKey = mapTilerKey,
  });

  /// Hotels from Firestore, shown as markers.
  final Stream<List<Hotel>> hotels;

  /// MapTiler key. When empty, the map draws markers but no tiles.
  final String tileKey;

  @override
  State<HotelMapPage> createState() => _HotelMapPageState();
}

class _HotelMapPageState extends State<HotelMapPage> {
  late final MapController _map;
  Hotel? _selected;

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

  void _select(Hotel hotel) {
    setState(() => _selected = hotel);
    _map.move(LatLng(hotel.latitude, hotel.longitude), _map.camera.zoom);
  }

  Widget _mapButton(IconData icon, String tooltip, VoidCallback onPressed) {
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
    return [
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
              if (widget.tileKey.isEmpty)
                const Positioned(
                  top: 12,
                  left: 12,
                  right: 72,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Map tiles are off: no MapTiler key. '
                        'Run with --dart-define-from-file=env.json',
                      ),
                    ),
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
