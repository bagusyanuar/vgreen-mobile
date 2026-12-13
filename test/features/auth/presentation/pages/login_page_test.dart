import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_datasource.dart';
import 'package:vgreen_mobile/features/stations/presentation/providers/stations_providers.dart';

void main() {
  Widget buildSubject({Duration mockLatency = Duration.zero}) {
    return ProviderScope(
      overrides: [
        authRemoteDataSourceProvider.overrideWithValue(
          AuthMockDataSourceImpl(latency: mockLatency),
        ),
        dashboardRemoteDataSourceProvider.overrideWithValue(
          const DashboardMockDataSourceImpl(delay: Duration.zero),
        ),
        stationsRemoteDataSourceProvider.overrideWithValue(
          const StationsMockDataSourceImpl(),
        ),
      ],
      child: const MaterialApp(home: LoginPage()),
    );
  }

  testWidgets(
    'LoginPage validates empty fields and toggles password visibility',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      expect(
        find.text(
          'Masuk untuk mulai memetakan dan memantau stasiun charging EV.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ingat saya'), findsOneWidget);
      expect(find.text('Lupa kata sandi?'), findsOneWidget);
      expect(find.text('Belum punya akun?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.eye));
      await tester.pump();

      expect(find.byIcon(LucideIcons.eyeOff), findsOneWidget);
    },
  );

  testWidgets(
    'LoginPage shows error banner when mock credentials are invalid',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'petugas@vgreen.id');
      await tester.enterText(fields.at(1), 'salah123');

      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Email atau kata sandi salah. Gunakan kata sandi 123456 untuk mode mock.',
        ),
        findsOneWidget,
      );
      expect(find.text('Dashboard'), findsNothing);
    },
  );

  testWidgets(
    'LoginPage shows loading indicator and redirects to DashboardPage on success',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildSubject(mockLatency: const Duration(milliseconds: 250)),
      );

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'petugas@vgreen.id');
      await tester.enterText(fields.at(1), '123456');

      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Dashboard'), findsOneWidget);
      expect(find.text('Masuk'), findsNothing);
    },
  );
}
