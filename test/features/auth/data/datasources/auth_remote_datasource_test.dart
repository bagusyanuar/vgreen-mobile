import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_remote_datasource.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;
  final List<RequestOptions> requests = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _handler(options);
  }
}

ResponseBody _jsonResponse(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('AuthRemoteDataSourceImpl', () {
    test(
      'login skips auth header and parses BE token + user payload',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(accessToken: 'stale-token');

        final adapter = _RecordingAdapter((options) {
          return _jsonResponse({
            'success': true,
            'code': 'authenticated',
            'message': 'Login berhasil',
            'data': {
              'token': '12|live-token',
              'token_type': 'Bearer',
              'refresh_token': 'ref-live-token',
              'expires_in': 3600,
              'refresh_expires_in': 2592000,
              'user': {
                'id': 'u-1',
                'name': 'Petugas SSI',
                'email': 'petugas@contoh.id',
                'role_id': 'FIELD_VENDOR',
                'role_name': 'Vendor Lapangan',
                'organization': 'PT Contoh',
                'phone_number': null,
              },
            },
          }, 200);
        });

        final dio = Dio()..httpClientAdapter = adapter;
        dio.interceptors.add(AuthInterceptor(dio: dio, tokenStorage: storage));
        final dataSource = AuthRemoteDataSourceImpl(ApiClient(dio));

        final model = await dataSource.login(
          email: 'petugas@contoh.id',
          password: 'rahasia',
          deviceName: 'Pixel 8',
        );

        expect(adapter.requests.single.path, '/auth/login');
        expect(adapter.requests.single.headers['Authorization'], isNull);
        expect(adapter.requests.single.data, {
          'email': 'petugas@contoh.id',
          'password': 'rahasia',
          'device_name': 'Pixel 8',
        });
        expect(model.token, '12|live-token');
        expect(model.refreshToken, 'ref-live-token');
        expect(model.expiresIn, 3600);
        expect(model.user?.roleId, 'FIELD_VENDOR');
        expect(model.user?.roleName, 'Vendor Lapangan');
        expect(model.user?.organization, 'PT Contoh');
      },
    );

    test('refreshToken parses BE token pair through ApiResponse', () async {
      final adapter = _RecordingAdapter((_) {
        return _jsonResponse({
          'success': true,
          'code': 'authenticated',
          'message': 'Token diperbarui',
          'data': {
            'token': '13|refreshed-token',
            'token_type': 'Bearer',
            'refresh_token': 'ref-new-token',
            'expires_in': 3600,
            'refresh_expires_in': 2592000,
          },
        }, 200);
      });
      final refreshDio = Dio()..httpClientAdapter = adapter;
      final dataSource = AuthRemoteDataSourceImpl(
        ApiClient(Dio()),
        refreshDio: refreshDio,
      );

      final refreshed = await dataSource.refreshToken('ref-old');

      expect(adapter.requests.single.path, '/auth/refresh');
      expect(adapter.requests.single.data, {'refresh_token': 'ref-old'});
      expect(refreshed?.token, '13|refreshed-token');
      expect(refreshed?.refreshToken, 'ref-new-token');
    });

    test('getMe parses GET /auth/me user payload', () async {
      final adapter = _RecordingAdapter((_) {
        return _jsonResponse({
          'success': true,
          'code': 'ok',
          'message': 'OK',
          'data': {
            'id': 'u-1',
            'name': 'Petugas SSI',
            'email': 'petugas@contoh.id',
            'role_id': 'FIELD_VENDOR',
            'role_name': 'Vendor Lapangan',
            'organization': 'PT Contoh',
            'phone_number': '081234',
          },
        }, 200);
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final dataSource = AuthRemoteDataSourceImpl(ApiClient(dio));

      final user = await dataSource.getMe();

      expect(adapter.requests.single.path, '/auth/me');
      expect(user.id, 'u-1');
      expect(user.name, 'Petugas SSI');
      expect(user.roleId, 'FIELD_VENDOR');
      expect(user.roleName, 'Vendor Lapangan');
      expect(user.phoneNumber, '081234');
    });

    test('logout sends optional device_token when provided', () async {
      final adapter = _RecordingAdapter((_) {
        return _jsonResponse({
          'success': true,
          'code': 'logged_out',
          'message': 'Berhasil keluar',
          'data': null,
        }, 200);
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final dataSource = AuthRemoteDataSourceImpl(ApiClient(dio));

      await dataSource.logout(deviceToken: 'fcm-xyz');

      expect(adapter.requests.single.path, '/auth/logout');
      expect(adapter.requests.single.data, {'device_token': 'fcm-xyz'});
    });
  });
}
