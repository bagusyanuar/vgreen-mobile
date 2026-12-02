import 'package:vgreen_mobile/core/error/failures.dart';

/// Base exception thrown by data sources before being mapped to [Failure].
sealed class AppException implements Exception {
  const AppException({required this.message, this.code});

  final String message;
  final String? code;
}

/// Exception representing an HTTP or API-level error response.
final class ApiException extends AppException {
  const ApiException({
    required super.message,
    super.code,
    this.statusCode,
    this.details = const [],
  });

  final int? statusCode;
  final List<FieldError> details;
}

/// Exception representing connectivity, timeout, or cancelled requests.
final class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    this.isTimeout = false,
  });

  final bool isTimeout;
}

/// Exception representing malformed JSON or unexpected payload structure.
final class ParseException extends AppException {
  const ParseException({required super.message, super.code});
}
