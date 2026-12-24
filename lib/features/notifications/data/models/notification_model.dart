/// Raw DTO for a single notification item from `/api/v1/notifications`.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.createdAt,
    this.readAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final parsedData = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : const <String, dynamic>{};

    return NotificationModel(
      id: (json['id'] ?? '').toString().trim(),
      type: (json['type'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      body: (json['body'] ?? '').toString().trim(),
      data: parsedData,
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final String? readAt;
  final String createdAt;
}

/// Combined DTO page returned by `GET /api/v1/notifications`.
class NotificationsPageModel {
  const NotificationsPageModel({
    required this.items,
    required this.unreadCount,
    required this.currentPage,
    required this.lastPage,
  });

  final List<NotificationModel> items;
  final int unreadCount;
  final int currentPage;
  final int lastPage;
}
