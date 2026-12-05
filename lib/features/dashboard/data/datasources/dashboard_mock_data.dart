import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_data.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';

/// Mock station assignments for field-officer dashboard UI preview.
abstract final class DashboardMockData {
  static const List<StationTask> stations = [
    StationTask(
      id: 'st-01',
      code: 'ST-01',
      name: 'SPKLU Kemang Raya Selatan',
      address: 'Jl. Kemang Raya No. 18, Jakarta Selatan',
      distanceLabel: '1.2 km',
      vehicleType: StationVehicleType.car,
      status: StationSurveyStatus.needsRevision,
      hasPhotoDocumentation: true,
      reviewNote: 'Foto tampak depan buram, mohon ambil ulang',
    ),
    StationTask(
      id: 'st-04',
      code: 'ST-04',
      name: 'VGreen Hub Senopati #04',
      address: 'Jl. Senopati No. 42, Kebayoran Baru',
      distanceLabel: '1.8 km',
      vehicleType: StationVehicleType.hybrid,
      status: StationSurveyStatus.needsSurvey,
      hasPhotoDocumentation: false,
    ),
    StationTask(
      id: 'st-07',
      code: 'ST-07',
      name: 'Swap Station Blok M Plaza',
      address: 'Jl. Bulungan No. 76, Kramat Pela',
      distanceLabel: '2.4 km',
      vehicleType: StationVehicleType.motor,
      status: StationSurveyStatus.needsSurvey,
      hasPhotoDocumentation: false,
    ),
    StationTask(
      id: 'st-09',
      code: 'ST-09',
      name: 'SPKLU SCBD Lot 14',
      address: 'Jl. Jend. Sudirman Kav. 52-53',
      distanceLabel: '3.1 km',
      vehicleType: StationVehicleType.car,
      status: StationSurveyStatus.pendingReview,
      hasPhotoDocumentation: true,
    ),
  ];

  static final DashboardSummary summary = DashboardSummary(
    completedCount: 3,
    totalAssignedCount: 8,
    newFromAdminCount: 2,
    totalStationsCount: StationsMockData.stations.length,
    liveStationsCount: StationsMockData.stations
        .where((s) => s.status == StationStatus.live)
        .length,
    inProgressStationsCount: StationsMockData.stations
        .where((s) => s.status == StationStatus.inProgress)
        .length,
    surveyStationsCount: StationsMockData.stations
        .where((s) => s.status == StationStatus.survey)
        .length,
    priorityStation: stations[1],
    upcomingStationCodes: const ['ST-04 · Senopati', 'ST-07 · Blok M'],
  );
}
