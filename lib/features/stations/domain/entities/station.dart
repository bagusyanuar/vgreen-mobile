/// Lifecycle status shown on the Stations directory page.
enum StationStatus { live, inProgress, survey }

/// Fleet segment supported by an EV charging station.
enum StationFleetType { car, motor, hybrid }

/// Land ownership category of an EV charging station site.
enum StationLandOwnership { private, government }

/// Pure domain entity representing an EV charging station in the directory.
class Station {
  const Station({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.fleetType,
    required this.landOwnership,
    required this.status,
    required this.powerSpec,
    required this.connectorInfo,
    this.progressPercent,
  });

  final String id;
  final String code;
  final String name;
  final String address;
  final double distanceKm;
  final StationFleetType fleetType;
  final StationLandOwnership landOwnership;
  final StationStatus status;
  final String powerSpec;
  final String connectorInfo;
  final int? progressPercent;

  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';

  /// Matches [selectedFleet] when exact or when this station supports both.
  bool matchesFleet(StationFleetType selectedFleet) {
    return switch (selectedFleet) {
      StationFleetType.car =>
        fleetType == StationFleetType.car ||
            fleetType == StationFleetType.hybrid,
      StationFleetType.motor =>
        fleetType == StationFleetType.motor ||
            fleetType == StationFleetType.hybrid,
      StationFleetType.hybrid => fleetType == StationFleetType.hybrid,
    };
  }
}
