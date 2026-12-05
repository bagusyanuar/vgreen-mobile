import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';

void main() {
  test(
    'AuthNotifier transitions from null to AsyncData on mock login',
    () async {
      final container = ProviderContainer(
        overrides: [
          authRemoteDataSourceProvider.overrideWithValue(
            const AuthMockDataSourceImpl(latency: Duration.zero),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(authProvider), const AsyncData<AuthSession?>(null));

      final success = await container
          .read(authProvider.notifier)
          .login(email: 'petugas@vgreen.id', password: '123456');

      expect(success, isTrue);
      final state = container.read(authProvider);
      expect(state.hasValue, isTrue);
      expect(state.value?.user.email, 'petugas@vgreen.id');
    },
  );

  test('AuthNotifier sets AsyncError on invalid mock credentials', () async {
    final container = ProviderContainer(
      overrides: [
        authRemoteDataSourceProvider.overrideWithValue(
          const AuthMockDataSourceImpl(latency: Duration.zero),
        ),
      ],
    );
    addTearDown(container.dispose);

    final success = await container
        .read(authProvider.notifier)
        .login(email: 'petugas@vgreen.id', password: 'wrongpass');

    expect(success, isFalse);
    final state = container.read(authProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<UnauthorizedFailure>());
  });

  test('AuthNotifier resets session to null on logout', () async {
    final container = ProviderContainer(
      overrides: [
        authRemoteDataSourceProvider.overrideWithValue(
          const AuthMockDataSourceImpl(latency: Duration.zero),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(authProvider.notifier)
        .login(email: 'petugas@vgreen.id', password: '123456');
    await container.read(authProvider.notifier).logout();

    expect(container.read(authProvider), const AsyncData<AuthSession?>(null));
  });
}
