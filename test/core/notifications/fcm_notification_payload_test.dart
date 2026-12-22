import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/core/notifications/fcm_service.dart';

void main() {
  group('FcmNotificationPayload', () {
    test('parses notification and data fields from RemoteMessage', () {
      const message = RemoteMessage(
        notification: RemoteNotification(
          title: 'Penugasan Baru',
          body: 'Stasiun Sudirman telah ditugaskan.',
        ),
        data: {
          'type': 'station_assigned',
          'station_id': '12',
          'station_code': 'ST-012',
        },
      );

      final payload = FcmNotificationPayload.fromRemoteMessage(message);

      expect(payload.type, 'station_assigned');
      expect(payload.title, 'Penugasan Baru');
      expect(payload.body, 'Stasiun Sudirman telah ditugaskan.');
      expect(payload.data['station_id'], '12');
    });

    test('falls back to data title/body and unknown type when missing', () {
      const message = RemoteMessage(
        data: {'title': 'Info Jadwal', 'body': 'Jadwal baru dibuat.'},
      );

      final payload = FcmNotificationPayload.fromRemoteMessage(message);

      expect(payload.type, 'unknown');
      expect(payload.title, 'Info Jadwal');
      expect(payload.body, 'Jadwal baru dibuat.');
    });

    test('round-trips through JSON string serialization', () {
      const original = FcmNotificationPayload(
        type: 'inspection_approved',
        title: 'Laporan Disetujui',
        body: 'Laporan #99 telah disetujui.',
        data: {'report_id': '99'},
      );

      final decoded = FcmNotificationPayload.fromJsonString(
        original.toJsonString(),
      );

      expect(decoded.type, original.type);
      expect(decoded.title, original.title);
      expect(decoded.body, original.body);
      expect(decoded.data['report_id'], '99');
    });
  });

  group('FcmService', () {
    test(
      'initialize and getToken return gracefully when Firebase is not set up',
      () async {
        final service = FcmService();

        await expectLater(service.initialize(), completes);
        expect(await service.getToken(), isNull);
        expect(service.currentToken, isNull);

        await service.dispose();
      },
    );
  });
}
