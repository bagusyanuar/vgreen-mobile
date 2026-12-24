import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/notifications/fcm_navigation_helper.dart';
import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_detail_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_page.dart';
import 'package:vgreen_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:vgreen_mobile/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';

/// In-app notifications page backed by `GET /api/v1/notifications`,
/// `POST /api/v1/notifications/{id}/read`, and `POST /api/v1/notifications/read-all`.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({this.initialPayload, super.key});

  /// Optional payload from the notification tap that opened this page.
  final FcmNotificationPayload? initialPayload;

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      ref.read(notificationsFeedProvider.notifier).loadMore();
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(notificationsFeedProvider);
    ref.invalidate(unreadNotificationCountProvider);
    try {
      await ref.read(notificationsFeedProvider.future);
    } catch (_) {
      // AsyncValue error state renders the retry view.
    }
  }

  Future<void> _onMarkAllRead() async {
    final failure = await ref
        .read(notificationsFeedProvider.notifier)
        .markAllAsRead();
    if (!mounted || failure == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failure.message)));
  }

  Future<void> _onNotificationTap(AppNotification notification) async {
    if (!notification.isRead) {
      await ref
          .read(notificationsFeedProvider.notifier)
          .markAsRead(notification.id);
    }
    if (!mounted) return;

    if (notification.type == AppNotificationType.scheduleAssigned) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const MonitoringPage()));
      return;
    }

    final task = buildStationTaskFromNotificationPayload(
      FcmNotificationPayload(
        type: notification.rawType,
        title: notification.title,
        body: notification.body,
        data: notification.data,
      ),
    );
    if (task != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MonitoringDetailPage(station: task),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(notificationsFeedProvider);
    final feedState = feedAsync.asData?.value;
    final unreadCount = feedState?.unreadCount ?? 0;
    final isMarkingAll = feedState?.isMarkingAllRead ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: isMarkingAll ? null : _onMarkAllRead,
              child: isMarkingAll
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Tandai dibaca'),
            ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(feedAsync: feedAsync, feedState: feedState),
      ),
    );
  }

  Widget _buildBody({
    required AsyncValue<NotificationsFeedState> feedAsync,
    required NotificationsFeedState? feedState,
  }) {
    final payload = widget.initialPayload;

    if (feedAsync.isLoading && feedState == null) {
      if (payload != null) {
        return ListView(
          padding: const EdgeInsets.all(BentoTokens.screenPadding),
          children: [_InitialPayloadCard(payload: payload)],
        );
      }
      return const _NotificationsLoadingSkeleton();
    }

    if (feedAsync.hasError && feedState == null) {
      if (payload != null) {
        return ListView(
          padding: const EdgeInsets.all(BentoTokens.screenPadding),
          children: [_InitialPayloadCard(payload: payload)],
        );
      }
      final error = feedAsync.error;
      final message = error is Failure
          ? error.message
          : 'Gagal memuat notifikasi.';
      return _NotificationsErrorState(
        message: message,
        onRetry: () => ref.invalidate(notificationsFeedProvider),
      );
    }

    final items = feedState?.items ?? const <AppNotification>[];
    if (items.isEmpty && payload == null) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [SizedBox(height: 120), _NotificationsEmptyState()],
        ),
      );
    }

    final hasPayloadBanner = payload != null;
    final hasFooter =
        feedState != null &&
        (feedState.isLoadingMore || feedState.loadMoreError != null);
    final totalCount =
        (hasPayloadBanner ? 1 : 0) + items.length + (hasFooter ? 1 : 0);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(BentoTokens.screenPadding),
        itemCount: totalCount,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          var cursor = index;
          if (hasPayloadBanner) {
            if (cursor == 0) {
              return _InitialPayloadCard(payload: payload);
            }
            cursor -= 1;
          }

          if (cursor >= items.length) {
            return _LoadMoreFooter(
              isLoading: feedState!.isLoadingMore,
              error: feedState.loadMoreError,
              onRetry: () =>
                  ref.read(notificationsFeedProvider.notifier).loadMore(),
            );
          }

          final notification = items[cursor];
          return _NotificationCard(
            notification: notification,
            onTap: () => _onNotificationTap(notification),
          );
        },
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  (IconData, Color) _styleForType(
    AppNotificationType type,
    ColorScheme colorScheme,
  ) {
    return switch (type) {
      AppNotificationType.stationAssigned => (
        LucideIcons.mapPin,
        colorScheme.primary,
      ),
      AppNotificationType.scheduleAssigned => (
        LucideIcons.calendarClock,
        colorScheme.tertiary,
      ),
      AppNotificationType.inspectionApproved => (
        LucideIcons.circleCheck,
        const Color(0xFF16A34A),
      ),
      AppNotificationType.inspectionRevisionRequired => (
        LucideIcons.triangleAlert,
        colorScheme.error,
      ),
      AppNotificationType.unknown => (LucideIcons.bell, colorScheme.primary),
    };
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    return '$day/$month/${dateTime.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (icon, accentColor) = _styleForType(notification.type, colorScheme);
    final isUnread = !notification.isRead;

    return BentoCard(
      variant: isUnread ? BentoCardVariant.tonal : BentoCardVariant.outlined,
      backgroundColor: isUnread
          ? colorScheme.primary.withValues(alpha: 0.06)
          : colorScheme.surface,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: accentColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (isUnread) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 5),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                if (notification.body.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  _formatTimestamp(notification.createdAt),
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InitialPayloadCard extends StatelessWidget {
  const _InitialPayloadCard({required this.payload});

  final FcmNotificationPayload payload;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                LucideIcons.bellRing,
                size: 20,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    payload.title ?? 'Notifikasi Baru',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (payload.body != null && payload.body!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      payload.body!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Tipe: ${payload.type}',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BentoTokens.screenPadding * 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.bell,
                size: 28,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada notifikasi',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Notifikasi penugasan stasiun, jadwal, dan status laporan akan muncul di sini.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsLoadingSkeleton extends StatelessWidget {
  const _NotificationsLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.all(BentoTokens.screenPadding),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, _) => BentoCard(
        variant: BentoCardVariant.tonal,
        backgroundColor: colorScheme.surfaceContainerLow,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 160,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsErrorState extends StatelessWidget {
  const _NotificationsErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.wifiOff, size: 36, color: colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat notifikasi',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            GButton(
              label: 'Coba Lagi',
              variant: GButtonVariant.tonal,
              size: GButtonSize.medium,
              isFullWidth: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  final bool isLoading;
  final Failure? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              error!.message,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
            const SizedBox(height: 8),
            GButton(
              label: 'Muat Ulang',
              variant: GButtonVariant.tonal,
              size: GButtonSize.small,
              isFullWidth: false,
              onPressed: onRetry,
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
