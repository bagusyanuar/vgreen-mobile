import 'package:dio/dio.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/network/api_response.dart';

/// Maps HTTP status codes, [DioException], and [AppException] into
/// domain-safe [Failure] instances.
abstract final class HttpErrorMapper {
  /// Converts any thrown [error] from a data source into a typed [Failure].
  static Failure toFailure(Object error) {
    if (error is Failure) return error;
    if (error is DioException) return fromDioException(error);
    if (error is ApiException) {
      return fromStatusCode(
        statusCode: error.statusCode,
        message: error.message,
        code: error.code,
        details: error.details,
      );
    }
    if (error is NetworkException) {
      return NetworkFailure(message: error.message, code: error.code);
    }
    if (error is ParseException) {
      return ParseFailure(message: error.message, code: error.code);
    }
    if (error is FormatException || error is TypeError) {
      return const ParseFailure();
    }
    return const UnexpectedFailure();
  }

  /// Converts a [DioException] into an [AppException] for data sources.
  static AppException toAppException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkException(
          message: 'Koneksi timeout. Periksa jaringan Anda lalu coba lagi.',
          isTimeout: true,
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
        );
      case DioExceptionType.cancel:
        return const NetworkException(message: 'Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
        return const NetworkException(
          message: 'Sertifikat keamanan server tidak valid.',
        );
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
        return const NetworkException(
          message: 'Terjadi gangguan jaringan. Silakan coba lagi.',
        );
    }
  }

  /// Converts a [DioException] directly into a [Failure].
  static Failure fromDioException(DioException error) {
    return toFailure(toAppException(error));
  }

  /// Builds an [ApiException] from a parsed error [ApiResponse] envelope.
  static ApiException fromEnvelope<T>({
    int? statusCode,
    required ApiResponse<T> envelope,
  }) {
    final details =
        envelope.errors?.details
            .map((d) => d.toFieldError())
            .toList(growable: false) ??
        const <FieldError>[];
    final envelopeCode = envelope.code;
    final code = (envelopeCode != null && envelopeCode.isNotEmpty)
        ? envelopeCode
        : envelope.errors?.code;
    final message = envelope.message.isNotEmpty
        ? envelope.message
        : _defaultMessageForStatus(statusCode);

    return ApiException(
      statusCode: statusCode,
      message: message,
      code: code,
      details: details,
    );
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      return fromEnvelope(
        statusCode: statusCode,
        envelope: ApiResponse<Object?>.fromJson(data),
      );
    }

    return ApiException(
      statusCode: statusCode,
      message: _defaultMessageForStatus(statusCode),
    );
  }

  /// Maps an HTTP [statusCode] (200–599) and optional payload details to [Failure].
  static Failure fromStatusCode({
    int? statusCode,
    String? message,
    String? code,
    List<FieldError> details = const [],
  }) {
    final resolvedMessage = (message != null && message.isNotEmpty)
        ? message
        : _defaultMessageForStatus(statusCode);

    return switch (statusCode) {
      400 || 422 => ValidationFailure(
        message: resolvedMessage,
        code: code,
        statusCode: statusCode,
        details: details,
      ),
      401 => UnauthorizedFailure(
        message: resolvedMessage,
        code: code,
        statusCode: 401,
      ),
      403 => ForbiddenFailure(
        message: resolvedMessage,
        code: code,
        statusCode: 403,
      ),
      404 => NotFoundFailure(
        message: resolvedMessage,
        code: code,
        statusCode: 404,
      ),
      409 => ConflictFailure(
        message: resolvedMessage,
        code: code,
        statusCode: 409,
      ),
      429 => RateLimitFailure(
        message: resolvedMessage,
        code: code,
        statusCode: 429,
      ),
      _ when statusCode != null && statusCode >= 500 => ServerFailure(
        message: resolvedMessage,
        code: code,
        statusCode: statusCode,
      ),
      _ when details.isNotEmpty => ValidationFailure(
        message: resolvedMessage,
        code: code,
        statusCode: statusCode,
        details: details,
      ),
      _ => ServerFailure(
        message: resolvedMessage,
        code: code,
        statusCode: statusCode,
      ),
    };
  }

  static String _defaultMessageForStatus(int? statusCode) {
    return switch (statusCode) {
      400 || 422 => 'Data yang dikirim tidak valid.',
      401 => 'Sesi berakhir. Silakan login kembali.',
      403 => 'Anda tidak memiliki akses untuk melakukan aksi ini.',
      404 => 'Data yang diminta tidak ditemukan.',
      409 => 'Terjadi konflik data. Silakan periksa kembali.',
      413 => 'Ukuran unggahan terlalu besar. Pastikan tiap foto di bawah 1 MB.',
      429 => 'Terlalu banyak permintaan. Coba lagi sebentar.',
      500 => 'Terjadi kesalahan internal pada server.',
      502 || 503 || 504 => 'Server sedang tidak tersedia. Coba lagi nanti.',
      _ when statusCode != null && statusCode >= 500 =>
        'Terjadi gangguan pada server. Silakan coba lagi.',
      _ => 'Permintaan gagal diproses.',
    };
  }
}
