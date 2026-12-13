import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/features/stations/data/mappers/assignment_mapper.dart';
import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';

void main() {
  test('StationSummaryModel.fromJson and mapper translate backend fields', () {
    final model = StationSummaryModel.fromJson({
      'id': 'st-uuid-1',
      'code': 'VG-BKS-00001',
      'name': 'Stasiun Bekasi 1',
      'facility_type': {'id': 'COMBINED', 'name': 'COMBINED'},
      'status': {'id': 'OPERATIONAL', 'name': 'Go Live'},
      'coordinates': {'latitude': -6.2383, 'longitude': 106.9756},
      'address': 'Jl. Ahmad Yani No. 1',
      'province': 'Jawa Barat',
      'city': 'Bekasi',
      'power_capacity_kw': 120,
      'socket_types': 'CCS2',
      'slot_count': 4,
      'landlord_type': {'id': 'PEMERINTAH', 'name': 'Pemerintah'},
    });

    final entity = model.toEntity();

    expect(entity.id, 'st-uuid-1');
    expect(entity.code, 'VG-BKS-00001');
    expect(entity.name, 'Stasiun Bekasi 1');
    expect(entity.address, 'Jl. Ahmad Yani No. 1');
    expect(entity.fleetType, StationFleetType.hybrid);
    expect(entity.status, StationStatus.live);
    expect(entity.landOwnership, StationLandOwnership.government);
    expect(entity.powerSpec, '120 kW');
    expect(entity.connectorInfo, 'CCS2 (4 slot)');
    expect(entity.distanceKm, 0.0);
  });

  test('StationSummaryMapper applies safe fallbacks for missing fields', () {
    const model = StationSummaryModel(
      id: 'st-2',
      facilityType: RefModel(id: 'BSS', name: 'BSS'),
      status: RefModel(id: 'CONSTRUCTION', name: 'On Progress'),
      city: 'Jakarta Selatan',
      province: 'DKI Jakarta',
      powerCapacityKw: 7.4,
      landlordType: RefModel(id: 'SWASTA', name: 'Swasta'),
    );

    final entity = model.toEntity();

    expect(entity.name, 'Stasiun VGreen');
    expect(entity.address, 'Jakarta Selatan, DKI Jakarta');
    expect(entity.fleetType, StationFleetType.motor);
    expect(entity.status, StationStatus.inProgress);
    expect(entity.landOwnership, StationLandOwnership.private);
    expect(entity.powerSpec, '7.4 kW');
    expect(entity.connectorInfo, '-');
  });

  test(
    'AssignmentsPageMapper maps meta.status_counts to StationStatusCounts',
    () {
      const page = AssignmentsPageModel(
        items: [],
        currentPage: 1,
        lastPage: 2,
        total: 15,
        statusCounts: {'OPERATIONAL': 9, 'CONSTRUCTION': 4, 'ON_HOLD': 2},
      );

      final result = page.toEntity();

      expect(result.statusCounts.total, 15);
      expect(result.statusCounts.live, 9);
      expect(result.statusCounts.inProgress, 4);
      expect(result.statusCounts.onHold, 2);
      expect(result.currentPage, 1);
      expect(result.lastPage, 2);
    },
  );
}
