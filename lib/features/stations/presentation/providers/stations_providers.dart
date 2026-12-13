import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_remote_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/repositories/stations_repository_impl.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';
import 'package:vgreen_mobile/features/stations/domain/repositories/stations_repository.dart';

/// Simulated latency for [StationsMockDataSourceImpl]; override in tests.
final stationsMockDelayProvider = Provider<Duration>((ref) => Duration.zero);

/// Provides either mock or remote [StationsRemoteDataSource] based on
/// [MockFlags.stations].
final stationsRemoteDataSourceProvider = Provider<StationsRemoteDataSource>((
  ref,
) {
  if (MockFlags.stations) {
    return StationsMockDataSourceImpl(
      delay: ref.watch(stationsMockDelayProvider),
    );
  }
  return StationsRemoteDataSourceImpl(ref.watch(apiClientProvider));
});

/// Concrete [StationsRepository] provider.
final stationsRepositoryProvider = Provider<StationsRepository>((ref) {
  return StationsRepositoryImpl(ref.watch(stationsRemoteDataSourceProvider));
});

/// Fetches aggregated station counts per lifecycle status (`GET /assignments`).
///
/// Requests `perPage: 1` since only `meta.status_counts` and `meta.total` are
/// needed for the dashboard station Bento cards.
final stationStatusSummaryProvider = FutureProvider<StationStatusCounts>((
  ref,
) async {
  final result = await ref
      .watch(stationsRepositoryProvider)
      .fetchAssignments(perPage: 1);

  return switch (result) {
    Success<AssignmentsResult>(:final value) => value.statusCounts,
    Err<AssignmentsResult>(:final failure) => throw failure,
  };
});
