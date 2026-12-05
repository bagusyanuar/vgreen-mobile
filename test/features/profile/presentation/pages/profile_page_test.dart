import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/theme_mode_provider.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/user.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_notifier.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:vgreen_mobile/shared/widgets/g_switch.dart';

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(this._initialSession);

  final AuthSession? _initialSession;
  bool didLogout = false;

  @override
  AuthSession? build() => _initialSession;

  @override
  Future<void> logout() async {
    didLogout = true;
    state = const AsyncData<AuthSession?>(null);
  }
}

void main() {
  const testUser = User(
    id: 'usr-1',
    name: 'Andi Pratama',
    email: 'andi.pratama@vgreen.id',
    role: 'Field Surveyor',
  );
  const testSession = AuthSession(user: testUser, accessToken: 'token-123');

  testWidgets(
    'ProfilePage renders back button, Profil title, user info, version, and no bottom navbar',
    (WidgetTester tester) async {
      final fakeAuth = _FakeAuthNotifier(testSession);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRemoteDataSourceProvider.overrideWithValue(
              AuthMockDataSourceImpl(latency: Duration.zero),
            ),
            authProvider.overrideWith(() => fakeAuth),
          ],
          child: const MaterialApp(home: ProfilePage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.chevronLeft), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      expect(find.byType(DashboardFloatingNavbar), findsNothing);

      expect(find.text('AP'), findsOneWidget);
      expect(find.text('Andi Pratama'), findsOneWidget);
      expect(find.text('andi.pratama@vgreen.id'), findsOneWidget);
      expect(find.text('Field Surveyor'), findsOneWidget);
      expect(find.text(ProfilePage.defaultAppVersion), findsOneWidget);
    },
  );

  testWidgets('ProfilePage toggles light and dark theme mode', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authRemoteDataSourceProvider.overrideWithValue(
          AuthMockDataSourceImpl(latency: Duration.zero),
        ),
        authProvider.overrideWith(() => _FakeAuthNotifier(testSession)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(find.text('Nonaktif (Light Mode)'), findsOneWidget);

    await tester.tap(find.byType(GSwitch));
    await tester.pumpAndSettle();

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(find.text('Aktif (Dark Mode)'), findsOneWidget);

    await tester.tap(find.byType(GSwitch));
    await tester.pumpAndSettle();

    expect(container.read(themeModeProvider), ThemeMode.light);
  });

  testWidgets('ProfilePage logs out and navigates to LoginPage', (
    WidgetTester tester,
  ) async {
    final fakeAuth = _FakeAuthNotifier(testSession);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRemoteDataSourceProvider.overrideWithValue(
            AuthMockDataSourceImpl(latency: Duration.zero),
          ),
          authProvider.overrideWith(() => fakeAuth),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(fakeAuth.didLogout, isTrue);
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
