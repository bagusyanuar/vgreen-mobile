import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/notifications/domain/entities/app_notification.dart';

/// Contract for fetching and marking in-app notifications as read.
abstract interface class NotificationsRepository {
  Future<Result<NotificationPageResult>> fetchNotifications({
    int page = 1,
    int perPage = 20,
  });

  Future<Result<AppNotification>> markAsRead(String notificationId);

  Future<Result<void>> markAllAsRead();
}
