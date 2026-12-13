import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_data.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_remote_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';

/// Mock [StationsRemoteDataSource] backed by [StationsMockData].
class StationsMockDataSourceImpl implements StationsRemoteDataSource {
  const StationsMockDataSourceImpl({this.delay = Duration.zero});

  final Duration delay;

  @override
  Future<AssignmentsPageModel> fetchAssignments({
    String? search,
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final normalizedSearch = search?.trim().toLowerCase() ?? '';
    final searchMatched = StationsMockData.stations
        .where((station) {
          if (normalizedSearch.isEmpty) return true;
          return station.code.toLowerCase().contains(normalizedSearch) ||
              station.name.toLowerCase().contains(normalizedSearch) ||
              station.address.toLowerCase().contains(normalizedSearch);
        })
        .toList(growable: false);

    final statusCounts = <String, int>{
      'OPERATIONAL': searchMatched
          .where((s) => s.status == StationStatus.live)
          .length,
      'CONSTRUCTION': searchMatched
          .where((s) => s.status == StationStatus.inProgress)
          .length,
      'ON_HOLD': searchMatched
          .where((s) => s.status == StationStatus.survey)
          .length,
    };

    final normalizedStatus = status?.trim().toUpperCase();
    final filtered = searchMatched
        .where((station) {
          if (normalizedStatus == null || normalizedStatus.isEmpty) return true;
          return switch (normalizedStatus) {
            'OPERATIONAL' => station.status == StationStatus.live,
            'CONSTRUCTION' => station.status == StationStatus.inProgress,
            'ON_HOLD' => station.status == StationStatus.survey,
            _ => true,
          };
        })
        .toList(growable: false);

    final startIndex = ((page - 1) * perPage).clamp(0, filtered.length);
    final endIndex = (startIndex + perPage).clamp(0, filtered.length);
    final pagedItems = filtered
        .sublist(startIndex, endIndex)
        .map(_toSummaryModel)
        .toList(growable: false);

    final lastPage = filtered.isEmpty ? 1 : (filtered.length / perPage).ceil();

    return AssignmentsPageModel(
      items: pagedItems,
      currentPage: page,
      lastPage: lastPage,
      total: filtered.length,
      statusCounts: statusCounts,
    );
  }

  static StationSummaryModel _toSummaryModel(Station station) {
    final facility = switch (station.fleetType) {
      StationFleetType.car => const RefModel(id: 'EVCS', name: 'EVCS'),
      StationFleetType.motor => const RefModel(id: 'BSS', name: 'BSS'),
      StationFleetType.hybrid => const RefModel(
        id: 'COMBINED',
        name: 'COMBINED',
      ),
    };
    final status = switch (station.status) {
      StationStatus.live => const RefModel(id: 'OPERATIONAL', name: 'Go Live'),
      StationStatus.inProgress => const RefModel(
        id: 'CONSTRUCTION',
        name: 'On Progress',
      ),
      StationStatus.survey => const RefModel(id: 'ON_HOLD', name: 'On Hold'),
    };
    final landlord = switch (station.landOwnership) {
      StationLandOwnership.government => const RefModel(
        id: 'PEMERINTAH',
        name: 'Pemerintah',
      ),
      StationLandOwnership.private => const RefModel(
        id: 'SWASTA',
        name: 'Swasta',
      ),
    };

    return StationSummaryModel(
      id: station.id,
      code: station.code,
      name: station.name,
      facilityType: facility,
      status: status,
      address: station.address,
      socketTypes: station.connectorInfo,
      landlordType: landlord,
    );
  }
}
