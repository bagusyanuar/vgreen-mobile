import 'package:flutter/foundation.dart';

/// Known backend notification types (`GET /api/v1/notifications`).
enum AppNotificationType {
  stationAssigned,
  scheduleAssigned,
  inspectionApproved,
  inspectionRevisionRequired,
  unknown,
}

/// Pure domain entity representing an in-app notification item.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.rawType,
    required this.title,
    required this.body,
    required this.data,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final AppNotificationType type;
  final String rawType;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isRead => readAt != null;

  AppNotification copyWith({DateTime? readAt, bool clearReadAt = false}) {
    return AppNotification(
      id: id,
      type: type,
      rawType: rawType,
      title: title,
      body: body,
      data: data,
      readAt: clearReadAt ? null : (readAt ?? this.readAt),
      createdAt: createdAt,
    );
  }
}

/// Paginated notifications result returned by [NotificationsRepository].
@immutable
class NotificationPageResult {
  const NotificationPageResult({
    required this.items,
    required this.unreadCount,
    required this.currentPage,
    required this.lastPage,
  });

  final List<AppNotification> items;
  final int unreadCount;
  final int currentPage;
  final int lastPage;
}
