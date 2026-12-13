import 'package:dio/dio.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';

/// Abstraction for persisting and retrieving auth tokens.
///
/// Replace the default [InMemoryTokenStorage] with a secure storage
/// implementation (e.g., `flutter_secure_storage`) in production.
abstract interface class TokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens({required String accessToken, String? refreshToken});
  Future<void> clearTokens();
}

/// Default in-memory [TokenStorage] for initial setup and testing.
class InMemoryTokenStorage implements TokenStorage {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _accessToken = accessToken;
    if (refreshToken != null) {
      _refreshToken = refreshToken;
    }
  }

  @override
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

/// Token pair returned by a refresh-token endpoint.
class RefreshedTokens {
  const RefreshedTokens({required this.accessToken, this.refreshToken});

  final String accessToken;
  final String? refreshToken;
}

/// Callback that exchanges a [refreshToken] for a new [RefreshedTokens] pair.
///
/// Use a separate/unauthenticated [Dio] instance inside this callback so a
/// refresh failure does not re-enter [AuthInterceptor].
typedef RefreshTokenCallback = Future<RefreshedTokens?> Function(
  String refreshToken,
);

/// Callback invoked when token refresh fails and the user must re-authenticate.
typedef SessionExpiredCallback = void Function();

/// [QueuedInterceptor] that injects `Authorization: Bearer <token>` headers
/// and automatically refreshes expired tokens on `401 Unauthorized`.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required Dio dio,
    required TokenStorage tokenStorage,
    RefreshTokenCallback? onRefreshToken,
    SessionExpiredCallback? onSessionExpired,
  }) : this._(
         dio: dio,
         tokenStorage: tokenStorage,
         onRefreshToken: onRefreshToken,
         onSessionExpired: onSessionExpired,
       );

  AuthInterceptor._({
    required this._dio,
    required this._tokenStorage,
    this._onRefreshToken,
    this._onSessionExpired,
  });

  static const String skipAuthKey = 'skipAuth';
  static const String _retriedKey = '_authRetried';

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final RefreshTokenCallback? _onRefreshToken;
  final SessionExpiredCallback? _onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] == true) {
      handler.next(options);
      return;
    }

    final accessToken = await _tokenStorage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;

    if (_isSessionForbidden(statusCode, err.response?.data)) {
      await _expireSession();
      handler.next(err);
      return;
    }

    if (statusCode != 401 ||
        requestOptions.extra[skipAuthKey] == true ||
        requestOptions.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }

    final refreshCallback = _onRefreshToken;
    if (refreshCallback == null) {
      handler.next(err);
      return;
    }

    // If another queued request already refreshed the token, reuse it.
    final latestToken = await _tokenStorage.getAccessToken();
    final sentAuthHeader = requestOptions.headers['Authorization']?.toString();
    if (latestToken != null &&
        latestToken.isNotEmpty &&
        sentAuthHeader != 'Bearer $latestToken') {
      await _retryRequest(requestOptions, latestToken, err, handler);
      return;
    }

    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expireSession();
      handler.next(err);
      return;
    }

    try {
      final refreshed = await refreshCallback(refreshToken);
      if (refreshed == null || refreshed.accessToken.isEmpty) {
        await _expireSession();
        handler.next(err);
        return;
      }

      await _tokenStorage.saveTokens(
        accessToken: refreshed.accessToken,
        refreshToken: refreshed.refreshToken,
      );
      await _retryRequest(requestOptions, refreshed.accessToken, err, handler);
    } on DioException catch (refreshErr) {
      if (_shouldExpireOnRefreshError(refreshErr)) {
        await _expireSession();
      }
      handler.next(err);
    } on ApiException catch (refreshErr) {
      final code = refreshErr.statusCode;
      if (code == 401 || code == 403) {
        await _expireSession();
      }
      handler.next(err);
    } catch (_) {
      // Network/timeout errors must preserve the refresh token so the client
      // can retry within the backend's 30-second grace window.
      handler.next(err);
    }
  }

  bool _isSessionForbidden(int? statusCode, Object? responseData) {
    if (statusCode != 403 || responseData is! Map) return false;
    final code = responseData['code']?.toString();
    return code == 'account_inactive' || code == 'role_not_allowed';
  }

  bool _shouldExpireOnRefreshError(DioException error) {
    final statusCode = error.response?.statusCode;
    return statusCode == 401 || statusCode == 403;
  }

  Future<void> _retryRequest(
    RequestOptions requestOptions,
    String accessToken,
    DioException originalError,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      final updatedHeaders = Map<String, dynamic>.from(requestOptions.headers)
        ..['Authorization'] = 'Bearer $accessToken';
      final updatedExtra = Map<String, dynamic>.from(requestOptions.extra)
        ..[_retriedKey] = true;

      final retryOptions = requestOptions.copyWith(
        headers: updatedHeaders,
        extra: updatedExtra,
      );
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(originalError);
    }
  }

  Future<void> _expireSession() async {
    await _tokenStorage.clearTokens();
    _onSessionExpired?.call();
  }
}
