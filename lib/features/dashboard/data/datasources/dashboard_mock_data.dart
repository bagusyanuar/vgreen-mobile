import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_data.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';

/// Mock station assignments for field-officer dashboard UI preview.
abstract final class DashboardMockData {
  static final DateTime _now = DateTime.now();
  static final DateTime _today = DateTime(_now.year, _now.month, _now.day);
  static final int _daysInMonth = DateTime(_now.year, _now.month + 1, 0).day;
  static final DateTime _otherDay1 = _now.day < _daysInMonth
      ? _today.add(const Duration(days: 1))
      : _today.subtract(const Duration(days: 1));
  static final DateTime _otherDay2 = _now.day + 2 <= _daysInMonth
      ? _today.add(const Duration(days: 2))
      : _today.subtract(const Duration(days: 2));
  static final DateTime _nextMonthDay1 = DateTime(_now.year, _now.month + 1, 5);
  static final DateTime _nextMonthDay2 = DateTime(
    _now.year,
    _now.month + 1,
    12,
  );

  static final List<StationTask> stations = [
    StationTask(
      id: 'st-01',
      code: 'ST-01',
      name: 'SPKLU Kemang Raya Selatan',
      address: 'Jl. Kemang Raya No. 18, Jakarta Selatan',
      distanceLabel: '1.2 km',
      vehicleType: StationVehicleType.car,
      status: StationSurveyStatus.needsRevision,
      hasPhotoDocumentation: true,
      scheduledDate: _today,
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
      scheduledDate: _today,
    ),
    StationTask(
      id: 'st-05',
      code: 'ST-05',
      name: 'SPKLU Kuningan City P1',
      address: 'Jl. Prof. DR. Satrio Kav. 18, Setiabudi',
      distanceLabel: '2.1 km',
      vehicleType: StationVehicleType.car,
      status: StationSurveyStatus.approved,
      hasPhotoDocumentation: true,
      scheduledDate: _today,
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
      scheduledDate: _otherDay1,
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
      scheduledDate: _otherDay2,
    ),
    StationTask(
      id: 'st-11',
      code: 'ST-11',
      name: 'VGreen Hub Pondok Indah',
      address: 'Jl. Metro Pondok Indah No. 10',
      distanceLabel: '4.5 km',
      vehicleType: StationVehicleType.hybrid,
      status: StationSurveyStatus.needsSurvey,
      hasPhotoDocumentation: false,
      scheduledDate: _nextMonthDay1,
    ),
    StationTask(
      id: 'st-12',
      code: 'ST-12',
      name: 'Swap Station Tebet Eco Park',
      address: 'Jl. Tebet Barat Raya No. 22',
      distanceLabel: '3.8 km',
      vehicleType: StationVehicleType.motor,
      status: StationSurveyStatus.approved,
      hasPhotoDocumentation: true,
      scheduledDate: _nextMonthDay2,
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
