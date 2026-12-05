import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_data.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_hero_section.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_station_queue_section.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_status_bento_section.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_top_navbar.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';

/// Main shell page hosting the greeting top navbar, 5 tabs, and the
/// floating bottom navigation dock.
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  int _currentIndex = 0;

  Future<void> _handleLogout() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _openStationSurveyPreview(StationTask station) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka form survey & foto untuk ${station.name}.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final user = switch (authState) {
      AsyncData<AuthSession?>(:final value) => value?.user,
      _ => null,
    };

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
                  onNotificationTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Belum ada notifikasi baru.'),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: IndexedStack(
                    index: _currentIndex,
                    children: [
                      _DashboardHomeTab(
                        summary: DashboardMockData.summary,
                        stations: DashboardMockData.stations,
                        onStartSurvey: () => _openStationSurveyPreview(
                          DashboardMockData.summary.priorityStation,
                        ),
                        onOpenMap: () => setState(() => _currentIndex = 1),
                        onOpenStations: () => setState(() => _currentIndex = 2),
                        onOpenSurveyList: () =>
                            setState(() => _currentIndex = 3),
                        onStationTap: _openStationSurveyPreview,
                      ),
                      const _TabPlaceholder(title: 'Halaman Peta'),
                      const _TabPlaceholder(title: 'Halaman Stasiun'),
                      const _TabPlaceholder(title: 'Halaman Survey'),
                      _ProfileTabPlaceholder(onLogout: _handleLogout),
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
              onTap: (index) => setState(() => _currentIndex = index),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHomeTab extends StatelessWidget {
  const _DashboardHomeTab({
    required this.summary,
    required this.stations,
    required this.onStartSurvey,
    required this.onOpenMap,
    required this.onOpenStations,
    required this.onOpenSurveyList,
    required this.onStationTap,
  });

  final DashboardSummary summary;
  final List<StationTask> stations;
  final VoidCallback onStartSurvey;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenStations;
  final VoidCallback onOpenSurveyList;
  final ValueChanged<StationTask> onStationTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BentoTokens.screenPadding,
        8,
        BentoTokens.screenPadding,
        108,
      ),
      children: [
        DashboardHeroSection(
          summary: summary,
          onStartSurvey: onStartSurvey,
          onOpenMap: onOpenMap,
        ),
        const SizedBox(height: BentoTokens.gridGap + 4),
        DashboardStatusBentoSection(
          summary: summary,
          onNeedsSurveyTap: onOpenSurveyList,
          onNeedsRevisionTap: onOpenSurveyList,
          onPendingReviewTap: onOpenSurveyList,
        ),
        const SizedBox(height: 20),
        DashboardStationQueueSection(
          stations: stations,
          onStationTap: onStationTap,
          onSeeAllTap: onOpenStations,
        ),
      ],
    );
  }
}

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 88),
      child: Center(
        child: Text(
          title,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _ProfileTabPlaceholder extends StatelessWidget {
  const _ProfileTabPlaceholder({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Halaman Profile',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            GButton(
              label: 'Keluar',
              variant: GButtonVariant.outlined,
              size: GButtonSize.medium,
              isFullWidth: false,
              leading: Icon(
                LucideIcons.logOut,
                size: 18,
                color: colorScheme.error,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                side: BorderSide(
                  color: colorScheme.error.withValues(alpha: 0.35),
                ),
              ),
              onPressed: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}
