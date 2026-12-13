import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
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
  return DashboardRemoteDataSourceImpl(ref.watch(apiClientProvider));
});

/// Concrete [DashboardRepository] provider.
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(ref.watch(dashboardRemoteDataSourceProvider));
});

/// Async overview payload for the field officer dashboard (legacy combined).
final dashboardOverviewProvider = FutureProvider<DashboardOverview>((ref) {
  return ref.watch(dashboardRepositoryProvider).fetchOverview();
});

/// Fetches monitoring schedules for the current month (`GET /api/v1/schedules`).
final dashboardSchedulesProvider = FutureProvider<List<StationTask>>((
  ref,
) async {
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, 1);
  final to = DateTime(now.year, now.month + 1, 0);

  final result = await ref
      .watch(dashboardRepositoryProvider)
      .fetchSchedules(from: from, to: to);

  return switch (result) {
    Success<List<StationTask>>(:final value) => value,
    Err<List<StationTask>>(:final failure) => throw failure,
  };
});
