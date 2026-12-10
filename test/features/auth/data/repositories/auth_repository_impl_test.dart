import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:vgreen_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';

class _ThrowingAuthDataSource implements AuthRemoteDataSource {
  @override
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) {
    throw const ApiException(
      statusCode: 401,
      message: 'Kredensial tidak valid',
    );
  }

  @override
  Future<RefreshedTokens?> refreshToken(String refreshToken) async => null;

  @override
  Future<void> logout() async {}
}

void main() {
  test(
    'AuthRepositoryImpl saves tokens and returns session on success',
    () async {
      final tokenStorage = InMemoryTokenStorage();
      final repository = AuthRepositoryImpl(
        remoteDataSource: const AuthMockDataSourceImpl(latency: Duration.zero),
        tokenStorage: tokenStorage,
      );

      final result = await repository.login(
        email: 'petugas@vgreen.id',
        password: '123456',
        rememberMe: true,
      );

      expect(result.isSuccess, isTrue);
      final session = (result as Success<AuthSession>).value;
      expect(session.user.email, 'petugas@vgreen.id');
      expect(await tokenStorage.getAccessToken(), session.accessToken);
      expect(await tokenStorage.getRefreshToken(), session.refreshToken);
    },
  );

  test(
    'AuthRepositoryImpl persists refreshToken even when rememberMe is false',
    () async {
      final tokenStorage = InMemoryTokenStorage();
      final repository = AuthRepositoryImpl(
        remoteDataSource: const AuthMockDataSourceImpl(latency: Duration.zero),
        tokenStorage: tokenStorage,
      );

      final result = await repository.login(
        email: 'petugas@vgreen.id',
        password: '123456',
        rememberMe: false,
      );

      final session = (result as Success<AuthSession>).value;
      expect(await tokenStorage.getAccessToken(), session.accessToken);
      expect(await tokenStorage.getRefreshToken(), session.refreshToken);
    },
  );

  test('AuthRepositoryImpl maps ApiException to UnauthorizedFailure', () async {
    final tokenStorage = InMemoryTokenStorage();
    final repository = AuthRepositoryImpl(
      remoteDataSource: _ThrowingAuthDataSource(),
      tokenStorage: tokenStorage,
    );

    final result = await repository.login(
      email: 'petugas@vgreen.id',
      password: 'wrong',
    );

    expect(result.isFailure, isTrue);
    final failure = (result as Err<AuthSession>).failure;
    expect(failure, isA<UnauthorizedFailure>());
    expect(failure.message, 'Kredensial tidak valid');
  });

  test('AuthRepositoryImpl clears tokens on logout', () async {
    final tokenStorage = InMemoryTokenStorage();
    final repository = AuthRepositoryImpl(
      remoteDataSource: const AuthMockDataSourceImpl(latency: Duration.zero),
      tokenStorage: tokenStorage,
    );

    await repository.login(
      email: 'petugas@vgreen.id',
      password: '123456',
      rememberMe: true,
    );
    await repository.logout();

    expect(await tokenStorage.getAccessToken(), isNull);
    expect(await tokenStorage.getRefreshToken(), isNull);
  });
}
