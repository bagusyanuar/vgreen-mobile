import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_page.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';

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
}
