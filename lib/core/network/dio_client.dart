import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/api_response.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';

/// Network configuration read from compile-time `--dart-define` values.
abstract final class AppNetworkConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}

/// Token storage provider (overridden with [SecureTokenStorage] in `main()`).
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return InMemoryTokenStorage();
});

/// Unauthenticated [Dio] instance for auth refresh calls so failures do not
/// re-enter [AuthInterceptor].
final unauthenticatedDioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: AppNetworkConfig.baseUrl,
      connectTimeout: AppNetworkConfig.connectTimeout,
      receiveTimeout: AppNetworkConfig.receiveTimeout,
      sendTimeout: AppNetworkConfig.sendTimeout,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
});

/// Optional refresh-token callback provider, overridden by the auth feature.
final refreshTokenCallbackProvider = Provider<RefreshTokenCallback?>((ref) {
  return null;
});

/// Optional session-expired callback provider, overridden by app/auth state.
final sessionExpiredCallbackProvider = Provider<SessionExpiredCallback?>((ref) {
  return null;
});

/// Shared [Dio] instance provider with [AuthInterceptor] attached.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppNetworkConfig.baseUrl,
      connectTimeout: AppNetworkConfig.connectTimeout,
      receiveTimeout: AppNetworkConfig.receiveTimeout,
      sendTimeout: AppNetworkConfig.sendTimeout,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      tokenStorage: ref.watch(tokenStorageProvider),
      onRefreshToken: ref.watch(refreshTokenCallbackProvider),
      onSessionExpired: ref.watch(sessionExpiredCallbackProvider),
    ),
  );

  return dio;
});

/// Shared [ApiClient] provider used by feature `RemoteDataSourceImpl` classes.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

/// Thin HTTP client wrapping [Dio] and parsing the standard [ApiResponse] envelope.
class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(Object? json)? fromJsonT,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(Object? json)? fromJsonT,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    T Function(Object? json)? fromJsonT,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    T Function(Object? json)? fromJsonT,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    T Function(Object? json)? fromJsonT,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> _request<T>(
    Future<Response<dynamic>> Function() send, {
    T Function(Object? json)? fromJsonT,
  }) async {
    try {
      final response = await send();
      return _parseEnvelope<T>(response, fromJsonT);
    } on DioException catch (e) {
      throw HttpErrorMapper.toAppException(e);
    } on AppException {
      rethrow;
    } on FormatException catch (e) {
      throw ParseException(message: e.message);
    } on TypeError {
      throw const ParseException(
        message: 'Format data respons tidak sesuai ekspektasi.',
      );
    }
  }

  ApiResponse<T> _parseEnvelope<T>(
    Response<dynamic> response,
    T Function(Object? json)? fromJsonT,
  ) {
    final raw = response.data;
    if (raw is! Map<String, dynamic>) {
      throw const ParseException(
        message: 'Respons server bukan JSON object yang valid.',
      );
    }

    final envelope = ApiResponse<T>.fromJson(raw, fromJsonT);
    if (!envelope.success) {
      throw HttpErrorMapper.fromEnvelope(
        statusCode: response.statusCode,
        envelope: envelope,
      );
    }

    return envelope;
  }
}
