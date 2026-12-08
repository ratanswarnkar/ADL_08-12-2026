// lib/core/api/models/api_response.dart

class ApiResponse<T> {
  final bool isSuccess;
  final T? data;
  final ApiError? error;
  final int? statusCode;

  const ApiResponse._({
    required this.isSuccess,
    this.data,
    this.error,
    this.statusCode,
  });

  factory ApiResponse.success(T data, [int? statusCode]) {
    return ApiResponse._(
      isSuccess: true,
      data: data,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.error(ApiError error, [int? statusCode]) {
    return ApiResponse._(
      isSuccess: false,
      error: error,
      statusCode: statusCode,
    );
  }

  bool get hasData => data != null;
  bool get hasError => error != null;

  // Helper methods for type-safe data access
  T get requiredData {
    if (data == null) {
      throw StateError('Data is null. Check hasData before accessing.');
    }
    return data!;
  }

  // Convert to JSON for debugging/logging
  Map<String, dynamic> toJson() => {
    'isSuccess': isSuccess,
    'statusCode': statusCode,
    if (data != null) 'data': data,
    if (error != null) 'error': error!.toJson(),
  };

  @override
  String toString() {
    return 'ApiResponse(isSuccess: $isSuccess, data: $data, error: $error, statusCode: $statusCode)';
  }
}

class ApiError {
  final String message;
  final String code;
  final int statusCode;
  final Map<String, dynamic>? details;

  const ApiError({
    required this.message,
    required this.code,
    required this.statusCode,
    this.details,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      message: json['message']?.toString() ?? 'Unknown error',
      code: json['code']?.toString() ?? 'UNKNOWN_ERROR',
      statusCode: json['statusCode'] as int? ?? 500,
      details: json['details'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
    'message': message,
    'code': code,
    'statusCode': statusCode,
    if (details != null) 'details': details,
  };

  // Helper methods
  bool get isNetworkError => code == 'NETWORK_ERROR';
  bool get isServerError => statusCode >= 500;
  bool get isClientError => statusCode >= 400 && statusCode < 500;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;

  // Create common error types
  factory ApiError.networkError(String message) {
    return ApiError(
      message: message,
      code: 'NETWORK_ERROR',
      statusCode: 0,
    );
  }

  factory ApiError.serverError(String message, [int statusCode = 500]) {
    return ApiError(
      message: message,
      code: 'SERVER_ERROR',
      statusCode: statusCode,
    );
  }

  factory ApiError.clientError(String message, [int statusCode = 400]) {
    return ApiError(
      message: message,
      code: 'CLIENT_ERROR',
      statusCode: statusCode,
    );
  }

  factory ApiError.validationError(String message) {
    return ApiError(
      message: message,
      code: 'VALIDATION_ERROR',
      statusCode: 400,
    );
  }

  @override
  String toString() {
    return 'ApiError(message: $message, code: $code, statusCode: $statusCode)';
  }
}
