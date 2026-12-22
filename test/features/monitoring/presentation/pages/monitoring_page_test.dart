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
  _FakeDashboardRepository(this.onFetchSchedules);

  final Future<Result<List<StationTask>>> Function(DateTime from, DateTime to)
  onFetchSchedules;
  final List<ScheduleDateRange> requestedRanges = [];

  @override
  Future<DashboardOverview> fetchOverview() {
    throw UnimplementedError();
  }

  @override
  Future<Result<List<StationTask>>> fetchSchedules({
    required DateTime from,
    required DateTime to,
  }) {
    requestedRanges.add(ScheduleDateRange(from: from, to: to));
    return onFetchSchedules(from, to);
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
    final now = DateTime.now();
    final effectiveFrom = from ?? DateTime(now.year, now.month, now.day);
    final effectiveTo = to ?? effectiveFrom;
    requestedRanges.add(
      ScheduleDateRange(from: effectiveFrom, to: effectiveTo),
    );
    final result = await onFetchSchedules(effectiveFrom, effectiveTo);
    return switch (result) {
      Success<List<StationTask>>(:final value) => Success(
        ScheduleSessionPage(
          items: value
              .map(
                (task) => ScheduleSessionItem(
                  key: '${task.scheduleId ?? ''}:${task.id}',
                  scheduleId: task.scheduleId ?? '',
                  scheduleDate: task.scheduledDate,
                  vendorOrganization: 'VGreen',
                  areaName: 'Area',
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
    ),
  ];

  Widget buildSubject() {
    return ProviderScope(
      child: MaterialApp(
        home: MonitoringPage(
          stations: testStations,
          initialMonth: DateTime(2026, 12),
        ),
      ),
    );
  }

  testWidgets(
    'MonitoringPage renders full-screen without bottom navbar and groups tasks by date',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byType(DashboardFloatingNavbar), findsNothing);
      expect(find.text('Jadwal Monitoring'), findsOneWidget);
      expect(find.text('Desember 2026'), findsOneWidget);
      expect(find.text('3 Titik'), findsOneWidget);
      expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
      expect(find.text('VGreen Hub Senopati'), findsOneWidget);
      expect(find.text('SPKLU SCBD Lot 14'), findsOneWidget);
      expect(find.text('Swap Station Tebet'), findsNothing);
    },
  );

  testWidgets('MonitoringPage filters by status, search, and switches months', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.widgetWithText(GChip, 'Revisi'));
    await tester.pumpAndSettle();
    expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
    expect(find.text('VGreen Hub Senopati'), findsNothing);

    await tester.tap(find.widgetWithText(GChip, 'Revisi'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Tidak Ada');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada jadwal monitoring'), findsOneWidget);
    expect(find.text('Reset Filter'), findsOneWidget);

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.text('SPKLU Kemang Raya'), findsOneWidget);

    await tester.tap(find.byTooltip('Bulan berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('Januari 2027'), findsOneWidget);
    expect(find.text('1 Titik'), findsNWidgets(2));
    expect(find.text('Swap Station Tebet'), findsOneWidget);
  });

  testWidgets(
    'MonitoringPage opens date range filter sheet and applies preset range',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byTooltip('Filter rentang tanggal'));
      await tester.pumpAndSettle();

      expect(find.text('Filter Rentang Tanggal'), findsOneWidget);
      expect(find.text('Hari Ini'), findsOneWidget);
      expect(find.text('7 Hari ke Depan'), findsOneWidget);

      await tester.tap(find.text('Hari Ini'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Hapus filter tanggal'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Hapus filter tanggal'));
      await tester.pumpAndSettle();

      expect(find.text('Desember 2026'), findsOneWidget);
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
    'MonitoringPage fetches schedules for each month and preset range',
    (WidgetTester tester) async {
      final repo = _FakeDashboardRepository((from, to) async {
        final items = testStations
            .where((task) {
              final d = DateTime(
                task.scheduledDate.year,
                task.scheduledDate.month,
                task.scheduledDate.day,
              );
              return !d.isBefore(from) && !d.isAfter(to);
            })
            .toList(growable: false);
        return Success<List<StationTask>>(items);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [dashboardRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            home: MonitoringPage(initialMonth: DateTime(2026, 12)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        repo.requestedRanges,
        equals([
          ScheduleDateRange(
            from: DateTime(2026, 12, 1),
            to: DateTime(2026, 12, 31),
          ),
        ]),
      );
      expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
      expect(find.text('Swap Station Tebet'), findsNothing);

      await tester.tap(find.byTooltip('Bulan berikutnya'));
      await tester.pumpAndSettle();

      expect(
        repo.requestedRanges.last,
        equals(
          ScheduleDateRange(
            from: DateTime(2027, 1, 1),
            to: DateTime(2027, 1, 31),
          ),
        ),
      );
      expect(find.text('Swap Station Tebet'), findsOneWidget);
      expect(find.text('SPKLU Kemang Raya'), findsNothing);

      await tester.tap(find.byTooltip('Filter rentang tanggal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 Hari ke Depan'));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      expect(
        repo.requestedRanges.last,
        equals(
          ScheduleDateRange(
            from: today,
            to: today.add(const Duration(days: 6)),
          ),
        ),
      );
    },
  );

  testWidgets(
    'MonitoringPage keeps filter header on error and retries active range',
    (WidgetTester tester) async {
      var attempt = 0;
      final repo = _FakeDashboardRepository((from, to) async {
        attempt++;
        if (attempt == 1) {
          return const Err<List<StationTask>>(
            NetworkFailure(message: 'Gagal memuat jadwal'),
          );
        }
        return Success<List<StationTask>>(
          testStations.where((t) => t.scheduledDate.month == 12).toList(),
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [dashboardRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            home: MonitoringPage(initialMonth: DateTime(2026, 12)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Desember 2026'), findsOneWidget);
      expect(find.byTooltip('Filter rentang tanggal'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(attempt, 2);
      expect(find.text('SPKLU Kemang Raya'), findsOneWidget);
    },
  );
}
