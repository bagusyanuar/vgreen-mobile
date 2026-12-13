import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }
}

ResponseBody _jsonBody(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('AuthInterceptor', () {
    test(
      'attaches Bearer token when present and skips when skipAuth is true',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(accessToken: 'token-123');
        String? capturedAuth;
        String? skippedAuth;

        final dio = Dio();
        dio.httpClientAdapter = _FakeAdapter((options) {
          if (options.path == '/public') {
            skippedAuth = options.headers['Authorization']?.toString();
          } else {
            capturedAuth = options.headers['Authorization']?.toString();
          }
          return _jsonBody({'success': true, 'message': 'OK'}, 200);
        });
        dio.interceptors.add(AuthInterceptor(dio: dio, tokenStorage: storage));

        await dio.get<dynamic>('/stations');
        await dio.get<dynamic>(
          '/public',
          options: Options(extra: const {AuthInterceptor.skipAuthKey: true}),
        );

        expect(capturedAuth, 'Bearer token-123');
        expect(skippedAuth, isNull);
      },
    );

    test('refreshes token on 401 and retries original request', () async {
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(
        accessToken: 'expired-token',
        refreshToken: 'refresh-abc',
      );
      var refreshCalls = 0;

      final dio = Dio();
      dio.httpClientAdapter = _FakeAdapter((options) {
        final auth = options.headers['Authorization']?.toString();
        if (auth == 'Bearer fresh-token') {
          return _jsonBody({'success': true, 'message': 'Retried OK'}, 200);
        }
        return _jsonBody({'success': false, 'message': 'Unauthorized'}, 401);
      });
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          tokenStorage: storage,
          onRefreshToken: (refreshToken) async {
            refreshCalls++;
            expect(refreshToken, 'refresh-abc');
            return const RefreshedTokens(
              accessToken: 'fresh-token',
              refreshToken: 'refresh-xyz',
            );
          },
        ),
      );

      final response = await dio.get<Map<String, dynamic>>('/stations');

      expect(response.statusCode, 200);
      expect(response.data?['message'], 'Retried OK');
      expect(refreshCalls, 1);
      expect(await storage.getAccessToken(), 'fresh-token');
      expect(await storage.getRefreshToken(), 'refresh-xyz');
    });

    test(
      'clears tokens and triggers onSessionExpired when refresh fails',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-token',
          refreshToken: 'refresh-abc',
        );
        var expiredCalled = false;

        final dio = Dio();
        dio.httpClientAdapter = _FakeAdapter(
          (_) => _jsonBody({'success': false, 'message': 'Unauthorized'}, 401),
        );
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            tokenStorage: storage,
            onRefreshToken: (_) async => null,
            onSessionExpired: () => expiredCalled = true,
          ),
        );

        await expectLater(
          () => dio.get<dynamic>('/stations'),
          throwsA(isA<DioException>()),
        );

        expect(expiredCalled, isTrue);
        expect(await storage.getAccessToken(), isNull);
        expect(await storage.getRefreshToken(), isNull);
      },
    );

    test(
      'deduplicates refresh calls when concurrent requests receive 401',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-token',
          refreshToken: 'refresh-abc',
        );
        var refreshCalls = 0;

        final dio = Dio();
        dio.httpClientAdapter = _FakeAdapter((options) {
          if (options.headers['Authorization'] == 'Bearer fresh-token') {
            return _jsonBody({'success': true, 'message': 'OK'}, 200);
          }
          return _jsonBody({'success': false, 'message': 'Unauthorized'}, 401);
        });
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            tokenStorage: storage,
            onRefreshToken: (_) async {
              refreshCalls++;
              return const RefreshedTokens(accessToken: 'fresh-token');
            },
          ),
        );

        final responses = await Future.wait([
          dio.get<Map<String, dynamic>>('/a'),
          dio.get<Map<String, dynamic>>('/b'),
          dio.get<Map<String, dynamic>>('/c'),
        ]);

        expect(responses.every((r) => r.statusCode == 200), isTrue);
        expect(refreshCalls, 1);
      },
    );

    test(
      'preserves refresh token when refresh fails with network timeout',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-token',
          refreshToken: 'refresh-abc',
        );
        var expiredCalled = false;

        final dio = Dio();
        dio.httpClientAdapter = _FakeAdapter(
          (_) => _jsonBody({'success': false, 'message': 'Unauthorized'}, 401),
        );
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            tokenStorage: storage,
            onRefreshToken: (_) async {
              throw DioException(
                requestOptions: RequestOptions(path: '/auth/refresh'),
                type: DioExceptionType.receiveTimeout,
              );
            },
            onSessionExpired: () => expiredCalled = true,
          ),
        );

        await expectLater(
          () => dio.get<dynamic>('/stations'),
          throwsA(isA<DioException>()),
        );

        expect(expiredCalled, isFalse);
        expect(await storage.getRefreshToken(), 'refresh-abc');
      },
    );

    test(
      'clears tokens and triggers onSessionExpired on 403 account_inactive',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'active-token',
          refreshToken: 'refresh-abc',
        );
        var expiredCalled = false;

        final dio = Dio();
        dio.httpClientAdapter = _FakeAdapter(
          (_) => _jsonBody({
            'success': false,
            'code': 'account_inactive',
            'message': 'Akun dinonaktifkan',
          }, 403),
        );
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            tokenStorage: storage,
            onSessionExpired: () => expiredCalled = true,
          ),
        );

        await expectLater(
          () => dio.get<dynamic>('/stations'),
          throwsA(isA<DioException>()),
        );

        expect(expiredCalled, isTrue);
        expect(await storage.getAccessToken(), isNull);
        expect(await storage.getRefreshToken(), isNull);
      },
    );
  });
}
