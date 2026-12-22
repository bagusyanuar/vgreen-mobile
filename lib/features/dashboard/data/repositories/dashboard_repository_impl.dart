import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/mappers/schedule_mapper.dart';
import 'package:vgreen_mobile/features/dashboard/data/mappers/schedule_session_mapper.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Concrete [DashboardRepository] backed by [DashboardRemoteDataSource].
class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._dataSource);

  final DashboardRemoteDataSource _dataSource;

  @override
  Future<DashboardOverview> fetchOverview() => _dataSource.fetchOverview();

  @override
  Future<Result<List<StationTask>>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final schedules = await _dataSource.fetchSchedules(from: from, to: to);
      return Success(schedules.toStationTasks());
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<ScheduleSessionPage>> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _dataSource.fetchScheduleSessions(
        status: status,
        search: search,
        from: from,
        to: to,
        page: page,
        perPage: perPage,
      );
      return Success(
        ScheduleSessionPage(
          items: response.items
              .map((item) => item.toEntity())
              .toList(growable: false),
          counts: response.meta.toScheduleSessionCounts(),
          page: response.meta?.page ?? page,
          totalPages: response.meta?.totalPages ?? 1,
          total: response.meta?.total ?? response.items.length,
        ),
      );
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }
}
