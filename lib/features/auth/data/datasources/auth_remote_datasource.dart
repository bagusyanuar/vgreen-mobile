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
    String? deviceName,
  });

  Future<AuthSessionModel?> refreshToken(String refreshToken);

  Future<AuthUserModel> getMe();

  Future<void> logout({String? deviceToken});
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
    String? deviceName,
  }) async {
    final payload = <String, dynamic>{'email': email, 'password': password};
    final trimmedDevice = deviceName?.trim();
    if (trimmedDevice != null && trimmedDevice.isNotEmpty) {
      payload['device_name'] = trimmedDevice;
    }

    final response = await _apiClient.post<AuthSessionModel>(
      '/auth/login',
      data: payload,
      options: Options(extra: const {AuthInterceptor.skipAuthKey: true}),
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
  Future<AuthSessionModel?> refreshToken(String refreshToken) async {
    final dio = _refreshDio;
    if (dio == null) return null;

    final response = await ApiClient(dio).post<AuthSessionModel>(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
      fromJsonT: (json) {
        if (json is! Map<String, dynamic>) {
          throw const ParseException(
            message: 'Data refresh token tidak valid.',
          );
        }
        return AuthSessionModel.fromJson(json);
      },
    );
    return response.data;
  }

  @override
  Future<AuthUserModel> getMe() async {
    final response = await _apiClient.get<AuthUserModel>(
      '/auth/me',
      fromJsonT: (json) {
        if (json is! Map<String, dynamic>) {
          throw const ParseException(
            message: 'Data profil pengguna tidak valid.',
          );
        }
        return AuthUserModel.fromJson(json);
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ParseException(message: 'Data profil pengguna kosong.');
    }
    return data;
  }

  @override
  Future<void> logout({String? deviceToken}) async {
    final trimmedToken = deviceToken?.trim();
    final payload = (trimmedToken != null && trimmedToken.isNotEmpty)
        ? <String, dynamic>{'device_token': trimmedToken}
        : null;
    await _apiClient.post<Object?>('/auth/logout', data: payload);
  }
}
