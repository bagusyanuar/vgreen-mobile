/// Validation error detail for a specific input field or rule.
class FieldError {
  const FieldError({this.field, required this.message});

  final String? field;
  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldError &&
          runtimeType == other.runtimeType &&
          field == other.field &&
          message == other.message;

  @override
  int get hashCode => Object.hash(field, message);
}

/// Base failure type returned across repository and domain boundaries.
sealed class Failure {
  const Failure({required this.message, this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;
}

/// 400 Bad Request / 422 Unprocessable Entity validation failures.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
    super.statusCode,
    this.details = const [],
  });

  final List<FieldError> details;

  /// Returns the first validation message matching [field], or `null` if none.
  String? fieldError(String field) {
    for (final detail in details) {
      if (detail.field == field) return detail.message;
    }
    return null;
  }
}

/// 401 Unauthorized (missing, expired, or invalid credentials/token).
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Sesi berakhir. Silakan login kembali.',
    super.code,
    super.statusCode = 401,
  });
}

/// 403 Forbidden (authenticated, but lacking permission).
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({
    super.message = 'Anda tidak memiliki akses untuk melakukan aksi ini.',
    super.code,
    super.statusCode = 403,
  });
}

/// 404 Not Found.
final class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'Data yang diminta tidak ditemukan.',
    super.code,
    super.statusCode = 404,
  });
}

/// 409 Conflict (duplicate record or state conflict).
final class ConflictFailure extends Failure {
  const ConflictFailure({
    super.message = 'Terjadi konflik data. Silakan periksa kembali.',
    super.code,
    super.statusCode = 409,
  });
}

/// 429 Too Many Requests.
final class RateLimitFailure extends Failure {
  const RateLimitFailure({
    super.message = 'Terlalu banyak permintaan. Coba lagi sebentar.',
    super.code,
    super.statusCode = 429,
  });
}

/// 500-599 Server errors or unhandled 4xx responses.
final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Terjadi gangguan pada server. Silakan coba lagi.',
    super.code,
    super.statusCode,
  });
}

/// Connectivity, timeout, or cancelled request failures.
final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Koneksi internet bermasalah. Periksa jaringan Anda.',
    super.code,
  });
}

/// Malformed JSON or unexpected response payload structure.
final class ParseFailure extends Failure {
  const ParseFailure({
    super.message = 'Gagal memproses respons dari server.',
    super.code,
  });
}

/// Fallback for unexpected non-HTTP/non-network errors.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'Terjadi kesalahan yang tidak terduga.',
    super.code,
  });
}
