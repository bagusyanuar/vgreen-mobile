import 'package:vgreen_mobile/core/network/api_response.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_data.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_session_model.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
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

  @override
  Future<ScheduleSessionsResponseModel> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final allModels = DashboardMockData.stations
        .map(_toScheduleModel)
        .toList(growable: false);
    final normalizedSearch = search?.trim().toLowerCase() ?? '';
    final filtered = allModels
        .where((schedule) {
          final station = schedule.stations.firstOrNull;
          if (station == null) return false;
          final matchesStatus = switch (status) {
            null => true,
            ScheduleSessionStatus.waiting => station.scheduledReport == null,
            ScheduleSessionStatus.pendingReview =>
              station.scheduledReport?.approvalStatus?.id == 'PENDING_REVIEW',
            ScheduleSessionStatus.revisionRequired =>
              station.scheduledReport?.approvalStatus?.id ==
                  'REVISION_REQUIRED',
            ScheduleSessionStatus.approved =>
              station.scheduledReport?.approvalStatus?.id == 'APPROVED',
          };
          if (!matchesStatus) return false;
          if (normalizedSearch.isEmpty) return true;
          final summary = station.summary;
          return (summary.name ?? '').toLowerCase().contains(
                normalizedSearch,
              ) ||
              (summary.code ?? '').toLowerCase().contains(normalizedSearch) ||
              (summary.address ?? '').toLowerCase().contains(normalizedSearch);
        })
        .toList(growable: false);

    final items = filtered
        .map((schedule) {
          final station = schedule.stations.first;
          return ScheduleSessionModel(
            key: '${schedule.id}:${station.summary.id}',
            scheduleId: schedule.id,
            scheduleDate: schedule.date,
            startDate: schedule.startDate ?? schedule.date,
            endDate: schedule.endDate ?? schedule.date,
            vendorOrganization: 'VGreen Mock Vendor',
            areaName: 'Area Preview',
            station: station.summary,
            daysOverdue: station.scheduledReport == null ? 0 : null,
            report: station.scheduledReport,
          );
        })
        .toList(growable: false);

    return ScheduleSessionsResponseModel(
      items: items,
      meta: PaginationMeta(
        page: page,
        limit: perPage,
        total: items.length,
        totalPages: 1,
        statusCounts: {
          'all': DashboardMockData.stations.length,
          'waiting': DashboardMockData.stations
              .where((s) => s.status == StationSurveyStatus.needsSurvey)
              .length,
          'pending_review': DashboardMockData.stations
              .where((s) => s.status == StationSurveyStatus.pendingReview)
              .length,
          'revision_required': DashboardMockData.stations
              .where((s) => s.status == StationSurveyStatus.needsRevision)
              .length,
          'approved': DashboardMockData.stations
              .where((s) => s.status == StationSurveyStatus.approved)
              .length,
        },
      ),
    );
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
