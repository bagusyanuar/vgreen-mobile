import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:vgreen_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:vgreen_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:vgreen_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:vgreen_mobile/features/notifications/presentation/providers/notifications_providers.dart';

class _FakeNotificationsRepository implements NotificationsRepository {
  _FakeNotificationsRepository({
    required this.onFetch,
    this.onMarkAsRead,
    this.onMarkAllAsRead,
  });

  final Future<Result<NotificationPageResult>> Function(int page, int perPage)
  onFetch;
  final Future<Result<AppNotification>> Function(String id)? onMarkAsRead;
  final Future<Result<void>> Function()? onMarkAllAsRead;

  @override
  Future<Result<NotificationPageResult>> fetchNotifications({
    int page = 1,
    int perPage = 20,
  }) => onFetch(page, perPage);

  @override
  Future<Result<AppNotification>> markAsRead(String notificationId) {
    return onMarkAsRead!(notificationId);
  }

  @override
  Future<Result<void>> markAllAsRead() {
    return onMarkAllAsRead!();
  }
}

void main() {
  Widget buildSubject({
    FcmNotificationPayload? initialPayload,
    NotificationsRepository? repository,
  }) {
    return ProviderScope(
      overrides: [
        notificationsRemoteDataSourceProvider.overrideWithValue(
          const NotificationsMockDataSourceImpl(),
        ),
        if (repository != null)
          notificationsRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        home: NotificationsPage(initialPayload: initialPayload),
      ),
    );
  }

  group('NotificationsPage', () {
    testWidgets('renders empty state when no notifications are returned', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Belum ada notifikasi'), findsOneWidget);
    });

    testWidgets('renders tapped notification payload details', (tester) async {
      const payload = FcmNotificationPayload(
        type: 'station_assigned',
        title: 'Penugasan Baru',
        body: 'Stasiun Sudirman ditugaskan ke tim Anda.',
      );

      await tester.pumpWidget(buildSubject(initialPayload: payload));

      expect(find.text('Penugasan Baru'), findsOneWidget);
      expect(
        find.text('Stasiun Sudirman ditugaskan ke tim Anda.'),
        findsOneWidget,
      );
      expect(find.text('Tipe: station_assigned'), findsOneWidget);
    });

    testWidgets(
      'renders notification list, marks single item read, and marks all read',
      (tester) async {
        final markedIds = <String>[];
        var markedAll = false;
        final items = [
          AppNotification(
            id: 'notif-1',
            type: AppNotificationType.stationAssigned,
            rawType: 'station_assigned',
            title: 'Stasiun Baru Ditugaskan',
            body: 'Stasiun Kemang ditambahkan ke penugasan.',
            data: const <String, dynamic>{},
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
          AppNotification(
            id: 'notif-2',
            type: AppNotificationType.inspectionApproved,
            rawType: 'inspection_approved',
            title: 'Laporan Disetujui',
            body: 'Laporan SPKLU Senayan disetujui.',
            data: const <String, dynamic>{},
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ];

        final repo = _FakeNotificationsRepository(
          onFetch: (_, _) async => Success(
            NotificationPageResult(
              items: items,
              unreadCount: 2,
              currentPage: 1,
              lastPage: 1,
            ),
          ),
          onMarkAsRead: (id) async {
            markedIds.add(id);
            return Success(items.first.copyWith(readAt: DateTime.now()));
          },
          onMarkAllAsRead: () async {
            markedAll = true;
            return const Success(null);
          },
        );

        await tester.pumpWidget(buildSubject(repository: repo));
        await tester.pumpAndSettle();

        expect(find.text('Stasiun Baru Ditugaskan'), findsOneWidget);
        expect(find.text('Laporan Disetujui'), findsOneWidget);
        expect(find.text('Tandai dibaca'), findsOneWidget);

        await tester.tap(find.text('Stasiun Baru Ditugaskan'));
        await tester.pumpAndSettle();
        expect(markedIds, ['notif-1']);

        await tester.tap(find.text('Tandai dibaca'));
        await tester.pumpAndSettle();
        expect(markedAll, isTrue);
        expect(find.text('Tandai dibaca'), findsNothing);
      },
    );

    testWidgets('shows error state and recovers on retry', (tester) async {
      var shouldFail = true;
      final repo = _FakeNotificationsRepository(
        onFetch: (_, _) async {
          if (shouldFail) {
            return const Err(NetworkFailure(message: 'Koneksi bermasalah'));
          }
          return const Success(
            NotificationPageResult(
              items: <AppNotification>[],
              unreadCount: 0,
              currentPage: 1,
              lastPage: 1,
            ),
          );
        },
      );

      await tester.pumpWidget(buildSubject(repository: repo));
      await tester.pumpAndSettle();

      expect(find.text('Gagal memuat notifikasi'), findsOneWidget);
      expect(find.text('Koneksi bermasalah'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada notifikasi'), findsOneWidget);
    });
  });
}
