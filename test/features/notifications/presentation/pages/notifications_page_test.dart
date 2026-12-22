import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/features/notifications/presentation/pages/notifications_page.dart';

void main() {
  group('NotificationsPage', () {
    testWidgets('renders empty state when no initialPayload is provided', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: NotificationsPage()));

      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Belum ada notifikasi'), findsOneWidget);
    });

    testWidgets('renders tapped notification payload details', (tester) async {
      const payload = FcmNotificationPayload(
        type: 'station_assigned',
        title: 'Penugasan Baru',
        body: 'Stasiun Sudirman ditugaskan ke tim Anda.',
      );

      await tester.pumpWidget(
        const MaterialApp(home: NotificationsPage(initialPayload: payload)),
      );

      expect(find.text('Penugasan Baru'), findsOneWidget);
      expect(
        find.text('Stasiun Sudirman ditugaskan ke tim Anda.'),
        findsOneWidget,
      );
      expect(find.text('Tipe: station_assigned'), findsOneWidget);
    });
  });
}
