import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';

class _FakeDashboardRepository implements DashboardRepository {
  _FakeDashboardRepository(this.onFetchSessions);

  final Future<Result<List<StationTask>>> Function(
    ScheduleSessionStatus? status,
    String? search,
  )
  onFetchSessions;
  final List<
    ({
      ScheduleSessionStatus? status,
      String? search,
      DateTime? from,
      DateTime? to,
    })
  >
  recordedQueries = [];

  @override
  Future<DashboardOverview> fetchOverview() {
    throw UnimplementedError();
  }

  @override
  Future<Result<List<StationTask>>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  }) async {
    return const Success([]);
  }

  @override
  Future<Result<ScheduleSessionPage>> fetchScheduleSessions({
    ScheduleSessionStatus? status,
    String? search,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int perPage = 20,
  }) async {
    recordedQueries.add((status: status, search: search, from: from, to: to));
    final result = await onFetchSessions(status, search);
    return switch (result) {
      Success<List<StationTask>>(:final value) => Success(
        ScheduleSessionPage(
          items: value
              .map(
                (task) => ScheduleSessionItem(
                  key: '${task.scheduleId ?? ''}:${task.id}',
                  scheduleId: task.scheduleId ?? '',
                  scheduleDate: task.scheduledDate,
                  startDate: task.startDate,
                  endDate: task.endDate,
                  vendorOrganization: 'VGreen',
                  areaName: task.areaName ?? 'Area',
                  daysOverdue: task.daysOverdue,
                  task: task,
                ),
              )
              .toList(growable: false),
          counts: ScheduleSessionCounts(
            all: value.length,
            waiting: value
                .where((t) => t.status == StationSurveyStatus.needsSurvey)
                .length,
            pendingReview: value
                .where((t) => t.status == StationSurveyStatus.pendingReview)
                .length,
            revisionRequired: value
                .where((t) => t.status == StationSurveyStatus.needsRevision)
                .length,
            approved: value
                .where((t) => t.status == StationSurveyStatus.approved)
                .length,
          ),
          total: value.length,
        ),
      ),
      Err<List<StationTask>>(:final failure) => Err(failure),
    };
  }
}

void main() {
  final testStations = [
    StationTask(
      id: 'm-1',
      code: 'ST-01',
      name: 'SPKLU Kemang Raya',
      address: 'Jl. Kemang Raya No. 18',
      distanceLabel: '1.2 km',
      vehicleType: StationVehicleType.car,
      status: StationSurveyStatus.needsRevision,
      hasPhotoDocumentation: true,
      scheduledDate: DateTime(2026, 12, 9),
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 9),
      reviewNote: 'Foto tampak depan buram, mohon ambil ulang',
    ),
    StationTask(
      id: 'm-2',
      code: 'ST-04',
      name: 'VGreen Hub Senopati',
      address: 'Jl. Senopati No. 42',
      distanceLabel: '1.8 km',
      vehicleType: StationVehicleType.hybrid,
      status: StationSurveyStatus.needsSurvey,
      hasPhotoDocumentation: false,
      scheduledDate: DateTime(2026, 12, 9),
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 9),
      daysOverdue: 3,
    ),
    StationTask(
      id: 'm-3',
      code: 'ST-09',
      name: 'SPKLU SCBD Lot 14',
      address: 'Jl. Jend. Sudirman Kav. 52',
      distanceLabel: '3.1 km',
      vehicleType: StationVehicleType.car,
      status: StationSurveyStatus.pendingReview,
      hasPhotoDocumentation: true,
      scheduledDate: DateTime(2026, 12, 11),
      startDate: DateTime(2026, 12, 5),
      endDate: DateTime(2026, 12, 11),
    ),
    StationTask(
      id: 'm-4',
      code: 'ST-12',
      name: 'Swap Station Tebet',
      address: 'Jl. Tebet Barat Raya No. 22',
      distanceLabel: '3.8 km',
      vehicleType: StationVehicleType.motor,
      status: StationSurveyStatus.approved,
      hasPhotoDocumentation: true,
      scheduledDate: DateTime(2027, 1, 5),
      startDate: DateTime(2027, 1, 1),
      endDate: DateTime(2027, 1, 5),
    ),
  ];

  Widget buildSubject() {
    return ProviderScope(
      child: MaterialApp(home: MonitoringPage(stations: testStations)),
    );
  }

  testWidgets(
    'MonitoringPage renders full-screen queue without bottom navbar or date filters',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byType(DashboardFloatingNavbar), findsNothing);
      expect(find.text('Target Monitoring'), findsOneWidget);
      expect(find.text('4 Titik'), findsOneWidget);
      expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
      expect(find.text('VGreen Hub Senopati'), findsOneWidget);
      expect(find.text('SPKLU SCBD Lot 14'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Swap Station Tebet'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Swap Station Tebet'), findsOneWidget);
      expect(find.text('Terlambat 3 hari'), findsOneWidget);
      expect(find.byTooltip('Filter rentang tanggal'), findsNothing);
    },
  );

  testWidgets(
    'MonitoringPage filters by status and search without date bounds',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.widgetWithText(GChip, 'Revisi'));
      await tester.pumpAndSettle();
      expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
      expect(find.text('VGreen Hub Senopati'), findsNothing);

      await tester.tap(find.widgetWithText(GChip, 'Revisi'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Tidak Ada');
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada target monitoring'), findsOneWidget);
      expect(find.text('Reset Filter'), findsOneWidget);

      await tester.tap(find.text('Reset Filter'));
      await tester.pumpAndSettle();
      expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Swap Station Tebet'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Swap Station Tebet'), findsOneWidget);
    },
  );

  testWidgets(
    'MonitoringPage renders cleanly without overflow on narrow Android screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  group('ScheduleDateRange', () {
    test('normalizes times and supports equality and month helper', () {
      final a = ScheduleDateRange(
        from: DateTime(2026, 12, 1, 23, 59),
        to: DateTime(2026, 12, 31, 14, 30),
      );
      final b = ScheduleDateRange.forMonth(DateTime(2026, 12, 15));

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.dayCount, 31);
      expect(a.exceedsMaxDays, isFalse);
    });

    test('flags ranges longer than 31 inclusive days', () {
      final range = ScheduleDateRange(
        from: DateTime(2026, 12, 1),
        to: DateTime(2027, 1, 1),
      );

      expect(range.dayCount, 32);
      expect(range.exceedsMaxDays, isTrue);
    });
  });

  testWidgets(
    'MonitoringPage queries schedule-sessions without from/to date filters',
    (WidgetTester tester) async {
      final repo = _FakeDashboardRepository((status, search) async {
        final filtered = testStations
            .where((task) {
              if (status == null) return true;
              return switch (status) {
                ScheduleSessionStatus.waiting =>
                  task.status == StationSurveyStatus.needsSurvey,
                ScheduleSessionStatus.pendingReview =>
                  task.status == StationSurveyStatus.pendingReview,
                ScheduleSessionStatus.revisionRequired =>
                  task.status == StationSurveyStatus.needsRevision,
                ScheduleSessionStatus.approved =>
                  task.status == StationSurveyStatus.approved,
              };
            })
            .toList(growable: false);
        return Success<List<StationTask>>(filtered);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [dashboardRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: MonitoringPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.recordedQueries, isNotEmpty);
      expect(repo.recordedQueries.first.from, isNull);
      expect(repo.recordedQueries.first.to, isNull);
      expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Swap Station Tebet'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Swap Station Tebet'), findsOneWidget);

      await tester.tap(find.widgetWithText(GChip, 'Belum dimonitor'));
      await tester.pumpAndSettle();

      expect(repo.recordedQueries.last.status, ScheduleSessionStatus.waiting);
      expect(repo.recordedQueries.last.from, isNull);
      expect(repo.recordedQueries.last.to, isNull);
      expect(find.text('VGreen Hub Senopati'), findsOneWidget);
      expect(find.text('SPKLU Kemang Raya'), findsNothing);
    },
  );

  testWidgets('MonitoringPage shows retry button on error and reloads', (
    WidgetTester tester,
  ) async {
    var attempt = 0;
    final repo = _FakeDashboardRepository((status, search) async {
      attempt++;
      if (attempt == 1) {
        return const Err<List<StationTask>>(
          NetworkFailure(message: 'Gagal memuat target'),
        );
      }
      return Success<List<StationTask>>(testStations);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dashboardRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: MonitoringPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Target Monitoring'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(attempt, 2);
    expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
  });
}
