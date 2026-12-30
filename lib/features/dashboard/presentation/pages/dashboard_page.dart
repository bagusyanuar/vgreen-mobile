import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/core/notifications/fcm_service.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_loading_skeleton.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_station_queue_section.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_status_bento_section.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_top_navbar.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_detail_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:vgreen_mobile/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:vgreen_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';
import 'package:vgreen_mobile/features/stations/presentation/pages/stations_page.dart';
import 'package:vgreen_mobile/features/stations/presentation/providers/stations_providers.dart';

/// Main shell page hosting the greeting top navbar, shell tabs, and the
/// floating bottom navigation dock.
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  static final ScheduleSessionsQuery _dashboardQueueQuery =
      ScheduleSessionsQuery(status: ScheduleSessionStatus.waiting, perPage: 5);

  int _currentIndex = 0;
  StreamSubscription<FcmNotificationPayload>? _fcmForegroundSub;

  @override
  void initState() {
    super.initState();
    _fcmForegroundSub = ref
        .read(fcmServiceProvider)
        .onForegroundMessage
        .listen(_handleForegroundNotification);
  }

  void _handleForegroundNotification(FcmNotificationPayload payload) {
    if (!mounted) return;
    if (payload.type == 'schedule_assigned' ||
        payload.type.startsWith('inspection_')) {
      ref.invalidate(dashboardSchedulesProvider);
      ref.invalidate(scheduleSessionsProvider);
      ref.invalidate(scheduleSessionsFeedProvider);
    }
    if (payload.type == 'station_assigned') {
      ref.invalidate(stationStatusSummaryProvider);
      ref.invalidate(dashboardSchedulesProvider);
      ref.invalidate(scheduleSessionsProvider);
      ref.invalidate(scheduleSessionsFeedProvider);
    }
  }

  @override
  void dispose() {
    unawaited(_fcmForegroundSub?.cancel());
    super.dispose();
  }

  void _openStationsPage({StationStatus? initialStatus}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StationsPage(initialStatus: initialStatus),
      ),
    );
  }

  void _openMonitoringPage() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const MonitoringPage()));
  }

  void _openProfilePage() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ProfilePage()));
  }

  void _openStationSurveyPreview(StationTask station) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MonitoringDetailPage(station: station),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final queueAsync = ref.watch(
      scheduleSessionsProvider(_dashboardQueueQuery),
    );
    final stationStatusAsync = ref.watch(stationStatusSummaryProvider);
    final user = switch (authState) {
      AsyncData<AuthSession?>(:final value) => value?.user,
      _ => null,
    };

    final unreadNotifications =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                DashboardTopNavbar(
                  user: user,
                  hasUnreadNotifications: unreadNotifications > 0,
                  onNotificationTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificationsPage(),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: IndexedStack(
                    index: _currentIndex,
                    children: [
                      _DashboardHomeContent(
                        queueAsync: queueAsync,
                        stationStatusAsync: stationStatusAsync,
                        onRetry: () {
                          ref.invalidate(
                            scheduleSessionsProvider(_dashboardQueueQuery),
                          );
                          ref.invalidate(stationStatusSummaryProvider);
                        },
                        onRefresh: () async {
                          ref.invalidate(
                            scheduleSessionsProvider(_dashboardQueueQuery),
                          );
                          ref.invalidate(dashboardSchedulesProvider);
                          ref.invalidate(scheduleSessionsFeedProvider);
                          ref.invalidate(stationStatusSummaryProvider);
                          await Future.wait([
                            ref.read(
                              scheduleSessionsProvider(_dashboardQueueQuery)
                                  .future,
                            ),
                            ref.read(stationStatusSummaryProvider.future),
                          ]);
                        },
                        onOpenMonitoring: _openMonitoringPage,
                        onOpenStations: _openStationsPage,
                        onOpenLiveStations: () => _openStationsPage(
                          initialStatus: StationStatus.live,
                        ),
                        onOpenInProgressStations: () => _openStationsPage(
                          initialStatus: StationStatus.inProgress,
                        ),
                        onOpenSurveyStations: () => _openStationsPage(
                          initialStatus: StationStatus.survey,
                        ),
                        onStationTap: _openStationSurveyPreview,
                      ),
                      const SizedBox.shrink(),
                      const SizedBox.shrink(),
                      const SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DashboardFloatingNavbar(
              currentIndex: _currentIndex,
              onTap: (index) {
                if (index == 1) {
                  _openMonitoringPage();
                  return;
                }
                if (index == 2) {
                  _openStationsPage();
                  return;
                }
                if (index == 3) {
                  _openProfilePage();
                  return;
                }
                setState(() => _currentIndex = index);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHomeContent extends StatelessWidget {
  const _DashboardHomeContent({
    required this.queueAsync,
    required this.stationStatusAsync,
    required this.onRetry,
    required this.onRefresh,
    required this.onOpenMonitoring,
    required this.onOpenStations,
    required this.onOpenLiveStations,
    required this.onOpenInProgressStations,
    required this.onOpenSurveyStations,
    required this.onStationTap,
  });

  final AsyncValue<ScheduleSessionPage> queueAsync;
  final AsyncValue<StationStatusCounts> stationStatusAsync;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenMonitoring;
  final VoidCallback onOpenStations;
  final VoidCallback onOpenLiveStations;
  final VoidCallback onOpenInProgressStations;
  final VoidCallback onOpenSurveyStations;
  final ValueChanged<StationTask> onStationTap;

  @override
  Widget build(BuildContext context) {
    if (queueAsync.isLoading || stationStatusAsync.isLoading) {
      return const DashboardLoadingSkeleton();
    }
    if (queueAsync.hasError || stationStatusAsync.hasError) {
      return DashboardErrorView(onRetry: onRetry);
    }

    final sessionPage = queueAsync.value;
    final stationCounts = stationStatusAsync.value;
    if (sessionPage == null || stationCounts == null) {
      return const DashboardLoadingSkeleton();
    }

    final queueTasks = sessionPage.items
        .map((item) => item.task)
        .toList(growable: false);

    final summary = DashboardSummary(
      completedCount: sessionPage.counts.approved,
      totalAssignedCount: sessionPage.counts.all,
      newFromAdminCount: sessionPage.counts.waiting,
      totalStationsCount: stationCounts.total,
      liveStationsCount: stationCounts.live,
      inProgressStationsCount: stationCounts.inProgress,
      surveyStationsCount: stationCounts.onHold,
      priorityStation: queueTasks.isNotEmpty
          ? queueTasks.first
          : StationTask(
              id: '',
              code: '',
              name: '',
              address: '',
              vehicleType: StationVehicleType.car,
              status: StationSurveyStatus.needsSurvey,
              hasPhotoDocumentation: false,
              scheduledDate: DateTime.now(),
            ),
      upcomingStationCodes: const [],
    );

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: _DashboardHomeTab(
        summary: summary,
        stations: queueTasks,
        waitingCount: sessionPage.counts.waiting,
        onOpenMonitoring: onOpenMonitoring,
        onOpenStations: onOpenStations,
        onOpenLiveStations: onOpenLiveStations,
        onOpenInProgressStations: onOpenInProgressStations,
        onOpenSurveyStations: onOpenSurveyStations,
        onStationTap: onStationTap,
      ),
    );
  }
}

class _DashboardHomeTab extends StatelessWidget {
  const _DashboardHomeTab({
    required this.summary,
    required this.stations,
    required this.waitingCount,
    required this.onOpenMonitoring,
    required this.onOpenStations,
    required this.onOpenLiveStations,
    required this.onOpenInProgressStations,
    required this.onOpenSurveyStations,
    required this.onStationTap,
  });

  final DashboardSummary summary;
  final List<StationTask> stations;
  final int waitingCount;
  final VoidCallback onOpenMonitoring;
  final VoidCallback onOpenStations;
  final VoidCallback onOpenLiveStations;
  final VoidCallback onOpenInProgressStations;
  final VoidCallback onOpenSurveyStations;
  final ValueChanged<StationTask> onStationTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        BentoTokens.screenPadding,
        8,
        BentoTokens.screenPadding,
        108,
      ),
      children: [
        DashboardStatusBentoSection(
          summary: summary,
          onTotalStationsTap: onOpenStations,
          onLiveTap: onOpenLiveStations,
          onInProgressTap: onOpenInProgressStations,
          onSurveyTap: onOpenSurveyStations,
        ),
        const SizedBox(height: 20),
        DashboardStationQueueSection(
          stations: stations,
          totalCount: waitingCount,
          onStationTap: onStationTap,
          onSeeAllTap: onOpenMonitoring,
        ),
      ],
    );
  }
}
