import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_data.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';

/// Mock data source simulating network latency for dashboard skeleton loading.
class DashboardMockDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardMockDataSourceImpl({
    this.delay = const Duration(milliseconds: 800),
  });

  final Duration delay;

  @override
  Future<DashboardOverview> fetchOverview() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return DashboardOverview(
      summary: DashboardMockData.summary,
      stations: DashboardMockData.stations,
    );
  }

  @override
  Future<List<ScheduleModel>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    return DashboardMockData.stations
        .map(_toScheduleModel)
        .toList(growable: false);
  }

  static ScheduleModel _toScheduleModel(StationTask task) {
    final date = task.scheduledDate;
    final dateStr =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final facility = switch (task.vehicleType) {
      StationVehicleType.car => const RefModel(id: 'EVCS', name: 'EVCS'),
      StationVehicleType.motor => const RefModel(id: 'BSS', name: 'BSS'),
      StationVehicleType.hybrid => const RefModel(
        id: 'COMBINED',
        name: 'COMBINED',
      ),
    };

    final ScheduledReportModel? report = switch (task.status) {
      StationSurveyStatus.needsSurvey => null,
      StationSurveyStatus.needsRevision => ScheduledReportModel(
        id: task.reportId ?? 'rep-${task.id}',
        approvalStatus: const RefModel(
          id: 'REVISION_REQUIRED',
          name: 'Perlu Revisi',
        ),
        rejectionReason: task.reviewNote,
      ),
      StationSurveyStatus.pendingReview => ScheduledReportModel(
        id: task.reportId ?? 'rep-${task.id}',
        approvalStatus: const RefModel(
          id: 'PENDING_REVIEW',
          name: 'Menunggu Review',
        ),
      ),
      StationSurveyStatus.approved => ScheduledReportModel(
        id: task.reportId ?? 'rep-${task.id}',
        approvalStatus: const RefModel(id: 'APPROVED', name: 'Disetujui'),
      ),
    };

    return ScheduleModel(
      id: task.scheduleId ?? 'sch-${task.id}',
      date: dateStr,
      stations: [
        ScheduleStationModel(
          summary: StationSummaryModel(
            id: task.id,
            code: task.code,
            name: task.name,
            address: task.address,
            facilityType: facility,
          ),
          scheduledReport: report,
        ),
      ],
    );
  }
}
