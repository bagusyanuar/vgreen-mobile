import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';

/// Remote contract for authentication endpoints.
abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  });

  Future<void> logout();
}

/// HTTP implementation of [AuthRemoteDataSource] backed by [ApiClient].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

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
  Future<void> logout() async {
    await _apiClient.post<Object?>('/auth/logout');
  }
}
