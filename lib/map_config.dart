import 'package:free_map/free_map.dart';

/// MapTiler key, passed in at build time with
/// --dart-define-from-file=env.json. It is never written in the code.
/// Empty in tests and CI, so the map then draws no tiles.
const mapTilerKey = String.fromEnvironment('MAPTILER_KEY');

/// Faculty of Computer Science and IT, UNIMAS.
const fcsit = LatLng(1.46829, 110.42905);

/// Zoom 12 shows FCSIT and Kuching city on one phone screen.
const fcsitZoom = 12.0;
