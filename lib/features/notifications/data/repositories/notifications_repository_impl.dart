import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';
import 'package:vgreen_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:vgreen_mobile/features/notifications/data/mappers/notification_mapper.dart';
import 'package:vgreen_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:vgreen_mobile/features/notifications/domain/repositories/notifications_repository.dart';

/// Concrete [NotificationsRepository] backed by [NotificationsRemoteDataSource].
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remoteDataSource);

  final NotificationsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<NotificationPageResult>> fetchNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final pageModel = await _remoteDataSource.fetchNotifications(
        page: page,
        perPage: perPage,
      );
      return Success(pageModel.toEntity());
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<AppNotification>> markAsRead(String notificationId) async {
    try {
      final model = await _remoteDataSource.markAsRead(notificationId);
      return Success(model.toEntity());
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> markAllAsRead() async {
    try {
      await _remoteDataSource.markAllAsRead();
      return const Success(null);
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }
}
