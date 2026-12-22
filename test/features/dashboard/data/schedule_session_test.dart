import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';

void main() {
  group('DashboardRepositoryImpl.fetchScheduleSessions', () {
    test('parses ScheduleSession items and meta.counts', () async {
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'code': 'ok',
                  'message': 'OK',
                  'data': [
                    {
                      'key': 'sch-1:st-10',
                      'schedule_id': 'sch-1',
                      'schedule_date': '2026-12-20',
                      'vendor_organization': 'PT VGreen',
                      'area_name': 'Jakarta Selatan',
                      'days_overdue': 2,
                      'station': {
                        'id': 'st-10',
                        'code': 'ST-010',
                        'name': 'SPKLU Senopati',
                        'address': 'Jl. Senopati',
                        'facility_type': {'id': 'EVCS', 'name': 'EVCS'},
                      },
                      'report': {
                        'id': 'rep-55',
                        'approval_status': {
                          'id': 'REVISION_REQUIRED',
                          'name': 'Revisi',
                        },
                        'rejection_reason': 'Foto buram',
                      },
                    },
                  ],
                  'meta': {
                    'current_page': 1,
                    'per_page': 20,
                    'total': 1,
                    'last_page': 1,
                    'counts': {
                      'all': 10,
                      'waiting': 4,
                      'pending_review': 2,
                      'revision_required': 1,
                      'approved': 3,
                    },
                  },
                },
              ),
            );
          },
        ),
      );

      final repository = DashboardRepositoryImpl(
        DashboardRemoteDataSourceImpl(ApiClient(dio)),
      );

      final result = await repository.fetchScheduleSessions(
        status: ScheduleSessionStatus.revisionRequired,
        search: 'Senopati',
        page: 1,
        perPage: 20,
      );

      expect(requests, hasLength(1));
      expect(requests.first.path, '/schedule-sessions');
      expect(requests.first.queryParameters, {
        'status': 'REVISION_REQUIRED',
        'search': 'Senopati',
        'page': 1,
        'per_page': 20,
      });

      final page = switch (result) {
        Success<ScheduleSessionPage>(:final value) => value,
        Err<ScheduleSessionPage>(:final failure) => fail(failure.message),
      };

      expect(page.items, hasLength(1));
      expect(page.items.first.key, 'sch-1:st-10');
      expect(page.items.first.daysOverdue, 2);
      expect(page.items.first.areaName, 'Jakarta Selatan');
      expect(page.items.first.task.reportId, 'rep-55');
      expect(page.items.first.task.status, StationSurveyStatus.needsRevision);
      expect(page.items.first.task.reviewNote, 'Foto buram');

      expect(page.counts.all, 10);
      expect(page.counts.waiting, 4);
      expect(page.counts.pendingReview, 2);
      expect(page.counts.revisionRequired, 1);
      expect(page.counts.approved, 3);
    });
  });

  group('ScheduleSessionsFeedNotifier', () {
    test('appends page 2 items and deduplicates by key', () async {
      final repo = _FakePagedDashboardRepository();
      final container = ProviderContainer(
        overrides: [dashboardRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final query = ScheduleSessionsQuery(perPage: 2);
      final page1 = await container.read(
        scheduleSessionsFeedProvider(query).future,
      );
      expect(page1.items.map((e) => e.key), ['sch-1:st-1', 'sch-1:st-2']);
      expect(page1.hasMore, isTrue);

      await container
          .read(scheduleSessionsFeedProvider(query).notifier)
          .loadMore();

      final page2 = container
          .read(scheduleSessionsFeedProvider(query))
          .asData!
          .value;
      // Duplicate key 'sch-1:st-2' from page 2 is ignored; 'sch-1:st-3' is appended.
      expect(page2.items.map((e) => e.key), [
        'sch-1:st-1',
        'sch-1:st-2',
        'sch-1:st-3',
      ]);
      expect(page2.hasMore, isFalse);
      expect(page2.currentPage, 2);
    });
  });
}

class _FakePagedDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardOverview> fetchOverview() => throw UnimplementedError();

  @override
  Future<Result<List<StationTask>>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  }) => throw UnimplementedError();

  @override
  Future<Result<ScheduleSessionPage>> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  }) async {
    final date = DateTime(2026, 12, 22);
    ScheduleSessionItem buildItem(String stationId) => ScheduleSessionItem(
      key: 'sch-1:$stationId',
      scheduleId: 'sch-1',
      scheduleDate: date,
      vendorOrganization: 'VGreen',
      areaName: 'Jakarta',
      task: StationTask(
        id: stationId,
        code: stationId.toUpperCase(),
        name: 'Station $stationId',
        address: 'Jl. Test',
        vehicleType: StationVehicleType.car,
        status: StationSurveyStatus.needsSurvey,
        hasPhotoDocumentation: false,
        scheduledDate: date,
      ),
    );

    if (page == 1) {
      return Success(
        ScheduleSessionPage(
          items: [buildItem('st-1'), buildItem('st-2')],
          counts: const ScheduleSessionCounts(all: 3, waiting: 3),
          page: 1,
          totalPages: 2,
          total: 3,
        ),
      );
    }

    return Success(
      ScheduleSessionPage(
        items: [buildItem('st-2'), buildItem('st-3')],
        counts: const ScheduleSessionCounts(all: 3, waiting: 3),
        page: 2,
        totalPages: 2,
        total: 3,
      ),
    );
  }
}
