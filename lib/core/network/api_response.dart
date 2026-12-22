import 'package:vgreen_mobile/core/error/failures.dart';

/// Pagination metadata returned alongside list responses.
class PaginationMeta {
  const PaginationMeta({
    required this.page,
    required this.limit,
    required this.total,
    this.totalPages,
    this.unreadCount,
    this.statusCounts,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    final rawStatusCounts = json['status_counts'] ?? json['counts'];
    Map<String, int>? parsedStatusCounts;
    if (rawStatusCounts is Map) {
      parsedStatusCounts = <String, int>{
        for (final entry in rawStatusCounts.entries)
          if (entry.value is num)
            entry.key.toString(): (entry.value as num).toInt(),
      };
    }

    return PaginationMeta(
      page:
          (json['current_page'] as num? ?? json['page'] as num?)?.toInt() ?? 1,
      limit: (json['per_page'] as num? ?? json['limit'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages:
          (json['last_page'] as num? ??
                  json['total_pages'] as num? ??
                  json['totalPages'] as num?)
              ?.toInt(),
      unreadCount: (json['unread_count'] as num?)?.toInt(),
      statusCounts: parsedStatusCounts,
    );
  }

  final int page;
  final int limit;
  final int total;
  final int? totalPages;
  final int? unreadCount;
  final Map<String, int>? statusCounts;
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
    if (rawDetails is List) {
      final details = rawDetails
          .map(ApiErrorDetail.fromDynamic)
          .toList(growable: false);
      return ApiError(code: json['code']?.toString(), details: details);
    }

    String? code;
    final details = <ApiErrorDetail>[];
    for (final entry in json.entries) {
      final value = entry.value;
      if (value is List) {
        for (final item in value) {
          if (item != null) {
            details.add(
              ApiErrorDetail(field: entry.key, message: item.toString()),
            );
          }
        }
      } else if (entry.key == 'code' && value is String) {
        code = value;
      } else if (value != null) {
        details.add(
          ApiErrorDetail(field: entry.key, message: value.toString()),
        );
      }
    }

    return ApiError(
      code: code,
      details: List<ApiErrorDetail>.unmodifiable(details),
    );
  }

  final String? code;
  final List<ApiErrorDetail> details;
}

/// Standard backend response envelope:
/// `{ "success": bool, "code": String?, "message": String, "data": T?, "meta": ..., "errors": ... }`.
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.code,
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
      code: json['code']?.toString(),
      message: json['message']?.toString() ?? '',
      data: parsedData,
      meta: rawMeta is Map
          ? PaginationMeta.fromJson(Map<String, dynamic>.from(rawMeta))
          : null,
      errors: rawErrors is Map
          ? ApiError.fromJson(Map<String, dynamic>.from(rawErrors))
          : null,
    );
  }

  final bool success;
  final String? code;
  final String message;
  final T? data;
  final PaginationMeta? meta;
  final ApiError? errors;
}
