import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/hotel_map_page.dart';
import 'package:hotel_reservation_app/location_service.dart';

// Two hotels about 3 km from FCSIT in different directions, so their
// markers do not overlap at the start zoom (1 pixel is about 38 m).
const testHotels = [
  Hotel(
    id: 'h1',
    name: 'Samarahan Inn',
    address: 'Kota Samarahan',
    latitude: 1.5000,
    longitude: 110.4300,
    pricePerNight: 120,
  ),
  Hotel(
    id: 'h2',
    name: 'Campus Lodge',
    address: 'Near UNIMAS',
    latitude: 1.4400,
    longitude: 110.4000,
    pricePerNight: 90,
  ),
];

/// A fake GPS that always gives the same result.
class FakeLocationService implements LocationService {
  FakeLocationService(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> current() async => result;
}

/// The test location: FCSIT itself.
const atFcsit = LocationFound(1.46829, 110.42905);

const mapButtons = [
  'Zoom in',
  'Zoom out',
  'Rotate 45°',
  'Back to FCSIT',
  'Locate me',
  'Hotel list',
];

Future<void> pumpMap(
  WidgetTester tester, {
  String tileKey = '',
  LocationResult location = atFcsit,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HotelMapPage(
        hotels: Stream.value(testHotels),
        tileKey: tileKey,
        location: FakeLocationService(location),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows FCSIT and a marker for every hotel', (tester) async {
    await pumpMap(tester);

    expect(find.text('Hotel Map'), findsOneWidget);
    expect(find.byTooltip('FCSIT, UNIMAS'), findsOneWidget);
    expect(find.byTooltip('Samarahan Inn'), findsOneWidget);
    expect(find.byTooltip('Campus Lodge'), findsOneWidget);
  });

  testWidgets('every map button has a tooltip', (tester) async {
    await pumpMap(tester);

    for (final tip in mapButtons) {
      expect(find.byTooltip(tip), findsOneWidget, reason: tip);
    }
  });

  testWidgets('the map buttons move the map without errors', (tester) async {
    await pumpMap(tester);

    for (final tip in ['Zoom in', 'Zoom out', 'Rotate 45°', 'Back to FCSIT']) {
      await tester.tap(find.byTooltip(tip));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a hotel marker shows its name and price',
      (tester) async {
    await pumpMap(tester);
    await tester.tap(find.byTooltip('Samarahan Inn'));
    await tester.pumpAndSettle();

    expect(find.text('Samarahan Inn'), findsOneWidget);
    expect(find.textContaining('RM 120 / night'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('RM 120 / night'), findsNothing);
  });

  testWidgets('without a MapTiler key a message explains the missing tiles',
      (tester) async {
    await pumpMap(tester);

    expect(find.textContaining('no MapTiler key'), findsOneWidget);
  });

  testWidgets('Locate me shows the nearest hotel and the distance',
      (tester) async {
    await pumpMap(tester);
    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();

    // From FCSIT, Samarahan Inn is about 3.5 km and Campus Lodge 4.5 km.
    expect(
      find.text('Nearest hotel: Samarahan Inn, 3.5 km away'),
      findsOneWidget,
    );
    expect(find.byTooltip('You are here'), findsOneWidget);
    expect(find.textContaining('RM 120 / night'), findsOneWidget);
  });

  testWidgets('Locate me with GPS off asks to turn it on', (tester) async {
    await pumpMap(tester, location: const LocationServiceOff());
    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();

    expect(
      find.text('Turn on location (GPS) to find the nearest hotel.'),
      findsOneWidget,
    );
    expect(find.byTooltip('You are here'), findsNothing);
  });

  testWidgets('Locate me with permission denied asks to allow location',
      (tester) async {
    await pumpMap(tester, location: const LocationDenied());
    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location permission is off. Allow location to find the nearest hotel.',
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('You are here'), findsNothing);

    // The hotel markers and the other buttons still work.
    expect(find.byTooltip('Samarahan Inn'), findsOneWidget);
    expect(find.byTooltip('Campus Lodge'), findsOneWidget);
    for (final tip in ['Zoom in', 'Zoom out', 'Rotate 45°', 'Back to FCSIT']) {
      await tester.tap(find.byTooltip(tip));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Samarahan Inn'));
    await tester.pumpAndSettle();
    expect(find.textContaining('RM 120 / night'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Locate me with permission denied forever points to Settings',
      (tester) async {
    await pumpMap(tester, location: const LocationDenied(forever: true));
    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location permission is off. Turn it on in Settings > Apps > '
        'hotel_reservation_app > Permissions.',
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('You are here'), findsNothing);
    expect(find.byTooltip('Samarahan Inn'), findsOneWidget);
    expect(find.byTooltip('Locate me'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hotel list lets the guest pick a hotel without a pin',
      (tester) async {
    await pumpMap(tester);
    await tester.tap(find.byTooltip('Hotel list'));
    await tester.pumpAndSettle();

    expect(find.text('Hotels'), findsOneWidget);
    expect(find.text('Samarahan Inn'), findsOneWidget);
    expect(find.text('Campus Lodge'), findsOneWidget);

    await tester.tap(find.text('Campus Lodge'));
    await tester.pumpAndSettle();

    expect(find.text('Hotels'), findsNothing);
    expect(find.textContaining('RM 90 / night'), findsOneWidget);
  });
}
