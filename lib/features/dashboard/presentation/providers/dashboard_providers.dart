import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Simulated latency for [DashboardMockDataSourceImpl]; override in tests.
final dashboardMockDelayProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 800),
);

/// Provides either mock or remote [DashboardRemoteDataSource] based on
/// [MockFlags.dashboard].
final dashboardRemoteDataSourceProvider = Provider<DashboardRemoteDataSource>((
  ref,
) {
  if (MockFlags.dashboard) {
    return DashboardMockDataSourceImpl(
      delay: ref.watch(dashboardMockDelayProvider),
    );
  }
  return const DashboardRemoteDataSourceImpl();
});

/// Concrete [DashboardRepository] provider.
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(ref.watch(dashboardRemoteDataSourceProvider));
});

/// Async overview payload for the field officer dashboard.
final dashboardOverviewProvider = FutureProvider<DashboardOverview>((ref) {
  return ref.watch(dashboardRepositoryProvider).fetchOverview();
});
