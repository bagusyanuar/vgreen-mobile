import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_data.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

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
}
