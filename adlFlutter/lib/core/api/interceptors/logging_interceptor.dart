// core/api/interceptors/logging_interceptor.dart
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'dart:convert';

/// Comprehensive logging interceptor for API requests and responses
class LoggingInterceptor extends Interceptor {
  final Logger _logger;
  final Map<String, DateTime> _requestStartTimes = {};
  
  LoggingInterceptor(this._logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final requestId = _generateRequestId();
    final startTime = DateTime.now();
    
    _requestStartTimes[requestId] = startTime;
    
    // Log request details
    _logger.i('🌐 API REQUEST [$requestId]');
    _logger.d('Method: ${options.method}');
    _logger.d('URL: ${options.baseUrl}${options.path}');
    _logger.d('Headers: ${_formatHeaders(options.headers)}');
    
    if (options.queryParameters.isNotEmpty) {
      _logger.d('Query Parameters: ${_formatQueryParams(options.queryParameters)}');
    }
    
    if (options.data != null) {
      _logger.d('Request Body: ${_formatData(options.data)}');
    }
    
    // Add request ID to headers for tracking
    options.headers['X-Request-ID'] = requestId;
    
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final requestId = response.requestOptions.headers['X-Request-ID'] ?? 'unknown';
    final startTime = _requestStartTimes[requestId];
    final duration = startTime != null 
        ? DateTime.now().difference(startTime) 
        : Duration.zero;
    
    // Log response details
    _logger.i('✅ API RESPONSE [$requestId] (${duration.inMilliseconds}ms)');
    _logger.d('Status: ${response.statusCode}');
    _logger.d('Headers: ${_formatHeaders(response.headers.map)}');
    
    if (response.data != null) {
      _logger.d('Response Body: ${_formatData(response.data)}');
    }
    
    // Log performance metrics
    _logPerformanceMetrics(requestId, duration, response);
    
    // Clean up request tracking
    _requestStartTimes.remove(requestId);
    
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final requestId = err.requestOptions.headers['X-Request-ID'] ?? 'unknown';
    final startTime = _requestStartTimes[requestId];
    final duration = startTime != null 
        ? DateTime.now().difference(startTime) 
        : Duration.zero;
    
    // Log error details
    _logger.e('❌ API ERROR [$requestId] (${duration.inMilliseconds}ms)');
    _logger.e('Error Type: ${err.type}');
    _logger.e('Error Message: ${err.message}');
    
    if (err.response != null) {
      _logger.e('Status Code: ${err.response!.statusCode}');
      _logger.e('Response Headers: ${_formatHeaders(err.response!.headers.map)}');
      
      if (err.response!.data != null) {
        _logger.e('Error Response Body: ${_formatData(err.response!.data)}');
      }
    }
    
    // Log additional error context
    _logErrorContext(err, requestId);
    
    // Clean up request tracking
    _requestStartTimes.remove(requestId);
    
    handler.next(err);
  }

  /// Generate unique request ID
  String _generateRequestId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           (1000 + DateTime.now().microsecond % 1000).toString();
  }

  /// Format headers for logging
  String _formatHeaders(Map<String, dynamic> headers) {
    try {
      // Filter out sensitive headers
      final sensitiveHeaders = ['authorization', 'cookie', 'x-api-key'];
      final filteredHeaders = Map<String, dynamic>.from(headers);
      
      for (final sensitive in sensitiveHeaders) {
        if (filteredHeaders.containsKey(sensitive)) {
          filteredHeaders[sensitive] = '***REDACTED***';
        }
      }
      
      return const JsonEncoder.withIndent('  ').convert(filteredHeaders);
    } catch (e) {
      return headers.toString();
    }
  }

  /// Format query parameters for logging
  String _formatQueryParams(Map<String, dynamic> queryParams) {
    try {
      return const JsonEncoder.withIndent('  ').convert(queryParams);
    } catch (e) {
      return queryParams.toString();
    }
  }

  /// Format data for logging
  String _formatData(dynamic data) {
    try {
      if (data is String) {
        // Try to parse as JSON for better formatting
        try {
          final jsonData = jsonDecode(data);
          return const JsonEncoder.withIndent('  ').convert(jsonData);
        } catch (_) {
          return data;
        }
      } else if (data is Map || data is List) {
        return const JsonEncoder.withIndent('  ').convert(data);
      } else {
        return data.toString();
      }
    } catch (e) {
      return data.toString();
    }
  }

  /// Log performance metrics
  void _logPerformanceMetrics(String requestId, Duration duration, Response response) {
    final statusCode = response.statusCode ?? 0;
    final isSuccess = statusCode >= 200 && statusCode < 300;
    
    if (duration.inMilliseconds > 5000) {
      _logger.w('⚠️  SLOW REQUEST [$requestId]: ${duration.inMilliseconds}ms');
    } else if (duration.inMilliseconds > 2000) {
      _logger.i('📊 MODERATE REQUEST [$requestId]: ${duration.inMilliseconds}ms');
    } else {
      _logger.d('📊 FAST REQUEST [$requestId]: ${duration.inMilliseconds}ms');
    }
    
    // Log response size if available
    if (response.data != null) {
      final responseSize = _estimateResponseSize(response.data);
      _logger.d('Response Size: ${_formatBytes(responseSize)}');
    }
  }

  /// Log error context
  void _logErrorContext(DioException err, String requestId) {
    // Log request details for debugging
    _logger.d('Failed Request Details:');
    _logger.d('  Method: ${err.requestOptions.method}');
    _logger.d('  URL: ${err.requestOptions.baseUrl}${err.requestOptions.path}');
    
    if (err.requestOptions.data != null) {
      _logger.d('  Request Data: ${_formatData(err.requestOptions.data)}');
    }
    
    // Log specific error handling suggestions
    _logErrorSuggestions(err);
  }

  /// Log error handling suggestions
  void _logErrorSuggestions(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        _logger.w('💡 Suggestion: Check network connectivity and server response time');
        break;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        if (statusCode == 401) {
          _logger.w('💡 Suggestion: Check authentication token and refresh if needed');
        } else if (statusCode == 403) {
          _logger.w('💡 Suggestion: Verify user permissions for this resource');
        } else if (statusCode == 404) {
          _logger.w('💡 Suggestion: Verify the API endpoint URL is correct');
        } else if (statusCode == 429) {
          _logger.w('💡 Suggestion: Implement rate limiting or wait before retrying');
        } else if (statusCode != null && statusCode >= 500) {
          _logger.w('💡 Suggestion: Server error - retry later or contact support');
        }
        break;
      case DioExceptionType.connectionError:
        _logger.w('💡 Suggestion: Check internet connection and server availability');
        break;
      case DioExceptionType.cancel:
        _logger.i('ℹ️  Request was cancelled by user or timeout');
        break;
      default:
        _logger.w('💡 Suggestion: Review request parameters and server logs');
    }
  }

  /// Estimate response size in bytes
  int _estimateResponseSize(dynamic data) {
    try {
      if (data is String) {
        return data.length;
      } else if (data is Map || data is List) {
        return jsonEncode(data).length;
      } else {
        return data.toString().length;
      }
    } catch (e) {
      return 0;
    }
  }

  /// Format bytes to human readable format
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Get current request statistics
  Map<String, dynamic> getRequestStats() {
    return {
      'activeRequests': _requestStartTimes.length,
      'requestIds': _requestStartTimes.keys.toList(),
      'oldestRequest': _requestStartTimes.values.isNotEmpty 
          ? _requestStartTimes.values.reduce((a, b) => a.isBefore(b) ? a : b).toIso8601String()
          : null,
    };
  }

  /// Clear all request tracking
  void clearRequestTracking() {
    _requestStartTimes.clear();
  }
}
