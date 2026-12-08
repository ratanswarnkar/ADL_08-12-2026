// core/api/interceptors/retry_interceptor.dart
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'dart:async';
import 'dart:math';

/// Interceptor for automatic retry with exponential backoff
class RetryInterceptor extends Interceptor {
  final Logger _logger;
  final Map<String, int> _retryCounts = {};
  final Map<String, DateTime> _lastRetryTimes = {};
  
  // Retry configuration
  static const int maxRetries = 3;
  static const Duration baseDelay = Duration(seconds: 1);
  static const Duration maxDelay = Duration(seconds: 30);
  static const double backoffMultiplier = 2.0;
  static const double jitterFactor = 0.1;

  RetryInterceptor(this._logger);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final requestOptions = err.requestOptions;
    final path = requestOptions.path;
    
    // Check if request should be retried
    if (_shouldRetry(err, requestOptions)) {
      final retryCount = _retryCounts[path] ?? 0;
      
      if (retryCount < maxRetries) {
        _retryCounts[path] = retryCount + 1;
        _lastRetryTimes[path] = DateTime.now();
        
        _logger.w('Retrying request: $path (attempt ${retryCount + 1}/$maxRetries)');
        
        // Calculate delay with exponential backoff and jitter
        final delay = _calculateRetryDelay(retryCount);
        
        // Wait before retrying
        await Future.delayed(delay);
        
        try {
          // Create new request options for retry
          final retryOptions = Options(
            method: requestOptions.method,
            headers: requestOptions.headers,
            responseType: requestOptions.responseType,
            contentType: requestOptions.contentType,
            validateStatus: requestOptions.validateStatus,
            receiveTimeout: requestOptions.receiveTimeout,
            sendTimeout: requestOptions.sendTimeout,
            extra: {
              ...requestOptions.extra,
              'retry_count': retryCount + 1,
              'is_retry': true,
            },
          );
          
          // Execute retry request
          final dio = Dio();
          dio.options = dio.options.copyWith(
            baseUrl: requestOptions.baseUrl,
            connectTimeout: requestOptions.connectTimeout,
            receiveTimeout: requestOptions.receiveTimeout,
            sendTimeout: requestOptions.sendTimeout,
          );
          
          final response = await dio.fetch(
            requestOptions.copyWith(
              method: retryOptions.method,
              headers: retryOptions.headers,
              responseType: retryOptions.responseType,
              contentType: retryOptions.contentType,
              validateStatus: retryOptions.validateStatus,
              receiveTimeout: retryOptions.receiveTimeout,
              sendTimeout: retryOptions.sendTimeout,
              extra: retryOptions.extra,
            ),
          );
          
          _logger.i('Retry successful for: $path');
          
          // Clear retry count on success
          _retryCounts.remove(path);
          _lastRetryTimes.remove(path);
          
          handler.resolve(response);
          return;
        } catch (retryError) {
          _logger.e('Retry failed for: $path - $retryError');
          
          if (retryError is DioException) {
            // If retry also failed, continue with original error
            handler.next(retryError);
          } else {
            // If unexpected error during retry, continue with original error
            handler.next(err);
          }
          return;
        }
      } else {
        _logger.e('Max retries exceeded for: $path');
        // Clear retry tracking
        _retryCounts.remove(path);
        _lastRetryTimes.remove(path);
      }
    }
    
    handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Clear retry count on successful response
    final path = response.requestOptions.path;
    _retryCounts.remove(path);
    _lastRetryTimes.remove(path);
    
    handler.next(response);
  }

  /// Check if request should be retried
  bool _shouldRetry(DioException err, RequestOptions requestOptions) {
    // Don't retry on certain HTTP methods
    if (requestOptions.method != 'GET' && 
        requestOptions.method != 'POST' && 
        requestOptions.method != 'PUT') {
      return false;
    }
    
    // Don't retry if it's already a retry attempt
    if (requestOptions.extra['is_retry'] == true) {
      return false;
    }
    
    // Don't retry on certain error types
    if (err.type == DioExceptionType.cancel) {
      return false;
    }
    
    // Don't retry on client errors (4xx) except for specific cases
    if (err.response?.statusCode != null) {
      final statusCode = err.response!.statusCode!;
      
      // Retry on server errors (5xx)
      if (statusCode >= 500) {
        return true;
      }
      
      // Retry on specific client errors that might be temporary
      if (statusCode == 408 || // Request Timeout
          statusCode == 429 || // Too Many Requests
          statusCode == 503 || // Service Unavailable
          statusCode == 504) { // Gateway Timeout
        return true;
      }
      
      // Don't retry on other client errors
      if (statusCode >= 400 && statusCode < 500) {
        return false;
      }
    }
    
    // Retry on network-related errors
    return err.type == DioExceptionType.connectionTimeout ||
           err.type == DioExceptionType.sendTimeout ||
           err.type == DioExceptionType.receiveTimeout ||
           err.type == DioExceptionType.connectionError;
  }

  /// Calculate retry delay with exponential backoff and jitter
  Duration _calculateRetryDelay(int retryCount) {
    // Exponential backoff: baseDelay * (backoffMultiplier ^ retryCount)
    final exponentialDelay = baseDelay.inMilliseconds * 
        pow(backoffMultiplier, retryCount).round();
    
    // Add jitter to prevent thundering herd problem
    final jitter = (exponentialDelay * jitterFactor * Random().nextDouble()).round();
    final delayWithJitter = exponentialDelay + jitter;
    
    // Cap at max delay
    final finalDelay = delayWithJitter.clamp(0, maxDelay.inMilliseconds);
    
    return Duration(milliseconds: finalDelay);
  }

  /// Check if request is currently being retried
  bool isRetrying(String path) {
    return _retryCounts.containsKey(path);
  }

  /// Get current retry count for a path
  int getRetryCount(String path) {
    return _retryCounts[path] ?? 0;
  }

  /// Get last retry time for a path
  DateTime? getLastRetryTime(String path) {
    return _lastRetryTimes[path];
  }

  /// Clear retry tracking for a specific path
  void clearRetryTracking(String path) {
    _retryCounts.remove(path);
    _lastRetryTimes.remove(path);
  }

  /// Clear all retry tracking
  void clearAllRetryTracking() {
    _retryCounts.clear();
    _lastRetryTimes.clear();
  }

  /// Get retry statistics
  Map<String, dynamic> getRetryStats() {
    return {
      'totalRetryCounts': _retryCounts,
      'lastRetryTimes': _lastRetryTimes.map(
        (key, value) => MapEntry(key, value.toIso8601String()),
      ),
      'pathsBeingRetried': _retryCounts.keys.toList(),
    };
  }
}
