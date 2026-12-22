import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';

/// Parsed push notification payload received from Firebase Cloud Messaging.
class FcmNotificationPayload {
  const FcmNotificationPayload({
    required this.type,
    this.title,
    this.body,
    this.data = const {},
  });

  /// Notification category (e.g. `station_assigned`, `schedule_assigned`,
  /// `inspection_approved`, `inspection_revision_required`).
  final String type;

  /// Display title from either `notification.title` or `data['title']`.
  final String? title;

  /// Display body from either `notification.body` or `data['body']`.
  final String? body;

  /// Raw key-value payload sent in `RemoteMessage.data`.
  final Map<String, dynamic> data;

  /// Builds a payload from a [RemoteMessage].
  factory FcmNotificationPayload.fromRemoteMessage(RemoteMessage message) {
    final data = Map<String, dynamic>.from(message.data);
    final rawType = data['type']?.toString().trim();
    return FcmNotificationPayload(
      type: (rawType == null || rawType.isEmpty) ? 'unknown' : rawType,
      title: message.notification?.title ?? data['title']?.toString(),
      body: message.notification?.body ?? data['body']?.toString(),
      data: data,
    );
  }

  /// Decodes a payload serialized with [toJsonString].
  factory FcmNotificationPayload.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return const FcmNotificationPayload(type: 'unknown');
    }
    final data = decoded['data'];
    return FcmNotificationPayload(
      type: decoded['type']?.toString() ?? 'unknown',
      title: decoded['title']?.toString(),
      body: decoded['body']?.toString(),
      data: data is Map<String, dynamic> ? data : const {},
    );
  }

  /// Serializes this payload for local notification tap handling.
  String toJsonString() {
    return jsonEncode({
      'type': type,
      'title': title,
      'body': body,
      'data': data,
    });
  }
}
