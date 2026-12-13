import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/mappers/schedule_mapper.dart';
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
}
