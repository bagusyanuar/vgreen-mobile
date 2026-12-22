import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/api_response.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_session_model.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Remote payload wrapper combining `GET /api/v1/schedule-sessions` items
/// with pagination and `meta.counts`.
class ScheduleSessionsResponseModel {
  const ScheduleSessionsResponseModel({this.items = const [], this.meta});

  final List<ScheduleSessionModel> items;
  final PaginationMeta? meta;
}

/// Remote data source contract for dashboard overview and schedule data.
abstract interface class DashboardRemoteDataSource {
  Future<DashboardOverview> fetchOverview();

  Future<List<ScheduleModel>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  });

  Future<ScheduleSessionsResponseModel> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  });
}

/// HTTP implementation of [DashboardRemoteDataSource] backed by [ApiClient].
class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<DashboardOverview> fetchOverview() {
    throw UnimplementedError(
      'DashboardOverview is deprecated; use stationStatusSummaryProvider and dashboardSchedulesProvider.',
    );
  }

  @override
  Future<List<ScheduleModel>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  }) async {
    final response = await _apiClient.get<List<ScheduleModel>>(
      '/schedules',
      queryParameters: <String, dynamic>{
        'from': _formatDate(from),
        'to': _formatDate(to),
      },
      fromJsonT: (json) {
        if (json is! List) {
          throw const ParseException(
            message: 'Data jadwal monitoring tidak valid.',
          );
        }
        return json
            .whereType<Map>()
            .map(
              (item) => ScheduleModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    return response.data ?? const <ScheduleModel>[];
  }

  @override
  Future<ScheduleSessionsResponseModel> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  }) async {
    final normalizedSearch = search?.trim();
    final response = await _apiClient.get<List<ScheduleSessionModel>>(
      '/schedule-sessions',
      queryParameters: <String, dynamic>{
        if (status != null) 'status': status.apiValue,
        if (normalizedSearch != null && normalizedSearch.isNotEmpty)
          'search': normalizedSearch,
        if (from != null) 'from': _formatDate(from),
        if (to != null) 'to': _formatDate(to),
        'page': page,
        'per_page': perPage,
      },
      fromJsonT: (json) {
        if (json is! List) {
          throw const ParseException(
            message: 'Data sesi jadwal monitoring tidak valid.',
          );
        }
        return json
            .whereType<Map>()
            .map(
              (item) => ScheduleSessionModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList(growable: false);
      },
    );

    return ScheduleSessionsResponseModel(
      items: response.data ?? const <ScheduleSessionModel>[],
      meta: response.meta,
    );
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
