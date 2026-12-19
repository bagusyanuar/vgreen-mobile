import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/monitoring/data/datasources/monitoring_remote_datasource.dart';
import 'package:vgreen_mobile/features/monitoring/data/mappers/monitoring_mapper.dart';
import 'package:vgreen_mobile/features/monitoring/data/models/monitoring_models.dart';
import 'package:vgreen_mobile/features/monitoring/data/repositories/monitoring_repository_impl.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';

class _FakeMonitoringRemoteDataSource implements MonitoringRemoteDataSource {
  _FakeMonitoringRemoteDataSource({
    this.onFetchStation,
    this.onFetchSlots,
    this.onFetchDetail,
    this.onSubmit,
    this.onResubmit,
  });

  final Future<StationDetailModel> Function(String stationId)? onFetchStation;
  final Future<List<ChecklistSlotModel>> Function()? onFetchSlots;
  final Future<InspectionDetailModel> Function(String reportId)? onFetchDetail;
  final Future<InspectionSummaryModel> Function(InspectionSubmitParams params)?
  onSubmit;
  final Future<InspectionSummaryModel> Function(
    String reportId,
    InspectionSubmitParams params,
  )?
  onResubmit;

  @override
  Future<StationDetailModel> fetchStationDetail(String stationId) async {
    if (onFetchStation != null) return onFetchStation!(stationId);
    return StationDetailModel(id: stationId);
  }

  @override
  Future<List<ChecklistSlotModel>> fetchChecklistSlots() async {
    if (onFetchSlots != null) return onFetchSlots!();
    return const [];
  }

  @override
  Future<InspectionDetailModel> fetchInspectionDetail(String reportId) async {
    if (onFetchDetail != null) return onFetchDetail!(reportId);
    return InspectionDetailModel(id: reportId);
  }

  @override
  Future<InspectionSummaryModel> submitInspection(
    InspectionSubmitParams params,
  ) async {
    if (onSubmit != null) return onSubmit!(params);
    return InspectionSummaryModel(id: 'rep-1', stationId: params.stationId);
  }

  @override
  Future<InspectionSummaryModel> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  }) async {
    if (onResubmit != null) return onResubmit!(reportId, params);
    return InspectionSummaryModel(id: reportId, stationId: params.stationId);
  }
}

void main() {
  group('Monitoring DTOs & ACL mappers', () {
    test('StationDetailModel parses machines and omits PII fields', () {
      final model = StationDetailModel.fromJson({
        'id': 'st-1',
        'code': 'VG-BKS-00001',
        'name': 'Stasiun Bekasi 1',
        'status': {'id': 'OPERATIONAL', 'name': 'Go Live'},
        'facility_type': {'id': 'COMBINED', 'name': 'Mobil & Motor EV'},
        'landlord_type': {'id': 'SWASTA', 'name': 'Swasta'},
        'power_capacity_kw': 142,
        'socket_types': 'CCS2, Type 2',
        'slot_count': 3,
        'address': 'Jl. Ahmad Yani No. 10',
        'province': 'Jawa Barat',
        'city': 'Bekasi',
        'postal_code': '17141',
        'coordinates': {'latitude': -6.2383, 'longitude': 106.9756},
        'landlord_name': 'Private Owner',
        'landlord_phone': '08123456789',
        'machines': [
          {
            'id': 'm-1',
            'name': 'DC Fast Charger 01',
            'brand': 'ABB',
            'model_series': 'Terra 124',
            'serial_number': 'SN-001',
            'power_capacity_kw': 120,
            'socket_types': 'CCS2',
            'slot_or_gun_count': 2,
            'status': 'OFFLINE',
          },
        ],
      });

      expect(model.id, 'st-1');
      expect(model.machines, hasLength(1));
      final detail = model.toEntity();
      expect(detail.statusName, 'Go Live');
      expect(detail.facilityTypeName, 'Mobil & Motor EV');
      expect(detail.landlordTypeName, 'Swasta');
      expect(detail.powerCapacityKw, 142);
      expect(detail.regionSummary, 'Bekasi, Jawa Barat, 17141');
      expect(detail.latitude, -6.2383);
      expect(detail.landlordName, 'Private Owner');
      final entity = model.machines.first.toEntity();
      expect(entity.id, 'm-1');
      expect(entity.powerCapacityKw, 120);
      expect(entity.slotOrGunCount, 2);
      expect(entity.status, 'OFFLINE');
    });

    test('ChecklistSlotModel maps category and uppercase ID', () {
      final lahan = const ChecklistSlotModel(
        id: 'lahan_depan',
        category: 'LAHAN',
        label: 'Lahan Depan',
        description: null,
        isRequired: true,
      ).toPhotoSlot();
      final mesin = const ChecklistSlotModel(
        id: 'MESIN_DEPAN',
        category: 'MESIN',
        label: 'Mesin Depan',
        description: 'Tampak depan unit',
      ).toPhotoSlot();
      final panel = const ChecklistSlotModel(
        id: 'PANEL_BELAKANG',
        category: 'PANEL_TIANG',
        label: 'Panel Belakang',
      ).toPhotoSlot();

      expect(lahan.id, 'LAHAN_DEPAN');
      expect(lahan.category, PhotoCategory.lahan);
      expect(lahan.angleLabel, 'Sudut: Lahan Depan');
      expect(mesin.category, PhotoCategory.mesin);
      expect(mesin.angleLabel, 'Tampak depan unit');
      expect(panel.category, PhotoCategory.panelTiang);
    });

    test('Stage and Condition enums map to backend API strings', () {
      expect(MonitoringFieldStage.initialMonitoring.apiValue, 'INITIAL_SURVEY');
      expect(
        MonitoringFieldStage.construction.apiValue,
        'CONSTRUCTION_PROGRESS',
      );
      expect(MonitoringFieldStage.commissioning.apiValue, 'COMMISSIONING');
      expect(MonitoringFieldStage.periodicRoutine.apiValue, 'ROUTINE_PERIODIC');

      expect(PhysicalCondition.prime.apiValue, 'BAIK');
      expect(PhysicalCondition.fair.apiValue, 'CUKUP');
      expect(PhysicalCondition.minorDamage.apiValue, 'RUSAK_RINGAN');
      expect(PhysicalCondition.majorDamage.apiValue, 'RUSAK_BERAT');
    });
  });

  group('MonitoringRepositoryImpl', () {
    test('fetchFormBootstrap merges machines and slots cleanly', () async {
      final repo = MonitoringRepositoryImpl(
        _FakeMonitoringRemoteDataSource(
          onFetchStation: (id) async => StationDetailModel(
            id: id,
            machines: const [
              StationMachineModel(id: 'm-1', name: 'Unit 1', status: 'OFFLINE'),
              StationMachineModel(id: '  ', name: 'Ignored'),
            ],
          ),
          onFetchSlots: () async => const [
            ChecklistSlotModel(
              id: 'LAHAN_DEPAN',
              category: 'LAHAN',
              label: 'Lahan Depan',
            ),
            ChecklistSlotModel(id: '', category: 'LAHAN', label: 'Ignored'),
          ],
        ),
      );

      final result = await repo.fetchFormBootstrap('st-1');
      expect(result, isA<Success<MonitoringFormBootstrap>>());
      final data = (result as Success<MonitoringFormBootstrap>).value;
      expect(data.machines.map((m) => m.id), ['m-1']);
      expect(data.slots.map((s) => s.id), ['LAHAN_DEPAN']);
    });

    test('fetchFormBootstrap maps exceptions to typed Failure', () async {
      final repo = MonitoringRepositoryImpl(
        _FakeMonitoringRemoteDataSource(
          onFetchStation: (_) async =>
              throw const ApiException(statusCode: 403, message: 'Ditolak'),
        ),
      );

      final result = await repo.fetchFormBootstrap('st-1');
      expect(result, isA<Err<MonitoringFormBootstrap>>());
      expect((result as Err).failure, isA<ForbiddenFailure>());
    });

    test(
      'submitInspection returns SubmittedInspection with idempotency flag',
      () async {
        final repo = MonitoringRepositoryImpl(
          _FakeMonitoringRemoteDataSource(
            onSubmit: (params) async => InspectionSummaryModel.fromJson({
              'id': 'rep-99',
              'station_id': params.stationId,
              'schedule_id': params.scheduleId,
              'client_ref': params.clientRef,
              'approval_status': {'id': 'PENDING_REVIEW', 'name': 'Menunggu'},
            }, alreadySubmitted: true),
          ),
        );

        final result = await repo.submitInspection(
          const InspectionSubmitParams(
            stationId: 'st-1',
            clientRef: 'uuid-1',
            scheduleId: 'sch-1',
            stage: MonitoringFieldStage.periodicRoutine,
            overallCondition: PhysicalCondition.fair,
            machineEntries: [],
            photoSlots: [],
          ),
        );

        expect(result, isA<Success<SubmittedInspection>>());
        final submitted = (result as Success<SubmittedInspection>).value;
        expect(submitted.id, 'rep-99');
        expect(submitted.alreadySubmitted, isTrue);
        expect(submitted.approvalStatusCode, 'PENDING_REVIEW');
      },
    );

    test('fetchFormBootstrap loads existing inspection detail when reportId is set', () async {
      final repo = MonitoringRepositoryImpl(
        _FakeMonitoringRemoteDataSource(
          onFetchStation: (id) async => StationDetailModel(
            id: id,
            machines: const [StationMachineModel(id: 'm-1', name: 'Unit 1')],
          ),
          onFetchSlots: () async => const [
            ChecklistSlotModel(
              id: 'LAHAN_DEPAN',
              category: 'LAHAN',
              label: 'Lahan Depan',
            ),
          ],
          onFetchDetail: (reportId) async => InspectionDetailModel.fromJson({
            'id': reportId,
            'schedule_id': 'sch-1',
            'stage': 'COMMISSIONING',
            'overall_condition': 'RUSAK_RINGAN',
            'notes': 'Perlu pengecatan ulang',
            'rejection_reason': 'Foto lahan kurang jelas',
            'reviewed_by': 'Admin SSI',
            'submitted_by': {'id': 'u-1', 'name': 'Budi'},
            'machine_conditions': [
              {
                'machine_id': 'm-1',
                'condition': 'CUKUP',
                'notes': 'Kabel agak kendor',
              },
            ],
            'photos': [
              {
                'slot_id': 'lahan_depan',
                'slot_label': 'Lahan Depan',
                'photo_url': '/storage/inspections/1.jpg',
                'gps_tag': {'latitude': -6.2, 'longitude': 106.8},
                'taken_at': '2026-12-18T08:00:00+00:00',
              },
            ],
          }),
        ),
      );

      final result = await repo.fetchFormBootstrap('st-1', reportId: 'rep-1');
      expect(result, isA<Success<MonitoringFormBootstrap>>());
      final bootstrap = (result as Success<MonitoringFormBootstrap>).value;
      final report = bootstrap.existingReport;
      expect(report, isNotNull);
      expect(report!.stage, MonitoringFieldStage.commissioning);
      expect(report.overallCondition, PhysicalCondition.minorDamage);
      expect(report.rejectionReason, 'Foto lahan kurang jelas');
      expect(report.submittedByName, 'Budi');
      expect(report.machineConditions.single.condition, PhysicalCondition.fair);
      expect(report.photos.single.slotId, 'LAHAN_DEPAN');
      expect(report.photos.single.photoUrl, '/storage/inspections/1.jpg');
    });

    test('resubmitInspection maps report_already_approved 422', () async {
      final repo = MonitoringRepositoryImpl(
        _FakeMonitoringRemoteDataSource(
          onResubmit: (_, _) async => throw const ApiException(
            statusCode: 422,
            code: 'report_already_approved',
            message: 'Laporan sudah disetujui.',
          ),
        ),
      );

      final result = await repo.resubmitInspection(
        reportId: 'rep-1',
        params: const InspectionSubmitParams(
          stationId: 'st-1',
          clientRef: 'uuid-1',
          stage: MonitoringFieldStage.periodicRoutine,
          overallCondition: PhysicalCondition.prime,
          machineEntries: [],
          photoSlots: [],
        ),
      );

      expect(result, isA<Err<SubmittedInspection>>());
      final failure = (result as Err<SubmittedInspection>).failure;
      expect(failure, isA<ValidationFailure>());
      expect(failure.code, 'report_already_approved');
    });
  });
}
