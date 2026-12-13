import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_mock_datasource.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/onboarding/data/onboarding_storage.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_datasource.dart';
import 'package:vgreen_mobile/features/stations/presentation/providers/stations_providers.dart';
import 'package:vgreen_mobile/main.dart';

class _FakeOnboardingStorage implements OnboardingStorage {
  _FakeOnboardingStorage({this.seen = false});

  bool seen;

  @override
  Future<bool> hasSeenOnboarding() async => seen;

  @override
  Future<void> markOnboardingSeen() async {
    seen = true;
  }
}

void main() {
  testWidgets(
    'VGreenApp flows from SplashPage to OnboardingPage then LoginPage',
    (WidgetTester tester) async {
      final onboardingStorage = _FakeOnboardingStorage(seen: false);
      final tokenStorage = InMemoryTokenStorage();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingStorageProvider.overrideWithValue(onboardingStorage),
            tokenStorageProvider.overrideWithValue(tokenStorage),
            authRemoteDataSourceProvider.overrideWithValue(
              const AuthMockDataSourceImpl(latency: Duration.zero),
            ),
            stationsRemoteDataSourceProvider.overrideWithValue(
              const StationsMockDataSourceImpl(),
            ),
            dashboardRemoteDataSourceProvider.overrideWithValue(
              const DashboardMockDataSourceImpl(delay: Duration.zero),
            ),
          ],
          child: const VGreenApp(),
        ),
      );

      expect(find.text('vgreen'), findsOneWidget);
      expect(find.text('EV Charging Survey'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2200));
      await tester.pumpAndSettle();

      expect(find.text('Pemetaan Lokasi EV'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);

      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      expect(onboardingStorage.seen, isTrue);
      expect(
        find.text(
          'Masuk untuk mulai memetakan dan memantau stasiun charging EV.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ingat saya'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
    },
  );

  testWidgets(
    'VGreenApp skips OnboardingPage when already seen and opens LoginPage',
    (WidgetTester tester) async {
      final onboardingStorage = _FakeOnboardingStorage(seen: true);
      final tokenStorage = InMemoryTokenStorage();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingStorageProvider.overrideWithValue(onboardingStorage),
            tokenStorageProvider.overrideWithValue(tokenStorage),
            authRemoteDataSourceProvider.overrideWithValue(
              const AuthMockDataSourceImpl(latency: Duration.zero),
            ),
            stationsRemoteDataSourceProvider.overrideWithValue(
              const StationsMockDataSourceImpl(),
            ),
            dashboardRemoteDataSourceProvider.overrideWithValue(
              const DashboardMockDataSourceImpl(delay: Duration.zero),
            ),
          ],
          child: const VGreenApp(),
        ),
      );

      await tester.pump(const Duration(milliseconds: 2200));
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
    'VGreenApp opens DashboardPage directly when token exists and redirects on session expiry',
    (WidgetTester tester) async {
      final onboardingStorage = _FakeOnboardingStorage(seen: true);
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveTokens(
        accessToken: 'valid-token',
        refreshToken: 'refresh-token',
      );

      final container = ProviderContainer(
        overrides: [
          onboardingStorageProvider.overrideWithValue(onboardingStorage),
          tokenStorageProvider.overrideWithValue(tokenStorage),
          authRemoteDataSourceProvider.overrideWithValue(
            const AuthMockDataSourceImpl(latency: Duration.zero),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const VGreenApp(),
        ),
      );

      await tester.pump(const Duration(milliseconds: 2200));
      await tester.pumpAndSettle();

      // Should land on DashboardPage (has navigation bar / dashboard content)
      expect(find.text('Ingat saya'), findsNothing);

      // Simulate session expiration from AuthInterceptor
      await container.read(authProvider.notifier).expireSession();
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Masuk untuk mulai memetakan dan memantau stasiun charging EV.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Sesi kamu telah berakhir. Silakan masuk kembali.'),
        findsOneWidget,
      );
    },
  );
}
