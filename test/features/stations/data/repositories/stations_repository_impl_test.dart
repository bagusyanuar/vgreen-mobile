import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_remote_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';
import 'package:vgreen_mobile/features/stations/data/repositories/stations_repository_impl.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';

class _ThrowingStationsDataSource implements StationsRemoteDataSource {
  @override
  Future<AssignmentsPageModel> fetchAssignments({
    String? search,
    String? status,
    int page = 1,
    int perPage = 20,
  }) {
    throw const ApiException(
      statusCode: 401,
      code: 'unauthenticated',
      message: 'Token tidak valid',
    );
  }
}

void main() {
  test(
    'StationsRepositoryImpl returns mapped AssignmentsResult on success',
    () async {
      final repository = StationsRepositoryImpl(
        const StationsMockDataSourceImpl(),
      );

      final result = await repository.fetchAssignments(
        status: StationStatus.live,
        perPage: 10,
      );

      expect(result.isSuccess, isTrue);
      final data = (result as Success<AssignmentsResult>).value;
      expect(
        data.stations.every((s) => s.status == StationStatus.live),
        isTrue,
      );
      expect(data.statusCounts.live, greaterThan(0));
      expect(data.statusCounts.inProgress, greaterThan(0));
    },
  );

  test('StationsRepositoryImpl maps ApiException to typed Failure', () async {
    final repository = StationsRepositoryImpl(_ThrowingStationsDataSource());

    final result = await repository.fetchAssignments();

    expect(result.isFailure, isTrue);
    final failure = (result as Err<AssignmentsResult>).failure;
    expect(failure, isA<UnauthorizedFailure>());
    expect(failure.message, 'Token tidak valid');
  });
}
