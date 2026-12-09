import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';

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
  group('HttpErrorMapper.fromStatusCode', () {
    test('maps 400 and 422 to ValidationFailure with fieldError helper', () {
      const details = [
        FieldError(field: 'latitude', message: 'Latitude wajib diisi'),
      ];

      final badRequest = HttpErrorMapper.fromStatusCode(
        statusCode: 400,
        message: 'Validasi gagal',
        code: 'VALIDATION_ERROR',
        details: details,
      );
      final unprocessable = HttpErrorMapper.fromStatusCode(
        statusCode: 422,
        message: 'Validasi gagal',
        details: details,
      );

      expect(badRequest, isA<ValidationFailure>());
      expect(
        (badRequest as ValidationFailure).fieldError('latitude'),
        'Latitude wajib diisi',
      );
      expect(badRequest.fieldError('longitude'), isNull);
      expect(unprocessable, isA<ValidationFailure>());
    });

    test('maps 401, 403, 404, 409, 429, and 500-503 to typed Failures', () {
      expect(
        HttpErrorMapper.fromStatusCode(statusCode: 401),
        isA<UnauthorizedFailure>(),
      );
      expect(
        HttpErrorMapper.fromStatusCode(statusCode: 403),
        isA<ForbiddenFailure>(),
      );
      expect(
        HttpErrorMapper.fromStatusCode(statusCode: 404),
        isA<NotFoundFailure>(),
      );
      expect(
        HttpErrorMapper.fromStatusCode(statusCode: 409),
        isA<ConflictFailure>(),
      );
      expect(
        HttpErrorMapper.fromStatusCode(statusCode: 429),
        isA<RateLimitFailure>(),
      );
      expect(
        HttpErrorMapper.fromStatusCode(statusCode: 500),
        isA<ServerFailure>(),
      );
      expect(
        HttpErrorMapper.fromStatusCode(statusCode: 503),
        isA<ServerFailure>(),
      );
    });

    test(
      'maps DioException timeout and connection errors to NetworkFailure',
      () {
        final options = RequestOptions(path: '/stations');

        final timeout = HttpErrorMapper.toFailure(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
          ),
        );
        final offline = HttpErrorMapper.toFailure(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          ),
        );

        expect(timeout, isA<NetworkFailure>());
        expect(offline, isA<NetworkFailure>());
      },
    );
  });

  group('ApiClient', () {
    test('returns parsed ApiResponse on 200 success', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (_) => _jsonBody({
            'success': true,
            'message': 'OK',
            'data': {'count': 5},
          }, 200),
        );
      final client = ApiClient(dio);

      final result = await client.get<Map<String, dynamic>>(
        '/stations',
        fromJsonT: (raw) => raw! as Map<String, dynamic>,
      );

      expect(result.success, isTrue);
      expect(result.data?['count'], 5);
    });

    test('throws ApiException with details on 422 response', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (_) => _jsonBody({
            'success': false,
            'message': 'Validasi gagal',
            'errors': {
              'code': 'VALIDATION_ERROR',
              'details': [
                {'field': 'name', 'message': 'Nama stasiun wajib diisi'},
              ],
            },
          }, 422),
        );
      final client = ApiClient(dio);

      await expectLater(
        () => client.post<Object?>('/stations', data: {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 422)
              .having((e) => e.code, 'code', 'VALIDATION_ERROR')
              .having(
                (e) => e.details.first.field,
                'first detail field',
                'name',
              ),
        ),
      );
    });

    test('maps V-Green SSI 422 Laravel validation error via DioException to ValidationFailure', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (_) => _jsonBody({
            'success': false,
            'code': 'validation_error',
            'message': 'Email wajib diisi.',
            'data': null,
            'errors': {
              'email': ['Email wajib diisi.'],
              'password': ['Kata sandi wajib diisi.'],
            },
          }, 422),
        );
      final client = ApiClient(dio);

      try {
        await client.post<Object?>('/auth/login', data: {});
        fail('Expected ApiException to be thrown');
      } on ApiException catch (exception) {
        final failure = HttpErrorMapper.toFailure(exception);
        expect(failure, isA<ValidationFailure>());
        final validationFailure = failure as ValidationFailure;
        expect(validationFailure.code, 'validation_error');
        expect(validationFailure.fieldError('email'), 'Email wajib diisi.');
        expect(
          validationFailure.fieldError('password'),
          'Kata sandi wajib diisi.',
        );
      }
    });

    test(
      'preserves root error code on 403 domain error without errors map',
      () async {
        final dio = Dio()
          ..httpClientAdapter = _FakeAdapter(
            (_) => _jsonBody({
              'success': false,
              'code': 'station_not_assigned',
              'message': 'Anda tidak memiliki hak akses untuk stasiun ini.',
              'data': null,
            }, 403),
          );
        final client = ApiClient(dio);

        try {
          await client.get<Object?>('/stations/st-1');
          fail('Expected ApiException to be thrown');
        } on ApiException catch (exception) {
          final failure = HttpErrorMapper.toFailure(exception);
          expect(failure, isA<ForbiddenFailure>());
          expect(failure.code, 'station_not_assigned');
          expect(
            failure.message,
            'Anda tidak memiliki hak akses untuk stasiun ini.',
          );
        }
      },
    );

    test('throws ApiException on 200 when success is false', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (_) => _jsonBody({
            'success': false,
            'message': 'Operasi ditolak',
            'errors': {'code': 'BUSINESS_RULE', 'details': <Object>[]},
          }, 200),
        );
      final client = ApiClient(dio);

      await expectLater(
        () => client.get<Object?>('/stations'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 200)
              .having((e) => e.code, 'code', 'BUSINESS_RULE'),
        ),
      );
    });
  });
}
