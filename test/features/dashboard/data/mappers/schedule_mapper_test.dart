import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/features/dashboard/data/mappers/schedule_mapper.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

void main() {
  test(
    'ScheduleModel.fromJson and mapper translate schedule and report statuses',
    () {
      final model = ScheduleModel.fromJson({
        'id': 'sch-1',
        'date': '2026-12-13',
        'notes': 'Area Bekasi',
        'area': {'id': 'area-1', 'name': 'Bekasi'},
        'progress': {'total': 3, 'reported': 2},
        'stations': [
          {
            'id': 'st-1',
            'code': 'VG-BKS-01',
            'name': 'Stasiun Bekasi 1',
            'facility_type': {'id': 'EVCS', 'name': 'EVCS'},
            'status': {'id': 'OPERATIONAL', 'name': 'Go Live'},
            'address': 'Jl. Ahmad Yani No. 1',
            'scheduled_report': null,
          },
          {
            'id': 'st-2',
            'code': 'VG-BKS-02',
            'name': 'Stasiun Bekasi 2',
            'facility_type': {'id': 'COMBINED', 'name': 'COMBINED'},
            'status': {'id': 'CONSTRUCTION', 'name': 'On Progress'},
            'address': null,
            'city': 'Bekasi',
            'province': 'Jawa Barat',
            'scheduled_report': {
              'id': 'rep-2',
              'approval_status': {
                'id': 'REVISION_REQUIRED',
                'name': 'Perlu Revisi',
              },
              'submitted_at': '2026-12-13T04:00:00+00:00',
              'first_submitted_at': '2026-12-12T04:00:00+00:00',
              'reviewed_at': '2026-12-13T05:00:00+00:00',
              'rejection_reason': 'Foto panel buram',
            },
          },
          {
            'id': 'st-3',
            'code': 'VG-BKS-03',
            'name': 'Stasiun Bekasi 3',
            'facility_type': {'id': 'BSS', 'name': 'BSS'},
            'status': {'id': 'OPERATIONAL', 'name': 'Go Live'},
            'address': 'Jl. Juanda No. 3',
            'scheduled_report': {
              'id': 'rep-3',
              'approval_status': {'id': 'APPROVED', 'name': 'Disetujui'},
            },
          },
        ],
      });

      final tasks = model.toStationTasks();

      expect(tasks, hasLength(3));

      expect(tasks[0].id, 'st-1');
      expect(tasks[0].scheduleId, 'sch-1');
      expect(tasks[0].reportId, isNull);
      expect(tasks[0].scheduledDate, DateTime(2026, 12, 13));
      expect(tasks[0].vehicleType, StationVehicleType.car);
      expect(tasks[0].status, StationSurveyStatus.needsSurvey);
      expect(tasks[0].hasPhotoDocumentation, isFalse);
      expect(tasks[0].distanceLabel, '');

      expect(tasks[1].id, 'st-2');
      expect(tasks[1].address, 'Bekasi, Jawa Barat');
      expect(tasks[1].vehicleType, StationVehicleType.hybrid);
      expect(tasks[1].status, StationSurveyStatus.needsRevision);
      expect(tasks[1].hasPhotoDocumentation, isTrue);
      expect(tasks[1].reviewNote, 'Foto panel buram');
      expect(tasks[1].reportId, 'rep-2');

      expect(tasks[2].vehicleType, StationVehicleType.motor);
      expect(tasks[2].status, StationSurveyStatus.approved);
      expect(tasks[2].reviewNote, isNull);
      expect(tasks[2].reportId, 'rep-3');
    },
  );
}
