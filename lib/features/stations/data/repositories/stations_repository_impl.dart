import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_remote_datasource.dart';
import 'package:vgreen_mobile/features/stations/data/mappers/assignment_mapper.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';
import 'package:vgreen_mobile/features/stations/domain/repositories/stations_repository.dart';

/// Concrete [StationsRepository] backed by [StationsRemoteDataSource].
class StationsRepositoryImpl implements StationsRepository {
  const StationsRepositoryImpl(this._remoteDataSource);

  final StationsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<AssignmentsResult>> fetchAssignments({
    String? search,
    StationStatus? status,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final pageModel = await _remoteDataSource.fetchAssignments(
        search: search,
        status: status?.toApiValue(),
        page: page,
        perPage: perPage,
      );
      return Success(pageModel.toEntity());
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }
}
