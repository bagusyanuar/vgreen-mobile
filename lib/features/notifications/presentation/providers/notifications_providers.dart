import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:vgreen_mobile/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:vgreen_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:vgreen_mobile/features/notifications/domain/repositories/notifications_repository.dart';

/// Provides [NotificationsRemoteDataSource] backed by [ApiClient].
final notificationsRemoteDataSourceProvider =
    Provider<NotificationsRemoteDataSource>((ref) {
      return NotificationsRemoteDataSourceImpl(ref.watch(apiClientProvider));
    });

/// Concrete [NotificationsRepository] provider.
final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return NotificationsRepositoryImpl(
    ref.watch(notificationsRemoteDataSourceProvider),
  );
});

/// Fetches unread notification count (`meta.unread_count`) for the Dashboard
/// bell badge (`GET /api/v1/notifications?per_page=1`).
final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final result = await ref
      .watch(notificationsRepositoryProvider)
      .fetchNotifications(perPage: 1);

  return switch (result) {
    Success<NotificationPageResult>(:final value) => value.unreadCount,
    Err<NotificationPageResult>(:final failure) => throw failure,
  };
}, retry: (_, _) => null);

/// Immutable paginated feed state for `GET /api/v1/notifications`.
@immutable
class NotificationsFeedState {
  const NotificationsFeedState({
    required this.items,
    required this.unreadCount,
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.isMarkingAllRead = false,
    this.loadMoreError,
  });

  final List<AppNotification> items;
  final int unreadCount;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final bool isMarkingAllRead;
  final Failure? loadMoreError;

  bool get hasMore => currentPage < lastPage;

  NotificationsFeedState copyWith({
    List<AppNotification>? items,
    int? unreadCount,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    bool? isMarkingAllRead,
    Failure? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return NotificationsFeedState(
      items: items ?? this.items,
      unreadCount: unreadCount ?? this.unreadCount,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isMarkingAllRead: isMarkingAllRead ?? this.isMarkingAllRead,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
    );
  }
}

/// Manages paginated notifications, single-read, and mark-all-read actions.
class NotificationsFeedNotifier extends AsyncNotifier<NotificationsFeedState> {
  static const int _perPage = 20;

  @override
  Future<NotificationsFeedState> build() async {
    final result = await ref
        .watch(notificationsRepositoryProvider)
        .fetchNotifications(page: 1, perPage: _perPage);

    return switch (result) {
      Success<NotificationPageResult>(:final value) => NotificationsFeedState(
        items: value.items,
        unreadCount: value.unreadCount,
        currentPage: value.currentPage,
        lastPage: value.lastPage,
      ),
      Err<NotificationPageResult>(:final failure) => throw failure,
    };
  }

  /// Appends the next page of notifications and deduplicates by ID.
  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );

    final nextPage = current.currentPage + 1;
    final result = await ref
        .read(notificationsRepositoryProvider)
        .fetchNotifications(page: nextPage, perPage: _perPage);

    if (!ref.mounted) return;

    switch (result) {
      case Success<NotificationPageResult>(:final value):
        final existingIds = current.items.map((item) => item.id).toSet();
        final merged = <AppNotification>[
          ...current.items,
          for (final item in value.items)
            if (existingIds.add(item.id)) item,
        ];
        state = AsyncData(
          NotificationsFeedState(
            items: merged,
            unreadCount: value.unreadCount,
            currentPage: value.currentPage,
            lastPage: value.lastPage,
          ),
        );
      case Err<NotificationPageResult>(:final failure):
        state = AsyncData(
          current.copyWith(isLoadingMore: false, loadMoreError: failure),
        );
    }
  }

  /// Marks a single notification as read (`POST /notifications/{id}/read`).
  Future<void> markAsRead(String notificationId) async {
    final current = state.asData?.value;
    if (current == null) return;

    final targetIndex = current.items.indexWhere(
      (item) => item.id == notificationId,
    );
    if (targetIndex == -1 || current.items[targetIndex].isRead) return;

    final now = DateTime.now();
    final optimisticItems = List<AppNotification>.of(current.items);
    optimisticItems[targetIndex] = optimisticItems[targetIndex].copyWith(
      readAt: now,
    );
    final optimisticUnread = (current.unreadCount - 1).clamp(0, 999999);

    state = AsyncData(
      current.copyWith(items: optimisticItems, unreadCount: optimisticUnread),
    );

    final result = await ref
        .read(notificationsRepositoryProvider)
        .markAsRead(notificationId);

    if (!ref.mounted) return;

    if (result case Success<AppNotification>(:final value)) {
      final latest = state.asData?.value;
      if (latest != null) {
        final idx = latest.items.indexWhere(
          (item) => item.id == notificationId,
        );
        if (idx != -1) {
          final updated = List<AppNotification>.of(latest.items);
          updated[idx] = value;
          state = AsyncData(latest.copyWith(items: updated));
        }
      }
      ref.invalidate(unreadNotificationCountProvider);
    }
  }

  /// Marks all notifications as read (`POST /notifications/read-all`).
  Future<Failure?> markAllAsRead() async {
    final current = state.asData?.value;
    if (current == null || current.isMarkingAllRead) return null;

    state = AsyncData(current.copyWith(isMarkingAllRead: true));

    final result = await ref
        .read(notificationsRepositoryProvider)
        .markAllAsRead();

    if (!ref.mounted) return null;

    switch (result) {
      case Success<void>():
        final now = DateTime.now();
        final latest = state.asData?.value ?? current;
        final updatedItems = latest.items
            .map((item) => item.isRead ? item : item.copyWith(readAt: now))
            .toList(growable: false);
        state = AsyncData(
          latest.copyWith(
            items: updatedItems,
            unreadCount: 0,
            isMarkingAllRead: false,
          ),
        );
        ref.invalidate(unreadNotificationCountProvider);
        return null;
      case Err<void>(:final failure):
        final latest = state.asData?.value ?? current;
        state = AsyncData(latest.copyWith(isMarkingAllRead: false));
        return failure;
    }
  }
}

/// Paginated notifications feed provider (`GET /api/v1/notifications`).
final notificationsFeedProvider =
    AsyncNotifierProvider<NotificationsFeedNotifier, NotificationsFeedState>(
      NotificationsFeedNotifier.new,
      retry: (_, _) => null,
    );
