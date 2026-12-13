import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/monitoring/data/services/monitoring_photo_service.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_detail_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';

// 1x1 transparent PNG bytes for testing real File thumbnail & preview flow.
final Uint8List _samplePngBytes = Uint8List.fromList([
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

class _FakeMonitoringPhotoService implements MonitoringPhotoService {
  _FakeMonitoringPhotoService({this.tempDir});

  final Directory? tempDir;
  String? deletedPath;

  @override
  Future<CapturedPhotoResult?> captureAndProcess({
    required PhotoCaptureSource source,
    required String draftId,
    required String slotId,
    required String stationCode,
    required String stationName,
    required String slotTitle,
  }) async {
    if (tempDir != null) {
      final file = File('${tempDir!.path}/$slotId.png');
      file.writeAsBytesSync(_samplePngBytes, flush: true);
      return CapturedPhotoResult(
        localPath: file.path,
        takenAtUtc: DateTime.utc(2026, 12, 13, 14, 5),
        fileSizeBytes: 51200,
        latitude: -6.2383,
        longitude: 106.9756,
      );
    }
    return CapturedPhotoResult(
      localPath: 'mock://${source.name}/$slotId.jpg',
      takenAtUtc: DateTime.utc(2026, 12, 13, 14, 5),
      fileSizeBytes: 51200,
    );
  }

  @override
  Future<void> deleteDraftPhoto(String? localPath) async {
    deletedPath = localPath;
    if (localPath != null && !localPath.startsWith('mock://')) {
      final file = File(localPath);
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
  }

  @override
  Future<void> clearDraftDirectory(String draftId) async {}
}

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
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.needsSurvey),
            ),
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
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(
                StationSurveyStatus.needsRevision,
                reviewNote: 'Foto tampak depan buram, mohon ambil ulang',
              ),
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
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.approved),
            ),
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
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(
                StationSurveyStatus.needsRevision,
                reviewNote: 'Perbaiki foto',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'MonitoringDetailPage renders local thumbnail, opens zoom preview, and deletes draft photo',
    (WidgetTester tester) async {
      final tempDir = Directory.systemTemp.createTempSync('vgreen_photo_test_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });
      final fakeService = _FakeMonitoringPhotoService(tempDir: tempDir);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(fakeService),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.needsSurvey),
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.text('Akses Masuk Kendaraan'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Akses Masuk Kendaraan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ambil Foto Kamera'));
      await tester.pumpAndSettle();

      expect(find.text('Kirim Hasil Monitoring (1/7)'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);

      await tester.tap(find.text('Akses Masuk Kendaraan'));
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('Ambil Ulang'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Foto?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Foto?'), findsOneWidget);
      await tester.tap(find.text('Hapus').last);
      await tester.pumpAndSettle();

      expect(find.text('Kirim Hasil Monitoring (0/7)'), findsOneWidget);
      expect(fakeService.deletedPath, isNotNull);
      expect(File(fakeService.deletedPath!).existsSync(), isFalse);
    },
  );
}
