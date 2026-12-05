import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/pages/dashboard_page.dart';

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
    'DashboardPage renders greeting top navbar and 4-item floating bottom navbar',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.text('VGreen'), findsNothing);
      expect(find.text('Hai,'), findsOneWidget);
      expect(find.text('Petugas Lapangan'), findsOneWidget);
      expect(find.text('VG'), findsOneWidget);
      expect(find.byKey(const Key('avatar_online_indicator')), findsOneWidget);
      expect(find.byIcon(LucideIcons.bell), findsOneWidget);

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Peta'), findsOneWidget);
      expect(find.text('Survey'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Halaman Dashboard'), findsOneWidget);
    },
  );

  testWidgets(
    'DashboardPage avatar tap has no event and bottom navbar switches tabs',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('VG'));
      await tester.pumpAndSettle();
      expect(find.text('Keluar'), findsNothing);

      await tester.tap(find.text('Peta'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman Peta'), findsOneWidget);

      await tester.tap(find.text('Survey'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman Survey'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman Profile'), findsOneWidget);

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
}
