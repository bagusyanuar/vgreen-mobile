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
    String? deviceName,
  }) {
    throw const ApiException(
      statusCode: 401,
      message: 'Kredensial tidak valid',
    );
  }

  @override
  Future<AuthSessionModel?> refreshToken(String refreshToken) async => null;

  @override
  Future<AuthUserModel> getMe() {
    throw const ApiException(
      statusCode: 401,
      code: 'unauthenticated',
      message: 'Sesi tidak valid',
    );
  }

  @override
  Future<void> logout({String? deviceToken}) async {}
}

class _OfflineGetMeDataSource extends AuthMockDataSourceImpl {
  const _OfflineGetMeDataSource() : super(latency: Duration.zero);

  @override
  Future<AuthUserModel> getMe() {
    throw const NetworkException(message: 'Koneksi terputus', isTimeout: true);
  }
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

  test(
    'AuthRepositoryImpl.restoreSession hydrates session from getMe',
    () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveTokens(
        accessToken: 'stored-access',
        refreshToken: 'stored-refresh',
      );
      final repository = AuthRepositoryImpl(
        remoteDataSource: const AuthMockDataSourceImpl(latency: Duration.zero),
        tokenStorage: tokenStorage,
      );

      final result = await repository.restoreSession();

      expect(result.isSuccess, isTrue);
      final session = (result as Success<AuthSession>).value;
      expect(session.user.email, 'petugas@vgreen.id');
      expect(session.user.role, 'Vendor Lapangan');
      expect(session.accessToken, 'stored-access');
      expect(session.refreshToken, 'stored-refresh');
    },
  );

  test(
    'AuthRepositoryImpl.restoreSession clears tokens on 401 unauthenticated',
    () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveTokens(
        accessToken: 'expired-access',
        refreshToken: 'expired-refresh',
      );
      final repository = AuthRepositoryImpl(
        remoteDataSource: _ThrowingAuthDataSource(),
        tokenStorage: tokenStorage,
      );

      final result = await repository.restoreSession();

      expect(result.isFailure, isTrue);
      expect((result as Err<AuthSession>).failure, isA<UnauthorizedFailure>());
      expect(await tokenStorage.getAccessToken(), isNull);
      expect(await tokenStorage.getRefreshToken(), isNull);
    },
  );

  test(
    'AuthRepositoryImpl.restoreSession preserves tokens on NetworkFailure',
    () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveTokens(
        accessToken: 'offline-access',
        refreshToken: 'offline-refresh',
      );
      final repository = AuthRepositoryImpl(
        remoteDataSource: const _OfflineGetMeDataSource(),
        tokenStorage: tokenStorage,
      );

      final result = await repository.restoreSession();

      expect(result.isFailure, isTrue);
      expect((result as Err<AuthSession>).failure, isA<NetworkFailure>());
      expect(await tokenStorage.getAccessToken(), 'offline-access');
      expect(await tokenStorage.getRefreshToken(), 'offline-refresh');
    },
  );
}
