import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';

/// Anti-Corruption Layer (ACL) mapping [StationSummaryModel] to [Station].
extension StationSummaryMapper on StationSummaryModel {
  Station toEntity() {
    final resolvedAddress = (address ?? '').trim();
    final locationParts = [
      city?.trim(),
      province?.trim(),
    ].whereType<String>().where((part) => part.isNotEmpty).join(', ');

    return Station(
      id: (id ?? '').trim(),
      code: (code ?? '').trim(),
      name: (name ?? '').trim().isNotEmpty ? name!.trim() : 'Stasiun VGreen',
      address: resolvedAddress.isNotEmpty
          ? resolvedAddress
          : (locationParts.isNotEmpty ? locationParts : '-'),
      distanceKm: 0.0,
      fleetType: _mapFleetType(facilityType?.id),
      landOwnership: _mapLandOwnership(landlordType?.id),
      status: _mapStatus(status?.id),
      powerSpec: _formatPowerSpec(powerCapacityKw),
      connectorInfo: _formatConnectorInfo(socketTypes, slotCount),
    );
  }

  static StationFleetType _mapFleetType(String? id) {
    return switch (id?.trim().toUpperCase()) {
      'EVCS' => StationFleetType.car,
      'BSS' => StationFleetType.motor,
      'COMBINED' => StationFleetType.hybrid,
      _ => StationFleetType.car,
    };
  }

  static StationStatus _mapStatus(String? id) {
    return switch (id?.trim().toUpperCase()) {
      'OPERATIONAL' => StationStatus.live,
      'CONSTRUCTION' => StationStatus.inProgress,
      'ON_HOLD' => StationStatus.survey,
      _ => StationStatus.survey,
    };
  }

  static StationLandOwnership _mapLandOwnership(String? id) {
    return switch (id?.trim().toUpperCase()) {
      'PEMERINTAH' => StationLandOwnership.government,
      _ => StationLandOwnership.private,
    };
  }

  static String _formatPowerSpec(double? powerKw) {
    if (powerKw == null || powerKw <= 0) return '-';
    if (powerKw == powerKw.truncateToDouble()) {
      return '${powerKw.toInt()} kW';
    }
    return '${powerKw.toStringAsFixed(1)} kW';
  }

  static String _formatConnectorInfo(String? socketTypes, int? slotCount) {
    final trimmedSockets = socketTypes?.trim() ?? '';
    final hasSlots = slotCount != null && slotCount > 0;
    if (trimmedSockets.isNotEmpty && hasSlots) {
      return '$trimmedSockets ($slotCount slot)';
    }
    if (trimmedSockets.isNotEmpty) return trimmedSockets;
    if (hasSlots) return '$slotCount slot';
    return '-';
  }
}

/// Anti-Corruption Layer (ACL) mapping [AssignmentsPageModel] to
/// [AssignmentsResult] and [StationStatusCounts].
extension AssignmentsPageMapper on AssignmentsPageModel {
  StationStatusCounts toStatusCounts() {
    final live = statusCounts['OPERATIONAL'] ?? 0;
    final inProgress = statusCounts['CONSTRUCTION'] ?? 0;
    final onHold = statusCounts['ON_HOLD'] ?? 0;
    final resolvedTotal = total > 0 ? total : (live + inProgress + onHold);

    return StationStatusCounts(
      total: resolvedTotal,
      live: live,
      inProgress: inProgress,
      onHold: onHold,
    );
  }

  AssignmentsResult toEntity() {
    return AssignmentsResult(
      stations: items.map((item) => item.toEntity()).toList(growable: false),
      statusCounts: toStatusCounts(),
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }
}

/// Maps domain [StationStatus] filter values to backend `status` query values.
extension StationStatusQueryMapper on StationStatus {
  String toApiValue() {
    return switch (this) {
      StationStatus.live => 'OPERATIONAL',
      StationStatus.inProgress => 'CONSTRUCTION',
      StationStatus.survey => 'ON_HOLD',
    };
  }
}
