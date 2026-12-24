import 'package:vgreen_mobile/features/notifications/data/models/notification_model.dart';
import 'package:vgreen_mobile/features/notifications/domain/entities/app_notification.dart';

/// Anti-Corruption Layer (ACL) mapping [NotificationModel] to [AppNotification].
extension NotificationModelMapper on NotificationModel {
  AppNotification toEntity() {
    final parsedCreatedAt =
        DateTime.tryParse(createdAt)?.toLocal() ?? DateTime.now();
    final parsedReadAt = readAt != null && readAt!.trim().isNotEmpty
        ? DateTime.tryParse(readAt!)?.toLocal()
        : null;

    return AppNotification(
      id: id,
      type: _mapType(type),
      rawType: type,
      title: title.isNotEmpty ? title : 'Notifikasi',
      body: body,
      data: data,
      readAt: parsedReadAt,
      createdAt: parsedCreatedAt,
    );
  }

  static AppNotificationType _mapType(String rawType) {
    return switch (rawType.trim()) {
      'station_assigned' => AppNotificationType.stationAssigned,
      'schedule_assigned' => AppNotificationType.scheduleAssigned,
      'inspection_approved' => AppNotificationType.inspectionApproved,
      'inspection_revision_required' =>
        AppNotificationType.inspectionRevisionRequired,
      _ => AppNotificationType.unknown,
    };
  }
}

/// Anti-Corruption Layer (ACL) mapping [NotificationsPageModel] to
/// [NotificationPageResult].
extension NotificationsPageModelMapper on NotificationsPageModel {
  NotificationPageResult toEntity() {
    return NotificationPageResult(
      items: items.map((item) => item.toEntity()).toList(growable: false),
      unreadCount: unreadCount,
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }
}
