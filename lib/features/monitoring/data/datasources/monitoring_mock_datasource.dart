import 'package:vgreen_mobile/features/monitoring/data/datasources/monitoring_remote_datasource.dart';
import 'package:vgreen_mobile/features/monitoring/data/models/monitoring_models.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';

/// Mock implementation of [MonitoringRemoteDataSource] for tests and fallback.
class MonitoringMockDataSourceImpl implements MonitoringRemoteDataSource {
  const MonitoringMockDataSourceImpl({this.delay = Duration.zero});

  final Duration delay;

  @override
  Future<StationDetailModel> fetchStationDetail(String stationId) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return StationDetailModel(
      id: stationId,
      code: 'ST-01',
      name: 'SPKLU Mock',
      statusId: 'OPERATIONAL',
      statusName: 'Go Live',
      facilityTypeId: 'COMBINED',
      facilityTypeName: 'Mobil & Motor EV',
      landlordTypeId: 'SWASTA',
      landlordTypeName: 'Swasta',
      powerCapacityKw: 142,
      socketTypes: 'CCS2, Type 2',
      slotCount: 3,
      address: 'Jl. Kemang Raya No. 18, Jakarta Selatan',
      province: 'DKI Jakarta',
      city: 'Jakarta Selatan',
      postalCode: '12730',
      latitude: -6.2607,
      longitude: 106.8141,
      landlordName: 'PT Mitra Properti',
      landlordPhone: '081200000000',
      machines: const [
        StationMachineModel(
          id: 'sample-machine-1',
          name: 'DC Fast Charger 01',
          brand: 'ABB',
          modelSeries: 'Terra 124',
          serialNumber: 'ABB-T124-001',
          powerCapacityKw: 120,
          socketTypes: 'CCS2',
          slotOrGunCount: 2,
          status: 'OPERATIONAL',
        ),
        StationMachineModel(
          id: 'sample-machine-2',
          name: 'AC Wallbox 02',
          brand: 'Schneider',
          modelSeries: 'EVlink Pro',
          serialNumber: 'SCH-EVP-002',
          powerCapacityKw: 22,
          socketTypes: 'Type 2',
          slotOrGunCount: 1,
          status: 'OFFLINE',
        ),
      ],
    );
  }

  @override
  Future<List<ChecklistSlotModel>> fetchChecklistSlots() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return const [
      ChecklistSlotModel(
        id: 'LAHAN_AKSES',
        category: 'LAHAN',
        label: 'Akses Masuk Kendaraan',
        description: 'Sudut: Akses Masuk',
        isRequired: true,
      ),
      ChecklistSlotModel(
        id: 'LAHAN_DEPAN',
        category: 'LAHAN',
        label: 'Lahan – Tampak Depan',
        description: 'Sudut: Depan',
        isRequired: true,
      ),
      ChecklistSlotModel(
        id: 'LAHAN_SAMPING',
        category: 'LAHAN',
        label: 'Lahan – Tampak Samping',
        description: 'Sudut: Samping',
        isRequired: true,
      ),
      ChecklistSlotModel(
        id: 'MESIN_DEPAN',
        category: 'MESIN',
        label: 'Mesin Charger – Tampak Depan',
        description: 'Sudut: Depan',
        isRequired: true,
      ),
      ChecklistSlotModel(
        id: 'MESIN_BELAKANG',
        category: 'MESIN',
        label: 'Mesin Charger – Tampak Belakang',
        description: 'Sudut: Belakang',
        isRequired: true,
      ),
      ChecklistSlotModel(
        id: 'PANEL_DEPAN',
        category: 'PANEL',
        label: 'Panel & Tiang – Tampak Depan',
        description: 'Sudut: Depan',
        isRequired: true,
      ),
      ChecklistSlotModel(
        id: 'PANEL_BELAKANG',
        category: 'PANEL',
        label: 'Panel & Tiang – Tampak Belakang',
        description: 'Sudut: Belakang',
        isRequired: true,
      ),
    ];
  }

  @override
  Future<InspectionDetailModel> fetchInspectionDetail(String reportId) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return InspectionDetailModel(
      id: reportId,
      stage: 'ROUTINE_PERIODIC',
      overallCondition: 'CUKUP',
      notes: 'Data simulasi laporan monitoring.',
      rejectionReason: 'Foto tampak depan buram, mohon ambil ulang.',
      machineConditions: const [
        SavedMachineConditionModel(
          machineId: 'sample-machine-1',
          condition: 'BAIK',
          notes: 'Berfungsi normal.',
        ),
        SavedMachineConditionModel(
          machineId: 'sample-machine-2',
          condition: 'RUSAK_RINGAN',
          notes: 'Layar redup.',
        ),
      ],
      photos: const [],
    );
  }

  @override
  Future<InspectionSummaryModel> submitInspection(
    InspectionSubmitParams params,
  ) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return InspectionSummaryModel(
      id: 'mock-inspection-id',
      stationId: params.stationId,
      scheduleId: params.scheduleId,
      clientRef: params.clientRef,
      approvalStatusId: 'PENDING_REVIEW',
    );
  }

  @override
  Future<InspectionSummaryModel> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return InspectionSummaryModel(
      id: reportId,
      stationId: params.stationId,
      scheduleId: params.scheduleId,
      clientRef: params.clientRef,
      approvalStatusId: 'PENDING_REVIEW',
    );
  }
}
