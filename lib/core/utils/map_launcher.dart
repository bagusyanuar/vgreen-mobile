import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Utilities for validating coordinates and opening external map apps.
abstract final class MapLauncher {
  /// Returns `true` when [latitude] and [longitude] are finite, within valid
  /// geographic bounds, and not the placeholder `(0, 0)` pair.
  static bool hasValidCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return false;
    if (!latitude.isFinite || !longitude.isFinite) return false;
    if (latitude < -90.0 || latitude > 90.0) return false;
    if (longitude < -180.0 || longitude > 180.0) return false;
    if (latitude == 0.0 && longitude == 0.0) return false;
    return true;
  }

  /// Builds a native `geo:` URI targeting [latitude], [longitude] with an
  /// optional pin [label].
  static Uri buildGeoUri({
    required double latitude,
    required double longitude,
    String? label,
  }) {
    final trimmedLabel = label?.trim();
    final query = (trimmedLabel != null && trimmedLabel.isNotEmpty)
        ? '$latitude,$longitude($trimmedLabel)'
        : '$latitude,$longitude';
    return Uri(
      scheme: 'geo',
      path: '$latitude,$longitude',
      queryParameters: <String, String>{'q': query},
    );
  }

  /// Builds a universal Google Maps search URL for [latitude], [longitude].
  static Uri buildGoogleMapsWebUri({
    required double latitude,
    required double longitude,
  }) {
    return Uri.https('www.google.com', '/maps/search/', <String, String>{
      'api': '1',
      'query': '$latitude,$longitude',
    });
  }

  /// Builds a Google Maps Directions URL targeting [destinationLatitude],
  /// [destinationLongitude], optionally starting from [originLatitude],
  /// [originLongitude] when valid.
  static Uri buildGoogleMapsDirectionsUri({
    required double destinationLatitude,
    required double destinationLongitude,
    double? originLatitude,
    double? originLongitude,
    String travelMode = 'driving',
  }) {
    final params = <String, String>{
      'api': '1',
      'destination': '$destinationLatitude,$destinationLongitude',
      'travelmode': travelMode,
    };
    if (hasValidCoordinates(originLatitude, originLongitude)) {
      params['origin'] = '$originLatitude,$originLongitude';
    }
    return Uri.https('www.google.com', '/maps/dir/', params);
  }

  /// Opens a route in Google Maps from optional [originLatitude],
  /// [originLongitude] to [destinationLatitude], [destinationLongitude].
  ///
  /// When origin is omitted or invalid, Google Maps uses the device's current
  /// location automatically. Falls back to [openCoordinates] if the directions
  /// URL cannot be launched.
  static Future<bool> openRouteToCoordinates({
    required double destinationLatitude,
    required double destinationLongitude,
    double? originLatitude,
    double? originLongitude,
    String? destinationLabel,
  }) async {
    if (!hasValidCoordinates(destinationLatitude, destinationLongitude)) {
      return false;
    }

    final directionsUri = buildGoogleMapsDirectionsUri(
      destinationLatitude: destinationLatitude,
      destinationLongitude: destinationLongitude,
      originLatitude: originLatitude,
      originLongitude: originLongitude,
    );

    try {
      final openedDirections = await launchUrl(
        directionsUri,
        mode: LaunchMode.externalApplication,
      );
      if (openedDirections) return true;
    } catch (_) {
      // Fall through to pin-based map launch.
    }

    return openCoordinates(
      latitude: destinationLatitude,
      longitude: destinationLongitude,
      label: destinationLabel,
    );
  }

  /// Opens [latitude], [longitude] in an external map app, falling back to
  /// Google Maps in the browser if the native `geo:` handler is unavailable.
  static Future<bool> openCoordinates({
    required double latitude,
    required double longitude,
    String? label,
  }) async {
    if (!hasValidCoordinates(latitude, longitude)) return false;

    final geoUri = buildGeoUri(
      latitude: latitude,
      longitude: longitude,
      label: label,
    );
    final webUri = buildGoogleMapsWebUri(
      latitude: latitude,
      longitude: longitude,
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final openedGeo = await launchUrl(
          geoUri,
          mode: LaunchMode.externalApplication,
        );
        if (openedGeo) return true;
      } catch (_) {
        // Fall through to universal Google Maps URL.
      }
    }

    try {
      return await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
