import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Contract for fetching field-officer dashboard overview and schedule data.
abstract interface class DashboardRepository {
  Future<DashboardOverview> fetchOverview();

  Future<Result<List<StationTask>>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  });

  Future<Result<ScheduleSessionPage>> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  });
}
