import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Concrete [DashboardRepository] backed by [DashboardRemoteDataSource].
class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._dataSource);

  final DashboardRemoteDataSource _dataSource;

  @override
  Future<DashboardOverview> fetchOverview() => _dataSource.fetchOverview();
}
