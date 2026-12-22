import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/monitoring/data/datasources/monitoring_mock_datasource.dart';
import 'package:vgreen_mobile/features/monitoring/data/datasources/monitoring_remote_datasource.dart';
import 'package:vgreen_mobile/features/monitoring/data/repositories/monitoring_repository_impl.dart';
import 'package:vgreen_mobile/features/monitoring/data/services/monitoring_photo_service.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';
import 'package:vgreen_mobile/features/monitoring/domain/repositories/monitoring_repository.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';

/// Simulated latency for [MonitoringMockDataSourceImpl]; override in tests.
final monitoringMockDelayProvider = Provider<Duration>((ref) => Duration.zero);

/// Provides either mock or remote [MonitoringRemoteDataSource] based on
/// [MockFlags.monitoring].
final monitoringRemoteDataSourceProvider = Provider<MonitoringRemoteDataSource>(
  (ref) {
    if (MockFlags.monitoring) {
      return MonitoringMockDataSourceImpl(
        delay: ref.watch(monitoringMockDelayProvider),
      );
    }
    return MonitoringRemoteDataSourceImpl(ref.watch(apiClientProvider));
  },
);

/// Concrete [MonitoringRepository] provider.
final monitoringRepositoryProvider = Provider<MonitoringRepository>((ref) {
  return MonitoringRepositoryImpl(
    ref.watch(monitoringRemoteDataSourceProvider),
  );
});

/// Immutable family key for [monitoringFormBootstrapProvider].
@immutable
class MonitoringBootstrapKey {
  const MonitoringBootstrapKey({required this.stationId, this.reportId});

  final String stationId;
  final String? reportId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is MonitoringBootstrapKey &&
            stationId == other.stationId &&
            reportId == other.reportId);
  }

  @override
  int get hashCode => Object.hash(stationId, reportId);
}

/// Fetches fresh station machines (`GET /api/v1/stations/{id}`), required
/// photo checklist slots (`GET /api/v1/checklist-slots`), and optionally an
/// existing inspection report (`GET /api/v1/inspections/{id}`).
final monitoringFormBootstrapProvider = FutureProvider.autoDispose
    .family<MonitoringFormBootstrap, MonitoringBootstrapKey>((ref, key) async {
      final result = await ref
          .watch(monitoringRepositoryProvider)
          .fetchFormBootstrap(key.stationId, reportId: key.reportId);

      return switch (result) {
        Success<MonitoringFormBootstrap>(:final value) => value,
        Err<MonitoringFormBootstrap>(:final failure) => throw failure,
      };
    }, retry: (_, _) => null);

/// Reads the current access token so protected `/storage/...` inspection photos
/// can be loaded with `Authorization: Bearer <token>`.
final monitoringAuthTokenProvider = FutureProvider.autoDispose<String?>((ref) {
  return ref.watch(tokenStorageProvider).getAccessToken();
});

/// Fetches full station metadata (`GET /api/v1/stations/{id}`) on demand for
/// the reusable station detail bottom sheet (e.g. from `StationsPage`).
final stationDetailProvider = FutureProvider.autoDispose
    .family<StationDetailInfo, String>((ref, stationId) async {
      final result = await ref
          .watch(monitoringRepositoryProvider)
          .fetchStationDetail(stationId);

      return switch (result) {
        Success<StationDetailInfo>(:final value) => value,
        Err<StationDetailInfo>(:final failure) => throw failure,
      };
    }, retry: (_, _) => null);

/// Normalized date-only range key for `GET /api/v1/schedules`.
@immutable
class ScheduleDateRange {
  ScheduleDateRange({required DateTime from, required DateTime to})
    : from = DateTime(from.year, from.month, from.day),
      to = DateTime(to.year, to.month, to.day);

  /// Creates a range covering every calendar day in [month].
  factory ScheduleDateRange.forMonth(DateTime month) {
    return ScheduleDateRange(
      from: DateTime(month.year, month.month, 1),
      to: DateTime(month.year, month.month + 1, 0),
    );
  }

  /// Maximum inclusive span allowed by `GET /api/v1/schedules`.
  static const int maxDays = 31;

  final DateTime from;
  final DateTime to;

  /// Inclusive number of calendar days between [from] and [to].
  int get dayCount {
    final startUtc = DateTime.utc(from.year, from.month, from.day);
    final endUtc = DateTime.utc(to.year, to.month, to.day);
    return endUtc.difference(startUtc).inDays + 1;
  }

  /// Whether this range exceeds the backend limit of [maxDays] days.
  bool get exceedsMaxDays => dayCount > maxDays;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ScheduleDateRange && from == other.from && to == other.to);
  }

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'ScheduleDateRange(from: $from, to: $to)';
}

/// Fetches monitoring schedules for an arbitrary [ScheduleDateRange]
/// (`GET /api/v1/schedules?from=&to=`).
final monitoringSchedulesProvider =
    FutureProvider.family<List<StationTask>, ScheduleDateRange>((
      ref,
      range,
    ) async {
      final result = await ref
          .watch(dashboardRepositoryProvider)
          .fetchSchedules(from: range.from, to: range.to);

      return switch (result) {
        Success<List<StationTask>>(:final value) => value,
        Err<List<StationTask>>(:final failure) => throw failure,
      };
    }, retry: (_, _) => null);

/// Query key for `GET /api/v1/schedule-sessions`.
@immutable
class ScheduleSessionsQuery {
  ScheduleSessionsQuery({
    this.status,
    this.search = '',
    DateTime? from,
    DateTime? to,
    this.page = 1,
    this.perPage = 20,
  }) : from = from != null ? DateTime(from.year, from.month, from.day) : null,
       to = to != null ? DateTime(to.year, to.month, to.day) : null;

  final ScheduleSessionStatus? status;
  final String search;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int perPage;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ScheduleSessionsQuery &&
            status == other.status &&
            search == other.search &&
            from == other.from &&
            to == other.to &&
            page == other.page &&
            perPage == other.perPage);
  }

  @override
  int get hashCode => Object.hash(status, search, from, to, page, perPage);
}

/// Fetches paginated monitoring schedule sessions for status tabs
/// (`GET /api/v1/schedule-sessions`).
final scheduleSessionsProvider =
    FutureProvider.family<ScheduleSessionPage, ScheduleSessionsQuery>((
      ref,
      query,
    ) async {
      final result = await ref
          .watch(dashboardRepositoryProvider)
          .fetchScheduleSessions(
            status: query.status,
            search: query.search,
            from: query.from,
            to: query.to,
            page: query.page,
            perPage: query.perPage,
          );

      return switch (result) {
        Success<ScheduleSessionPage>(:final value) => value,
        Err<ScheduleSessionPage>(:final failure) => throw failure,
      };
    }, retry: (_, _) => null);

/// Immutable paginated feed state for `GET /api/v1/schedule-sessions`.
@immutable
class ScheduleSessionsFeedState {
  const ScheduleSessionsFeedState({
    required this.items,
    required this.counts,
    this.currentPage = 1,
    this.totalPages = 1,
    this.total = 0,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<ScheduleSessionItem> items;
  final ScheduleSessionCounts counts;
  final int currentPage;
  final int totalPages;
  final int total;
  final bool isLoadingMore;
  final Failure? loadMoreError;

  bool get hasMore => currentPage < totalPages;

  ScheduleSessionsFeedState copyWith({
    List<ScheduleSessionItem>? items,
    ScheduleSessionCounts? counts,
    int? currentPage,
    int? totalPages,
    int? total,
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return ScheduleSessionsFeedState(
      items: items ?? this.items,
      counts: counts ?? this.counts,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
    );
  }
}

/// Manages accumulated pagination for [ScheduleSessionsQuery] so items across
/// pages are merged and re-grouped by date without duplicate date headers.
class ScheduleSessionsFeedNotifier
    extends AsyncNotifier<ScheduleSessionsFeedState> {
  ScheduleSessionsFeedNotifier(this.arg);

  final ScheduleSessionsQuery arg;

  @override
  Future<ScheduleSessionsFeedState> build() async {
    final result = await ref
        .watch(dashboardRepositoryProvider)
        .fetchScheduleSessions(
          status: arg.status,
          search: arg.search,
          from: arg.from,
          to: arg.to,
          page: 1,
          perPage: arg.perPage,
        );

    return switch (result) {
      Success<ScheduleSessionPage>(:final value) => ScheduleSessionsFeedState(
        items: value.items,
        counts: value.counts,
        currentPage: value.page,
        totalPages: value.totalPages,
        total: value.total,
      ),
      Err<ScheduleSessionPage>(:final failure) => throw failure,
    };
  }

  /// Appends the next page of schedule sessions and deduplicates by item key.
  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );

    final nextPage = current.currentPage + 1;
    final result = await ref
        .read(dashboardRepositoryProvider)
        .fetchScheduleSessions(
          status: arg.status,
          search: arg.search,
          from: arg.from,
          to: arg.to,
          page: nextPage,
          perPage: arg.perPage,
        );

    if (!ref.mounted) return;

    switch (result) {
      case Success<ScheduleSessionPage>(:final value):
        final existingKeys = current.items.map((item) => item.key).toSet();
        final merged = <ScheduleSessionItem>[
          ...current.items,
          for (final item in value.items)
            if (existingKeys.add(item.key)) item,
        ];
        state = AsyncData(
          ScheduleSessionsFeedState(
            items: merged,
            counts: value.counts,
            currentPage: value.page,
            totalPages: value.totalPages,
            total: value.total,
          ),
        );
      case Err<ScheduleSessionPage>(:final failure):
        state = AsyncData(
          current.copyWith(isLoadingMore: false, loadMoreError: failure),
        );
    }
  }
}

/// Paginated feed provider for `GET /api/v1/schedule-sessions`.
final scheduleSessionsFeedProvider =
    AsyncNotifierProvider.family<
      ScheduleSessionsFeedNotifier,
      ScheduleSessionsFeedState,
      ScheduleSessionsQuery
    >(ScheduleSessionsFeedNotifier.new, retry: (_, _) => null);

/// Provides [MonitoringPhotoService] for camera/gallery capture, watermarking,
/// compression, and local draft storage.
final monitoringPhotoServiceProvider = Provider<MonitoringPhotoService>((ref) {
  return MonitoringPhotoServiceImpl();
});
