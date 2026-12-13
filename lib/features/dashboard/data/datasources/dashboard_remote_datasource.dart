import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Remote data source contract for dashboard overview and schedule data.
abstract interface class DashboardRemoteDataSource {
  Future<DashboardOverview> fetchOverview();

  Future<List<ScheduleModel>> fetchSchedules({
    required DateTime from,
    required DateTime to,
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

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
