import 'package:dio/dio.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';

/// Remote contract for authentication endpoints.
abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  });

  Future<RefreshedTokens?> refreshToken(String refreshToken);

  Future<void> logout();
}

/// HTTP implementation of [AuthRemoteDataSource] backed by [ApiClient].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiClient, {this._refreshDio});

  final ApiClient _apiClient;
  final Dio? _refreshDio;

  @override
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<AuthSessionModel>(
      '/auth/login',
      data: {'email': email, 'password': password},
      fromJsonT: (json) {
        if (json is! Map<String, dynamic>) {
          throw const ParseException(message: 'Data sesi login tidak valid.');
        }
        return AuthSessionModel.fromJson(json);
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ParseException(message: 'Data sesi login kosong.');
    }
    return data;
  }

  @override
  Future<RefreshedTokens?> refreshToken(String refreshToken) async {
    final dio = _refreshDio;
    if (dio == null) return null;

    final response = await dio.post<dynamic>(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) return null;

    final payload = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    final accessToken = payload['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) return null;

    return RefreshedTokens(
      accessToken: accessToken,
      refreshToken: payload['refresh_token'] as String?,
    );
  }

  @override
  Future<void> logout() async {
    await _apiClient.post<Object?>('/auth/logout');
  }
}
