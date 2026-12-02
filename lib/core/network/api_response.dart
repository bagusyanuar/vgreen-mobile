import 'package:vgreen_mobile/core/error/failures.dart';

/// Pagination metadata returned alongside list responses.
class PaginationMeta {
  const PaginationMeta({
    required this.page,
    required this.limit,
    required this.total,
    this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['total_pages'] as num? ?? json['totalPages'] as num?)
          ?.toInt(),
    );
  }

  final int page;
  final int limit;
  final int total;
  final int? totalPages;
}

/// Single error item inside `errors.details`.
class ApiErrorDetail {
  const ApiErrorDetail({this.field, required this.message});

  /// Parses either `{ "field": "...", "message": "..." }` or a plain string.
  factory ApiErrorDetail.fromDynamic(Object? raw) {
    if (raw is Map<String, dynamic>) {
      final field = raw['field']?.toString();
      final message = raw['message']?.toString() ?? 'Input tidak valid';
      return ApiErrorDetail(field: field, message: message);
    }
    if (raw is Map) {
      final field = raw['field']?.toString();
      final message = raw['message']?.toString() ?? 'Input tidak valid';
      return ApiErrorDetail(field: field, message: message);
    }
    return ApiErrorDetail(message: raw?.toString() ?? 'Input tidak valid');
  }

  final String? field;
  final String message;

  FieldError toFieldError() => FieldError(field: field, message: message);
}

/// Structured `errors` object inside an error response envelope.
class ApiError {
  const ApiError({this.code, this.details = const []});

  factory ApiError.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'];
    final details = rawDetails is List
        ? rawDetails.map(ApiErrorDetail.fromDynamic).toList(growable: false)
        : const <ApiErrorDetail>[];

    return ApiError(code: json['code']?.toString(), details: details);
  }

  final String? code;
  final List<ApiErrorDetail> details;
}

/// Standard backend response envelope:
/// `{ "success": bool, "message": String, "data": T?, "meta": ..., "errors": ... }`.
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.meta,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, [
    T Function(Object? json)? fromJsonT,
  ]) {
    final rawMeta = json['meta'];
    final rawErrors = json['errors'];
    final hasData = json.containsKey('data') && json['data'] != null;

    T? parsedData;
    if (hasData) {
      final rawData = json['data'];
      if (fromJsonT != null) {
        parsedData = fromJsonT(rawData);
      } else if (rawData is T) {
        parsedData = rawData;
      }
    }

    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: parsedData,
      meta: rawMeta is Map<String, dynamic>
          ? PaginationMeta.fromJson(rawMeta)
          : null,
      errors: rawErrors is Map<String, dynamic>
          ? ApiError.fromJson(rawErrors)
          : null,
    );
  }

  final bool success;
  final String message;
  final T? data;
  final PaginationMeta? meta;
  final ApiError? errors;
}
