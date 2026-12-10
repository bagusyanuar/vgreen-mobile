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
  Future<Result<void>> logout() async {
    try {
      await _remoteDataSource.logout();
      await _tokenStorage.clearTokens();
      return const Success(null);
    } catch (error) {
      await _tokenStorage.clearTokens();
      return Err(HttpErrorMapper.toFailure(error));
    }
  }
}
