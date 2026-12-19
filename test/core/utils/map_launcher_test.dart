import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/utils/map_launcher.dart';

void main() {
  group('MapLauncher', () {
    test('hasValidCoordinates rejects null, zero-zero, non-finite, and out of range', () {
      expect(MapLauncher.hasValidCoordinates(null, 106.8), isFalse);
      expect(MapLauncher.hasValidCoordinates(-6.2, null), isFalse);
      expect(MapLauncher.hasValidCoordinates(0.0, 0.0), isFalse);
      expect(MapLauncher.hasValidCoordinates(double.nan, 106.8), isFalse);
      expect(MapLauncher.hasValidCoordinates(-91.0, 106.8), isFalse);
      expect(MapLauncher.hasValidCoordinates(-6.2, 181.0), isFalse);
      expect(MapLauncher.hasValidCoordinates(-6.2383, 106.9756), isTrue);
    });

    test('buildGeoUri encodes label and coordinates cleanly', () {
      final uri = MapLauncher.buildGeoUri(
        latitude: -6.2383,
        longitude: 106.9756,
        label: 'VG-BDG-00001 - Bandung',
      );

      expect(uri.scheme, 'geo');
      expect(uri.path, '-6.2383,106.9756');
      expect(
        uri.queryParameters['q'],
        '-6.2383,106.9756(VG-BDG-00001 - Bandung)',
      );
    });

    test('buildGoogleMapsWebUri creates universal Google Maps query URL', () {
      final uri = MapLauncher.buildGoogleMapsWebUri(
        latitude: -6.2383,
        longitude: 106.9756,
      );

      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/search/');
      expect(uri.queryParameters['api'], '1');
      expect(uri.queryParameters['query'], '-6.2383,106.9756');
    });

    test('buildGoogleMapsDirectionsUri includes valid origin or omits invalid origin', () {
      final withOrigin = MapLauncher.buildGoogleMapsDirectionsUri(
        destinationLatitude: -6.9175,
        destinationLongitude: 107.6191,
        originLatitude: -6.2,
        originLongitude: 106.8,
      );

      expect(withOrigin.scheme, 'https');
      expect(withOrigin.host, 'www.google.com');
      expect(withOrigin.path, '/maps/dir/');
      expect(withOrigin.queryParameters['api'], '1');
      expect(withOrigin.queryParameters['origin'], '-6.2,106.8');
      expect(withOrigin.queryParameters['destination'], '-6.9175,107.6191');
      expect(withOrigin.queryParameters['travelmode'], 'driving');

      final withoutOrigin = MapLauncher.buildGoogleMapsDirectionsUri(
        destinationLatitude: -6.9175,
        destinationLongitude: 107.6191,
        originLatitude: 0.0,
        originLongitude: 0.0,
      );

      expect(withoutOrigin.queryParameters.containsKey('origin'), isFalse);
      expect(withoutOrigin.queryParameters['destination'], '-6.9175,107.6191');
    });
  });
}
