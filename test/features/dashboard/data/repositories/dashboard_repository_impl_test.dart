import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

class _ThrowingDashboardDataSource implements DashboardRemoteDataSource {
  @override
  Future<DashboardOverview> fetchOverview() {
    throw UnimplementedError();
  }

  @override
  Future<List<ScheduleModel>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  }) {
    throw const ApiException(
      statusCode: 422,
      code: 'validation_error',
      message: 'Rentang tanggal tidak valid.',
    );
  }

  @override
  Future<ScheduleSessionsResponseModel> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  test('DashboardRepositoryImpl.fetchSchedules maps ScheduleModels to StationTasks', () async {
    final repository = DashboardRepositoryImpl(
      const DashboardMockDataSourceImpl(delay: Duration.zero),
    );

    final result = await repository.fetchSchedules(
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 31),
    );

    expect(result.isSuccess, isTrue);
    final tasks = (result as Success<List<StationTask>>).value;
    expect(tasks, isNotEmpty);
    expect(tasks.first.scheduleId, isNotNull);
  });

  test(
    'DashboardRepositoryImpl.fetchSchedules maps ApiException to Failure',
    () async {
      final repository = DashboardRepositoryImpl(
        _ThrowingDashboardDataSource(),
      );

      final result = await repository.fetchSchedules(
        from: DateTime(2026, 12, 31),
        to: DateTime(2026, 12, 1),
      );

      expect(result.isFailure, isTrue);
      final failure = (result as Err<List<StationTask>>).failure;
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, 'Rentang tanggal tidak valid.');
    },
  );
}
