import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';
import 'package:vgreen_mobile/features/monitoring/domain/repositories/monitoring_repository.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/station_detail_bottom_sheet.dart';

class _FakeDetailRepository implements MonitoringRepository {
  _FakeDetailRepository({this.onFetchDetail});

  final Future<Result<StationDetailInfo>> Function(String stationId)?
  onFetchDetail;

  @override
  Future<Result<StationDetailInfo>> fetchStationDetail(String stationId) {
    if (onFetchDetail != null) return onFetchDetail!(stationId);
    return Future.value(
      const Success(
        StationDetailInfo(
          id: 'st-1',
          code: 'VG-BDG-00001',
          name: 'Stasiun Bandung 1',
          statusId: 'OPERATIONAL',
          statusName: 'Go Live',
        ),
      ),
    );
  }

  @override
  Future<Result<MonitoringFormBootstrap>> fetchFormBootstrap(
    String stationId, {
    String? reportId,
  }) => throw UnimplementedError();

  @override
  Future<Result<SubmittedInspection>> submitInspection(
    InspectionSubmitParams params,
  ) => throw UnimplementedError();

  @override
  Future<Result<SubmittedInspection>> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  }) => throw UnimplementedError();
}

void main() {
  testWidgets(
    'StationDetailBottomSheet renders initialDetail cleanly at 320px width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      const detail = StationDetailInfo(
        id: 'st-1',
        code: 'VG-BDG-00001',
        name: 'Stasiun Bandung Braga',
        statusId: 'OPERATIONAL',
        statusName: 'Go Live',
        facilityTypeId: 'COMBINED',
        facilityTypeName: 'Mobil & Motor EV',
        landlordTypeId: 'SWASTA',
        landlordTypeName: 'Swasta',
        powerCapacityKw: 142,
        socketTypes: 'CCS2, Type 2',
        slotCount: 3,
        address: 'Jl. Braga No. 10',
        city: 'Bandung',
        province: 'Jawa Barat',
        postalCode: '40111',
        latitude: -6.9175,
        longitude: 107.6191,
        landlordName: 'Bapak Surya',
        landlordPhone: '08123456789',
        machines: [
          StationMachine(
            id: 'm-1',
            name: 'DC Fast Charger 01',
            brand: 'ABB',
            powerCapacityKw: 120,
            socketTypes: 'CCS2',
            slotOrGunCount: 2,
            status: 'OPERATIONAL',
          ),
        ],
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: StationDetailBottomSheet(
                stationId: 'st-1',
                initialDetail: detail,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('VG-BDG-00001'), findsOneWidget);
      expect(find.text('Stasiun Bandung Braga'), findsOneWidget);
      expect(find.text('Go Live'), findsOneWidget);
      expect(find.text('142 kW'), findsOneWidget);
      expect(find.text('Buka Rute'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Bapak Surya'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Bapak Surya'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('DC Fast Charger 01'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('DC Fast Charger 01'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'StationDetailBottomSheet fetches on demand by stationId and retries on error',
    (WidgetTester tester) async {
      var attempts = 0;
      final repo = _FakeDetailRepository(
        onFetchDetail: (id) async {
          attempts++;
          if (attempts == 1) {
            return const Err(NetworkFailure(message: 'Koneksi gagal'));
          }
          return const Success(
            StationDetailInfo(
              id: 'st-2',
              code: 'VG-JKT-00002',
              name: 'Stasiun Senopati',
              statusId: 'CONSTRUCTION',
              statusName: 'On Progress',
            ),
          );
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [monitoringRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(
            home: Scaffold(body: StationDetailBottomSheet(stationId: 'st-2')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Koneksi gagal'), findsOneWidget);
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text('VG-JKT-00002'), findsOneWidget);
      expect(find.text('Stasiun Senopati'), findsOneWidget);
      expect(find.text('On Progress'), findsOneWidget);
    },
  );
}
