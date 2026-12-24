import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/notifications/data/models/notification_model.dart';

/// Remote data source contract for in-app notification endpoints.
abstract interface class NotificationsRemoteDataSource {
  Future<NotificationsPageModel> fetchNotifications({
    int page = 1,
    int perPage = 20,
  });

  Future<NotificationModel> markAsRead(String notificationId);

  Future<void> markAllAsRead();
}

/// HTTP implementation of [NotificationsRemoteDataSource] backed by [ApiClient].
class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  const NotificationsRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<NotificationsPageModel> fetchNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _apiClient.get<List<NotificationModel>>(
      '/notifications',
      queryParameters: <String, dynamic>{'page': page, 'per_page': perPage},
      fromJsonT: (json) {
        if (json is! List) {
          throw const ParseException(message: 'Daftar notifikasi tidak valid.');
        }
        return json
            .whereType<Map>()
            .map(
              (item) =>
                  NotificationModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    final meta = response.meta;
    final items = response.data ?? const <NotificationModel>[];

    return NotificationsPageModel(
      items: items,
      unreadCount: meta?.unreadCount ?? 0,
      currentPage: meta?.page ?? page,
      lastPage: meta?.totalPages ?? 1,
    );
  }

  @override
  Future<NotificationModel> markAsRead(String notificationId) async {
    final response = await _apiClient.post<NotificationModel>(
      '/notifications/$notificationId/read',
      fromJsonT: (json) {
        if (json is! Map) {
          throw const ParseException(
            message: 'Respons notifikasi tidak valid.',
          );
        }
        return NotificationModel.fromJson(Map<String, dynamic>.from(json));
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ParseException(message: 'Respons notifikasi kosong.');
    }
    return data;
  }

  @override
  Future<void> markAllAsRead() async {
    await _apiClient.post<void>('/notifications/read-all');
  }
}
