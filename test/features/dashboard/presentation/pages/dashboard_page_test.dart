import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_loading_skeleton.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_page.dart';
import 'package:vgreen_mobile/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:vgreen_mobile/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:vgreen_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_datasource.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';
import 'package:vgreen_mobile/features/stations/presentation/pages/stations_page.dart';
import 'package:vgreen_mobile/features/stations/presentation/providers/stations_providers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildSubject({Duration dashboardDelay = Duration.zero}) {
    return ProviderScope(
      overrides: [
        authRemoteDataSourceProvider.overrideWithValue(
          const AuthMockDataSourceImpl(latency: Duration.zero),
        ),
        stationsRemoteDataSourceProvider.overrideWithValue(
          const StationsMockDataSourceImpl(),
        ),
        notificationsRemoteDataSourceProvider.overrideWithValue(
          const NotificationsMockDataSourceImpl(),
        ),
        dashboardRemoteDataSourceProvider.overrideWith(
          (ref) => DashboardMockDataSourceImpl(
            delay: ref.watch(dashboardMockDelayProvider),
          ),
        ),
        dashboardMockDelayProvider.overrideWithValue(dashboardDelay),
      ],
      child: const MaterialApp(home: DashboardPage()),
    );
  }

  testWidgets(
    'DashboardPage shows skeleton while loading and renders content after delay',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildSubject(dashboardDelay: const Duration(milliseconds: 400)),
      );

      expect(find.byType(DashboardLoadingSkeleton), findsOneWidget);
      expect(find.text('Total Stasiun'), findsNothing);

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(find.byType(DashboardLoadingSkeleton), findsNothing);
      expect(find.text('Total Stasiun'), findsOneWidget);
      expect(find.text('Antrian Target'), findsOneWidget);
    },
  );

  testWidgets(
    'DashboardPage renders greeting navbar, Bento sections, and 5-tab floating dock',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();

      expect(find.text('Hai,'), findsOneWidget);
      expect(find.text('Petugas Lapangan'), findsOneWidget);
      expect(find.text('VG'), findsOneWidget);
      expect(find.byKey(const Key('avatar_online_indicator')), findsOneWidget);
      expect(find.byIcon(LucideIcons.bell), findsOneWidget);

      expect(find.text('PENUGASAN AKTIF'), findsNothing);
      expect(find.text('Mulai Survey'), findsNothing);
      expect(find.text('Total Stasiun'), findsOneWidget);
      expect(find.text('Go Live'), findsOneWidget);
      expect(find.text('On Site'), findsOneWidget);
      expect(find.text('On Hold'), findsOneWidget);
      expect(find.text('Antrian Target'), findsOneWidget);
      expect(find.text('3 Titik'), findsOneWidget);
      expect(find.text('Belum dimonitor'), findsAtLeastNWidgets(1));
      expect(find.text('VGreen Hub Senopati #04'), findsOneWidget);

      expect(find.byIcon(LucideIcons.home), findsOneWidget);
      expect(find.byIcon(LucideIcons.mapPin), findsAtLeastNWidgets(1));
      expect(find.byIcon(LucideIcons.activity), findsOneWidget);
      expect(find.byIcon(LucideIcons.car), findsAtLeastNWidgets(1));
      expect(find.byIcon(LucideIcons.user), findsOneWidget);
      expect(find.byTooltip('Dashboard'), findsOneWidget);
      expect(find.byTooltip('Peta'), findsNothing);
      expect(find.byTooltip('Monitoring'), findsOneWidget);
      expect(find.byTooltip('Stasiun'), findsOneWidget);
      expect(find.byTooltip('Profile'), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);
    },
  );

  testWidgets(
    'DashboardPage pushes full-screen StationsPage and switches shell tabs',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();

      await tester.tap(find.text('VG'));
      await tester.pumpAndSettle();
      expect(find.text('Keluar'), findsNothing);

      await tester.tap(find.byTooltip('Stasiun'));
      await tester.pumpAndSettle();
      expect(find.byType(StationsPage), findsOneWidget);
      expect(find.byTooltip('Dashboard'), findsNothing);

      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(find.byType(StationsPage), findsNothing);
      expect(find.byTooltip('Dashboard'), findsOneWidget);

      await tester.tap(find.byTooltip('Monitoring'));
      await tester.pumpAndSettle();
      expect(find.byType(MonitoringPage), findsOneWidget);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(MonitoringPage), findsNothing);

      await tester.tap(find.byTooltip('Dashboard'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lihat semua'));
      await tester.pumpAndSettle();
      expect(find.byType(MonitoringPage), findsOneWidget);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(MonitoringPage), findsNothing);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

      await tester.ensureVisible(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Masuk untuk mulai memetakan dan memantau stasiun charging EV.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'DashboardPage renders cleanly without overflow on narrow Android screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'DashboardPage renders station Bento counts from stationStatusSummaryProvider',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRemoteDataSourceProvider.overrideWithValue(
              const AuthMockDataSourceImpl(latency: Duration.zero),
            ),
            dashboardRemoteDataSourceProvider.overrideWithValue(
              const DashboardMockDataSourceImpl(delay: Duration.zero),
            ),
            dashboardMockDelayProvider.overrideWithValue(Duration.zero),
            stationStatusSummaryProvider.overrideWith(
              (ref) async => const StationStatusCounts(
                total: 42,
                live: 25,
                inProgress: 11,
                onHold: 6,
              ),
            ),
          ],
          child: const MaterialApp(home: DashboardPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('42'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
    },
  );
}
