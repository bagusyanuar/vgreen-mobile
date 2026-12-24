import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_remote_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/repositories/stations_repository_impl.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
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

/// Immutable query key for `GET /api/v1/assignments`.
@immutable
class StationsQuery {
  StationsQuery({String search = '', this.status, this.perPage = 20})
    : search = search.trim();

  final String search;
  final StationStatus? status;
  final int perPage;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is StationsQuery &&
            search == other.search &&
            status == other.status &&
            perPage == other.perPage);
  }

  @override
  int get hashCode => Object.hash(search, status, perPage);
}

/// Immutable paginated feed state for `GET /api/v1/assignments`.
@immutable
class StationsFeedState {
  const StationsFeedState({
    required this.stations,
    required this.statusCounts,
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Station> stations;
  final StationStatusCounts statusCounts;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final Failure? loadMoreError;

  bool get hasMore => currentPage < lastPage;

  StationsFeedState copyWith({
    List<Station>? stations,
    StationStatusCounts? statusCounts,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return StationsFeedState(
      stations: stations ?? this.stations,
      statusCounts: statusCounts ?? this.statusCounts,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
    );
  }
}

/// Manages accumulated pagination for [StationsQuery] so stations across pages
/// are merged without duplicates.
class StationsFeedNotifier extends AsyncNotifier<StationsFeedState> {
  StationsFeedNotifier(this.arg);

  final StationsQuery arg;

  @override
  Future<StationsFeedState> build() async {
    final result = await ref
        .watch(stationsRepositoryProvider)
        .fetchAssignments(
          search: arg.search.isEmpty ? null : arg.search,
          status: arg.status,
          page: 1,
          perPage: arg.perPage,
        );

    return switch (result) {
      Success<AssignmentsResult>(:final value) => StationsFeedState(
        stations: value.stations,
        statusCounts: value.statusCounts,
        currentPage: value.currentPage,
        lastPage: value.lastPage,
      ),
      Err<AssignmentsResult>(:final failure) => throw failure,
    };
  }

  /// Appends the next page of stations and deduplicates by station ID.
  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );

    final nextPage = current.currentPage + 1;
    final result = await ref
        .read(stationsRepositoryProvider)
        .fetchAssignments(
          search: arg.search.isEmpty ? null : arg.search,
          status: arg.status,
          page: nextPage,
          perPage: arg.perPage,
        );

    if (!ref.mounted) return;

    switch (result) {
      case Success<AssignmentsResult>(:final value):
        final existingIds = current.stations.map((s) => s.id).toSet();
        final merged = <Station>[
          ...current.stations,
          for (final station in value.stations)
            if (existingIds.add(station.id)) station,
        ];
        state = AsyncData(
          StationsFeedState(
            stations: merged,
            statusCounts: value.statusCounts,
            currentPage: value.currentPage,
            lastPage: value.lastPage,
          ),
        );
      case Err<AssignmentsResult>(:final failure):
        state = AsyncData(
          current.copyWith(isLoadingMore: false, loadMoreError: failure),
        );
    }
  }
}

/// Paginated feed provider for `GET /api/v1/assignments`.
final stationsFeedProvider =
    AsyncNotifierProvider.family<
      StationsFeedNotifier,
      StationsFeedState,
      StationsQuery
    >(StationsFeedNotifier.new, retry: (_, _) => null);
