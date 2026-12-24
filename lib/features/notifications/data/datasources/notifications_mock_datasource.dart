import 'package:vgreen_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:vgreen_mobile/features/notifications/data/models/notification_model.dart';

/// Mock [NotificationsRemoteDataSource] for widget/unit tests.
class NotificationsMockDataSourceImpl implements NotificationsRemoteDataSource {
  const NotificationsMockDataSourceImpl({
    this.items = const <NotificationModel>[],
  });

  final List<NotificationModel> items;

  @override
  Future<NotificationsPageModel> fetchNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    final unread = items.where((item) => item.readAt == null).length;
    return NotificationsPageModel(
      items: items,
      unreadCount: unread,
      currentPage: 1,
      lastPage: 1,
    );
  }

  @override
  Future<NotificationModel> markAsRead(String notificationId) async {
    final found = items.firstWhere(
      (item) => item.id == notificationId,
      orElse: () => NotificationModel(
        id: notificationId,
        type: 'station_assigned',
        title: 'Notifikasi',
        body: '',
        data: const <String, dynamic>{},
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    return NotificationModel(
      id: found.id,
      type: found.type,
      title: found.title,
      body: found.body,
      data: found.data,
      readAt: DateTime.now().toIso8601String(),
      createdAt: found.createdAt,
    );
  }

  @override
  Future<void> markAllAsRead() async {}
}
