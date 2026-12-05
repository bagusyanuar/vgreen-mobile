import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:vgreen_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:vgreen_mobile/features/stations/presentation/pages/stations_page.dart';

void main() {
  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        authRemoteDataSourceProvider.overrideWithValue(
          const AuthMockDataSourceImpl(latency: Duration.zero),
        ),
      ],
      child: const MaterialApp(home: DashboardPage()),
    );
  }

  testWidgets(
    'DashboardPage renders greeting navbar, Bento sections, and 5-tab floating dock',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.text('Hai,'), findsOneWidget);
      expect(find.text('Petugas Lapangan'), findsOneWidget);
      expect(find.text('VG'), findsOneWidget);
      expect(find.byKey(const Key('avatar_online_indicator')), findsOneWidget);
      expect(find.byIcon(LucideIcons.bell), findsOneWidget);

      expect(find.text('PENUGASAN AKTIF'), findsOneWidget);
      expect(find.text('Mulai Survey'), findsOneWidget);
      expect(find.text('Total Stasiun'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Survei'), findsOneWidget);
      expect(find.text('Antrean Stasiun'), findsOneWidget);
      expect(find.text('SPKLU Kemang Raya Selatan'), findsOneWidget);

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Peta'), findsNWidgets(2));
      expect(find.text('Stasiun'), findsOneWidget);
      expect(find.byIcon(LucideIcons.car), findsOneWidget);
      expect(find.text('Survey'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    },
  );

  testWidgets(
    'DashboardPage pushes full-screen StationsPage and switches shell tabs',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('VG'));
      await tester.pumpAndSettle();
      expect(find.text('Keluar'), findsNothing);

      await tester.tap(find.text('Stasiun'));
      await tester.pumpAndSettle();
      expect(find.byType(StationsPage), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);

      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(find.byType(StationsPage), findsNothing);
      expect(find.text('Dashboard'), findsOneWidget);

      await tester.tap(find.text('Peta').first);
      await tester.pumpAndSettle();
      expect(find.text('Halaman Peta'), findsOneWidget);

      await tester.tap(find.text('Survey'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman Survey'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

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
}
