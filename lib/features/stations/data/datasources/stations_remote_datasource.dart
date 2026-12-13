import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';

/// Remote data source contract for station assignment endpoints.
abstract interface class StationsRemoteDataSource {
  Future<AssignmentsPageModel> fetchAssignments({
    String? search,
    String? status,
    int page = 1,
    int perPage = 20,
  });
}

/// HTTP implementation of [StationsRemoteDataSource] backed by [ApiClient].
class StationsRemoteDataSourceImpl implements StationsRemoteDataSource {
  const StationsRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AssignmentsPageModel> fetchAssignments({
    String? search,
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    final queryParams = <String, dynamic>{'page': page, 'per_page': perPage};
    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      queryParams['search'] = trimmedSearch;
    }
    final trimmedStatus = status?.trim();
    if (trimmedStatus != null && trimmedStatus.isNotEmpty) {
      queryParams['status'] = trimmedStatus;
    }

    final response = await _apiClient.get<List<StationSummaryModel>>(
      '/assignments',
      queryParameters: queryParams,
      fromJsonT: (json) {
        if (json is! List) {
          throw const ParseException(
            message: 'Daftar penugasan stasiun tidak valid.',
          );
        }
        return json
            .whereType<Map>()
            .map(
              (item) =>
                  StationSummaryModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    final meta = response.meta;
    final items = response.data ?? const <StationSummaryModel>[];

    return AssignmentsPageModel(
      items: items,
      currentPage: meta?.page ?? page,
      lastPage: meta?.totalPages ?? 1,
      total: meta?.total ?? items.length,
      statusCounts: meta?.statusCounts ?? const <String, int>{},
    );
  }
}
