import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/mappers/auth_session_mapper.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/repositories/auth_repository.dart';

/// Concrete [AuthRepository] bridging [AuthRemoteDataSource] and [TokenStorage].
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._tokenStorage,
  });

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final model = await _remoteDataSource.login(
        email: email,
        password: password,
      );
      final session = model.toEntity();

      if (session.accessToken.isNotEmpty) {
        await _tokenStorage.saveTokens(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
        );
      }

      return Success(session);
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<AuthSession>> restoreSession() async {
    try {
      final storedAccessToken = await _tokenStorage.getAccessToken();
      if (storedAccessToken == null || storedAccessToken.isEmpty) {
        return const Err(UnauthorizedFailure(message: 'Sesi tidak ditemukan.'));
      }

      final userModel = await _remoteDataSource.getMe();
      final latestAccessToken =
          await _tokenStorage.getAccessToken() ?? storedAccessToken;
      final latestRefreshToken = await _tokenStorage.getRefreshToken();

      return Success(
        AuthSession(
          user: userModel.toEntity(),
          accessToken: latestAccessToken,
          refreshToken: latestRefreshToken,
        ),
      );
    } catch (error) {
      final failure = HttpErrorMapper.toFailure(error);
      if (failure is UnauthorizedFailure ||
          (failure is ForbiddenFailure &&
              (failure.code == 'account_inactive' ||
                  failure.code == 'role_not_allowed'))) {
        await _tokenStorage.clearTokens();
      }
      return Err(failure);
    }
  }

  @override
  Future<Result<void>> logout({String? deviceToken}) async {
    try {
      await _remoteDataSource.logout(deviceToken: deviceToken);
      await _tokenStorage.clearTokens();
      return const Success(null);
    } catch (error) {
      await _tokenStorage.clearTokens();
      return Err(HttpErrorMapper.toFailure(error));
    }
  }
}
