import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/monitoring/data/datasources/monitoring_mock_datasource.dart';
import 'package:vgreen_mobile/features/monitoring/data/services/monitoring_photo_service.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';
import 'package:vgreen_mobile/features/monitoring/domain/repositories/monitoring_repository.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_detail_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';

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

  @override
  Future<({double latitude, double longitude})?>
  tryGetCurrentCoordinates() async => null;
}

class _FakeMonitoringRepository implements MonitoringRepository {
  _FakeMonitoringRepository({this.onBootstrap, this.onSubmit, this.onResubmit});

  final Future<Result<MonitoringFormBootstrap>> Function(
    String stationId,
    String? reportId,
  )?
  onBootstrap;
  final Future<Result<SubmittedInspection>> Function(
    InspectionSubmitParams params,
  )?
  onSubmit;
  final Future<Result<SubmittedInspection>> Function(
    String reportId,
    InspectionSubmitParams params,
  )?
  onResubmit;

  @override
  Future<Result<StationDetailInfo>> fetchStationDetail(String stationId) {
    return Future.value(
      Success(
        StationDetailInfo(
          id: stationId,
          code: 'ST-01',
          name: 'Stasiun Test',
          statusId: 'OPERATIONAL',
          statusName: 'Go Live',
          machines: createSampleStationMachines(),
        ),
      ),
    );
  }

  @override
  Future<Result<MonitoringFormBootstrap>> fetchFormBootstrap(
    String stationId, {
    String? reportId,
  }) {
    if (onBootstrap != null) return onBootstrap!(stationId, reportId);
    return Future.value(
      Success(
        MonitoringFormBootstrap(
          machines: createSampleStationMachines(),
          slots: createDefaultPhotoSlots(),
        ),
      ),
    );
  }

  @override
  Future<Result<SubmittedInspection>> submitInspection(
    InspectionSubmitParams params,
  ) {
    if (onSubmit != null) return onSubmit!(params);
    return Future.value(
      Success(SubmittedInspection(id: 'rep-test', stationId: params.stationId)),
    );
  }

  @override
  Future<Result<SubmittedInspection>> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  }) {
    if (onResubmit != null) return onResubmit!(reportId, params);
    return Future.value(
      Success(SubmittedInspection(id: reportId, stationId: params.stationId)),
    );
  }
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
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.needsSurvey),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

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
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
      await tester.pumpAndSettle();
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
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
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
      await tester.pumpAndSettle();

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
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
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
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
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
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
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
      await tester.ensureVisible(find.text('Akses Masuk Kendaraan'));
      await tester.pumpAndSettle();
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

  testWidgets(
    'MonitoringDetailPage renders per-machine condition form and updates rated count',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.needsSurvey),
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.text('2. KONDISI UMUM LOKASI'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('2. KONDISI UMUM LOKASI'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('3. KONDISI PER MESIN'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('0/2 mesin'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('DC Fast Charger 01'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final firstChip = find.widgetWithText(GChip, 'Cukup').first;
      await tester.scrollUntilVisible(
        firstChip,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(firstChip);
      await tester.pumpAndSettle();
      await tester.tap(firstChip);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('1/2 mesin'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1/2 mesin'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('AC Wallbox 02'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('AC Wallbox 02'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);

      final secondChip = find.widgetWithText(GChip, 'Rusak Berat').last;
      await tester.scrollUntilVisible(
        secondChip,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(secondChip);
      await tester.pumpAndSettle();
      await tester.tap(secondChip);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('2/2 mesin'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('2/2 mesin'), findsOneWidget);
    },
  );

  testWidgets(
    'MonitoringDetailPage handles empty machine list and read-only machine view',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.needsSurvey),
              machines: const <StationMachine>[],
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.text(
          'Belum ada mesin terdaftar di stasiun ini. Penilaian kondisi per mesin dapat dilewati.',
        ),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text(
          'Belum ada mesin terdaftar di stasiun ini. Penilaian kondisi per mesin dapat dilewati.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('/0 mesin'), findsNothing);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              key: const ValueKey('approved-machines'),
              station: makeTask(StationSurveyStatus.approved),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('2/2 mesin'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('2/2 mesin'), findsOneWidget);
    },
  );

  testWidgets(
    'MonitoringDetailPage per-machine cards fit cleanly at 320px width',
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
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.needsSurvey),
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.text('AC Wallbox 02'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'MonitoringDetailPage shows loading state until bootstrap finishes and retries on error',
    (WidgetTester tester) async {
      final completer = Completer<Result<MonitoringFormBootstrap>>();
      var attempts = 0;
      final repo = _FakeMonitoringRepository(
        onBootstrap: (_, _) {
          attempts++;
          if (attempts == 1) return completer.future;
          return Future.value(
            Success(
              MonitoringFormBootstrap(
                machines: const [
                  StationMachine(
                    id: 'm-live-1',
                    name: 'Live Charger 01',
                    slotOrGunCount: 2,
                    status: 'OPERATIONAL',
                  ),
                ],
                slots: const [
                  MonitoringPhotoSlot(
                    id: 'LAHAN_DEPAN',
                    category: PhotoCategory.lahan,
                    title: 'Lahan Depan Live',
                    angleLabel: 'Sudut: Depan',
                  ),
                ],
              ),
            ),
          );
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              station: makeTask(StationSurveyStatus.needsSurvey),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('1. TAHAPAN SESI LAPANGAN'), findsNothing);

      completer.complete(
        const Err(NetworkFailure(message: 'Jaringan tidak tersedia')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gagal memuat form monitoring'), findsOneWidget);
      expect(find.text('Jaringan tidak tersedia'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text('1. TAHAPAN SESI LAPANGAN'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Live Charger 01'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Live Charger 01'), findsOneWidget);
    },
  );

  testWidgets(
    'MonitoringDetailPage submits inspection payload with clientRef and dynamic slots',
    (WidgetTester tester) async {
      InspectionSubmitParams? captured;
      final repo = _FakeMonitoringRepository(
        onBootstrap: (_, _) async => Success(
          MonitoringFormBootstrap(
            machines: const [
              StationMachine(
                id: 'm-99',
                name: 'DC Charger 99',
                slotOrGunCount: 2,
                status: 'OPERATIONAL',
              ),
            ],
            slots: const [
              MonitoringPhotoSlot(
                id: 'LAHAN_DEPAN',
                category: PhotoCategory.lahan,
                title: 'Lahan Depan',
                angleLabel: 'Sudut: Depan',
              ),
            ],
          ),
        ),
        onSubmit: (params) async {
          captured = params;
          return Success(
            SubmittedInspection(
              id: 'rep-99',
              stationId: params.stationId,
              scheduleId: params.scheduleId,
              clientRef: params.clientRef,
            ),
          );
        },
      );

      final task = StationTask(
        id: 'st-99',
        code: 'ST-99',
        name: 'SPKLU Integration',
        address: 'Jl. Test',
        vehicleType: StationVehicleType.car,
        status: StationSurveyStatus.needsSurvey,
        hasPhotoDocumentation: false,
        scheduledDate: DateTime(2026, 12, 19),
        scheduleId: 'sch-99',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MonitoringDetailPage(station: task),
                        ),
                      );
                    },
                    child: const Text('Open Form'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('DC Charger 99'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final chip = find.widgetWithText(GChip, 'Cukup').first;
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Lahan Depan'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Lahan Depan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lahan Depan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ambil Foto Kamera'));
      await tester.pumpAndSettle();

      expect(find.text('Kirim Hasil Monitoring (1/1)'), findsOneWidget);
      await tester.tap(find.text('Kirim Hasil Monitoring (1/1)'));
      await tester.pumpAndSettle();

      expect(captured, isNotNull);
      expect(captured!.stationId, 'st-99');
      expect(captured!.scheduleId, 'sch-99');
      expect(captured!.clientRef, isNotEmpty);
      expect(captured!.machineEntries.single.machine.id, 'm-99');
      expect(captured!.machineEntries.single.condition, PhysicalCondition.fair);
      expect(captured!.photoSlots.single.id, 'LAHAN_DEPAN');
      expect(
        find.text('Laporan monitoring ST-99 berhasil dikirim.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'MonitoringDetailPage prefills revision from GET /inspections/{id} and calls resubmit',
    (WidgetTester tester) async {
      String? resubmittedReportId;
      InspectionSubmitParams? capturedParams;
      String? fetchedReportId;

      final repo = _FakeMonitoringRepository(
        onBootstrap: (_, reportId) async {
          fetchedReportId = reportId;
          return Success(
            MonitoringFormBootstrap(
              machines: const [
                StationMachine(
                  id: 'm-1',
                  name: 'Old Charger 01',
                  slotOrGunCount: 2,
                  status: 'OPERATIONAL',
                ),
                StationMachine(
                  id: 'm-2',
                  name: 'New Charger 02',
                  slotOrGunCount: 1,
                  status: 'OFFLINE',
                ),
              ],
              slots: const [
                MonitoringPhotoSlot(
                  id: 'LAHAN_DEPAN',
                  category: PhotoCategory.lahan,
                  title: 'Lahan Depan',
                  angleLabel: 'Sudut: Depan',
                ),
              ],
              existingReport: const InspectionDetail(
                id: 'rep-rev-1',
                stage: MonitoringFieldStage.commissioning,
                overallCondition: PhysicalCondition.fair,
                notes: 'Catatan awal',
                rejectionReason: 'Nilai mesin baru lalu kirim ulang',
                machineConditions: [
                  SavedMachineCondition(
                    machineId: 'm-1',
                    condition: PhysicalCondition.prime,
                    notes: 'Bagus',
                  ),
                ],
                photos: [
                  SavedInspectionPhoto(
                    slotId: 'LAHAN_DEPAN',
                    photoUrl: 'https://dev.youseemobileled.com/storage/1.jpg',
                  ),
                ],
              ),
            ),
          );
        },
        onResubmit: (reportId, params) async {
          resubmittedReportId = reportId;
          capturedParams = params;
          return Success(
            SubmittedInspection(id: reportId, stationId: params.stationId),
          );
        },
      );

      final task = StationTask(
        id: 'st-rev',
        code: 'ST-REV',
        name: 'SPKLU Revisi',
        address: 'Jl. Revisi',
        vehicleType: StationVehicleType.car,
        status: StationSurveyStatus.needsRevision,
        hasPhotoDocumentation: true,
        scheduledDate: DateTime(2026, 12, 19),
        reportId: 'rep-rev-1',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MonitoringDetailPage(station: task),
                        ),
                      );
                    },
                    child: const Text('Open Revision'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Revision'));
      await tester.pumpAndSettle();

      expect(fetchedReportId, 'rep-rev-1');
      expect(find.text('Nilai mesin baru lalu kirim ulang'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Catatan awal'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Catatan awal'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('1/2 mesin'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1/2 mesin'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('New Charger 02'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final newMachineChip = find.widgetWithText(GChip, 'Cukup').last;
      await tester.ensureVisible(newMachineChip);
      await tester.pumpAndSettle();
      await tester.tap(newMachineChip);
      await tester.pumpAndSettle();

      expect(find.text('Kirim Ulang Revisi (1/1)'), findsOneWidget);
      await tester.tap(find.text('Kirim Ulang Revisi (1/1)'));
      await tester.pumpAndSettle();

      expect(resubmittedReportId, 'rep-rev-1');
      expect(capturedParams, isNotNull);
      expect(capturedParams!.stage, MonitoringFieldStage.commissioning);
      expect(capturedParams!.machineEntries.length, 2);
      expect(
        capturedParams!.machineEntries.last.condition,
        PhysicalCondition.fair,
      );
      expect(
        find.text('Revisi laporan monitoring ST-REV berhasil dikirim ulang.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'MonitoringDetailPage shows Buka Rute only when valid coordinates exist',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final withCoords = StationTask(
        id: 'st-map',
        code: 'VG-BDG-00001',
        name: 'Stasiun Bandung 1',
        address: 'Jl. Braga No. 10',
        vehicleType: StationVehicleType.hybrid,
        status: StationSurveyStatus.needsSurvey,
        hasPhotoDocumentation: false,
        scheduledDate: DateTime(2026, 12, 19),
        latitude: -6.9175,
        longitude: 107.6191,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              key: const ValueKey('with-coords'),
              station: withCoords,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buka Rute'), findsOneWidget);
      expect(find.text('Detail Stasiun'), findsOneWidget);
      expect(find.text('-6.91750, 107.61910'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Detail Stasiun'));
      await tester.pumpAndSettle();
      expect(find.text('Lokasi Stasiun'), findsOneWidget);
      expect(find.text('Spesifikasi Teknis'), findsOneWidget);
      Navigator.of(tester.element(find.text('Lokasi Stasiun'))).pop();
      await tester.pumpAndSettle();

      final withoutCoords = StationTask(
        id: 'st-nomap',
        code: 'VG-BDG-00002',
        name: 'Stasiun Tanpa Koordinat',
        address: 'Jl. Merdeka',
        vehicleType: StationVehicleType.car,
        status: StationSurveyStatus.needsSurvey,
        hasPhotoDocumentation: false,
        scheduledDate: DateTime(2026, 12, 19),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            monitoringPhotoServiceProvider.overrideWithValue(
              _FakeMonitoringPhotoService(),
            ),
            monitoringRemoteDataSourceProvider.overrideWithValue(
              const MonitoringMockDataSourceImpl(),
            ),
          ],
          child: MaterialApp(
            home: MonitoringDetailPage(
              key: const ValueKey('without-coords'),
              station: withoutCoords,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buka Rute'), findsNothing);
    },
  );
}
