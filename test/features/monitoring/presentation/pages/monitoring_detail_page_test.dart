import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_detail_page.dart';

void main() {
  StationTask makeTask(StationSurveyStatus status, {String? reviewNote}) {
    return StationTask(
      id: 'st-01',
      code: 'ST-01',
      name: 'SPKLU Kemang Raya Selatan',
      address: 'Jl. Kemang Raya No. 18, Jakarta Selatan',
      distanceLabel: '1.2 km',
      vehicleType: StationVehicleType.hybrid,
      status: status,
      hasPhotoDocumentation: status != StationSurveyStatus.needsSurvey,
      scheduledDate: DateTime(2026, 12, 9),
      reviewNote: reviewNote,
    );
  }

  testWidgets(
    'MonitoringDetailPage renders editable form, 7-angle photo checklist, and updates photo count',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MonitoringDetailPage(
            station: makeTask(StationSurveyStatus.needsSurvey),
          ),
        ),
      );

      expect(find.byType(DashboardFloatingNavbar), findsNothing);
      expect(find.text('Form Monitoring'), findsOneWidget);
      expect(find.text('Monitoring Awal'), findsOneWidget);
      expect(find.text('Kirim Hasil Monitoring (0/7)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Prima / Baik'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Prima / Baik'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('0/7 foto'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('0/7 foto'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Akses Masuk Kendaraan'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Akses Masuk Kendaraan'), findsOneWidget);

      await tester.tap(find.text('Akses Masuk Kendaraan'));
      await tester.pumpAndSettle();
      expect(find.text('Ambil Foto Kamera'), findsOneWidget);

      await tester.tap(find.text('Ambil Foto Kamera'));
      await tester.pumpAndSettle();

      expect(find.text('Kirim Hasil Monitoring (1/7)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('1/7 foto'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1/7 foto'), findsOneWidget);
    },
  );

  testWidgets(
    'MonitoringDetailPage shows revision banner and resubmit CTA on needsRevision',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MonitoringDetailPage(
            station: makeTask(
              StationSurveyStatus.needsRevision,
              reviewNote: 'Foto tampak depan buram, mohon ambil ulang',
            ),
          ),
        ),
      );

      expect(find.text('Catatan Revisi Admin'), findsOneWidget);
      expect(
        find.text('Foto tampak depan buram, mohon ambil ulang'),
        findsOneWidget,
      );
      expect(find.text('Kirim Ulang Revisi (0/7)'), findsOneWidget);
    },
  );

  testWidgets(
    'MonitoringDetailPage renders read-only view with 7/7 photos on approved',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MonitoringDetailPage(
            station: makeTask(StationSurveyStatus.approved),
          ),
        ),
      );

      expect(find.text('Disetujui Admin'), findsOneWidget);
      expect(find.textContaining('Kirim Hasil Monitoring'), findsNothing);
      expect(find.textContaining('Kirim Ulang Revisi'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('7/7 foto'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('7/7 foto'), findsOneWidget);
    },
  );

  testWidgets(
    'MonitoringDetailPage renders cleanly without overflow on narrow Android screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: MonitoringDetailPage(
            station: makeTask(
              StationSurveyStatus.needsRevision,
              reviewNote: 'Perbaiki foto',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
