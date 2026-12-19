import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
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

/// Provides [MonitoringPhotoService] for camera/gallery capture, watermarking,
/// compression, and local draft storage.
final monitoringPhotoServiceProvider = Provider<MonitoringPhotoService>((ref) {
  return MonitoringPhotoServiceImpl();
});
