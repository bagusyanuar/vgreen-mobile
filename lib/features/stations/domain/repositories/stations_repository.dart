import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';

/// Contract for fetching assigned EV charging stations and status summaries.
abstract interface class StationsRepository {
  Future<Result<AssignmentsResult>> fetchAssignments({
    String? search,
    StationStatus? status,
    int page = 1,
    int perPage = 20,
  });
}
