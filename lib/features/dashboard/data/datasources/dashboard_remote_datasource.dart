import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Remote data source contract for dashboard overview data.
abstract interface class DashboardRemoteDataSource {
  Future<DashboardOverview> fetchOverview();
}

/// Placeholder remote data source implementation until backend endpoints ship.
class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardRemoteDataSourceImpl();

  @override
  Future<DashboardOverview> fetchOverview() {
    throw UnimplementedError(
      'Dashboard remote endpoint is not connected yet. Keep MockFlags.dashboard = true.',
    );
  }
}
