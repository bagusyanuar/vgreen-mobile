import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';

class _OfflineAuthMockDataSource extends AuthMockDataSourceImpl {
  const _OfflineAuthMockDataSource() : super(latency: Duration.zero);

  @override
  Future<AuthUserModel> getMe() {
    throw const NetworkException(message: 'Offline');
  }
}

class _UnauthorizedAuthMockDataSource extends AuthMockDataSourceImpl {
  const _UnauthorizedAuthMockDataSource() : super(latency: Duration.zero);

  @override
  Future<AuthUserModel> getMe() {
    throw const ApiException(
      statusCode: 401,
      code: 'unauthenticated',
      message: 'Token kedaluwarsa',
    );
  }
}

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

  test(
    'AuthNotifier.restoreSession hydrates authProvider on valid token',
    () async {
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(accessToken: 'valid-token', refreshToken: 'ref');
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRemoteDataSourceProvider.overrideWithValue(
            const AuthMockDataSourceImpl(latency: Duration.zero),
          ),
        ],
      );
      addTearDown(container.dispose);

      final restored = await container
          .read(authProvider.notifier)
          .restoreSession();

      expect(restored, isTrue);
      expect(
        container.read(authProvider).value?.user.email,
        'petugas@vgreen.id',
      );
    },
  );

  test(
    'AuthNotifier.restoreSession keeps offline flow on NetworkException',
    () async {
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(accessToken: 'valid-token', refreshToken: 'ref');
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRemoteDataSourceProvider.overrideWithValue(
            const _OfflineAuthMockDataSource(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final restored = await container
          .read(authProvider.notifier)
          .restoreSession();

      expect(restored, isTrue);
      expect(await storage.getAccessToken(), 'valid-token');
    },
  );

  test(
    'AuthNotifier.restoreSession returns false on 401 unauthenticated',
    () async {
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(
        accessToken: 'expired-token',
        refreshToken: 'ref',
      );
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRemoteDataSourceProvider.overrideWithValue(
            const _UnauthorizedAuthMockDataSource(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final restored = await container
          .read(authProvider.notifier)
          .restoreSession();

      expect(restored, isFalse);
      expect(container.read(authProvider), const AsyncData<AuthSession?>(null));
      expect(await storage.getAccessToken(), isNull);
    },
  );
}
