import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/notifications/fcm_navigation_helper.dart';
import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

void main() {
  group('buildStationTaskFromNotificationPayload', () {
    test('returns null when station_id is missing', () {
      const payload = FcmNotificationPayload(
        type: 'inspection_approved',
        data: {'report_id': '99'},
      );

      expect(buildStationTaskFromNotificationPayload(payload), isNull);
    });

    test('maps inspection_revision_required with report_id and reason', () {
      const payload = FcmNotificationPayload(
        type: 'inspection_revision_required',
        data: {
          'station_id': '12',
          'station_code': 'ST-012',
          'station_name': 'SPKLU Sudirman',
          'report_id': '99',
          'rejection_reason': 'Foto angle belakang buram',
        },
      );

      final task = buildStationTaskFromNotificationPayload(payload);

      expect(task, isNotNull);
      expect(task!.id, '12');
      expect(task.code, 'ST-012');
      expect(task.name, 'SPKLU Sudirman');
      expect(task.reportId, '99');
      expect(task.status, StationSurveyStatus.needsRevision);
      expect(task.reviewNote, 'Foto angle belakang buram');
    });

    test('maps inspection_approved to approved status', () {
      const payload = FcmNotificationPayload(
        type: 'inspection_approved',
        data: {'station_id': '15', 'report_id': '105'},
      );

      final task = buildStationTaskFromNotificationPayload(payload);

      expect(task, isNotNull);
      expect(task!.status, StationSurveyStatus.approved);
      expect(task.reportId, '105');
    });
  });
}
