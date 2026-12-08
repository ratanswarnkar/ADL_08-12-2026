// core/api/interceptors/cache_interceptor.dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'dart:convert';
import 'dart:async';

/// Interceptor for intelligent caching with offline support
class CacheInterceptor extends Interceptor {
  final Logger _logger;
  final Map<String, CachedResponse> _memoryCache = {};
  static const String _cachePrefix = 'api_cache_';
  static const String _cacheTimestampPrefix = 'cache_timestamp_';
  
  CacheInterceptor(this._logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Only cache GET requests
    if (options.method == 'GET' && _shouldCache(options.path)) {
      try {
        final cachedData = await getCachedResponse<dynamic>(options.path);
        if (cachedData != null) {
          _logger.d('Returning cached response for: ${options.path}');
          
          // Return cached response
          final response = Response(
            requestOptions: options,
            data: cachedData,
            statusCode: 200,
            headers: Headers.fromMap({
              'X-Cache': ['HIT'],
              'X-Cache-Timestamp': [DateTime.now().toIso8601String()],
            }),
          );
          
          handler.resolve(response);
          return;
        }
      } catch (e) {
        _logger.w('Error getting cached response: $e');
      }
    }
    
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    // Cache successful GET responses
    if (response.requestOptions.method == 'GET' && 
        response.statusCode == 200 &&
        _shouldCache(response.requestOptions.path)) {
      await _cacheResponse(
        response.requestOptions.path,
        response.data,
        response.requestOptions.queryParameters,
      );
    }
    
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Try to serve cached data on network errors for GET requests
    if (err.type == DioExceptionType.connectionError && 
        err.requestOptions.method == 'GET' &&
        _shouldCache(err.requestOptions.path)) {
      _serveCachedDataOnError(err, handler);
      return;
    }
    
    handler.next(err);
  }

  /// Check if the path should be cached
  bool _shouldCache(String path) {
    // Cache configuration and read-only endpoints
    // NOTE: /config excluded - shop needs fresh gift categories; cached data caused "No categories"
    final cacheablePaths = [
      '/health',
      '/countries',
      '/avatars',
      '/interests',
      '/education',
      '/languages',
      '/profile-questions',
      '/profile-question-options',
      // Add more cacheable endpoints as needed
    ];
    
    return cacheablePaths.any((cacheablePath) => path.contains(cacheablePath));
  }

  /// Get cached response from memory or storage
  Future<T?> getCachedResponse<T>(String path) async {
    try {
      // Check memory cache first
      if (_memoryCache.containsKey(path)) {
        final cached = _memoryCache[path]!;
        if (!_isCacheExpired(cached)) {
          return cached.data as T;
        } else {
          _memoryCache.remove(path);
        }
      }
      
      // Check persistent storage
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _getCacheKey(path);
      final timestampKey = _getTimestampKey(path);
      
      if (prefs.containsKey(cacheKey) && prefs.containsKey(timestampKey)) {
        final data = prefs.getString(cacheKey);
        final timestamp = prefs.getString(timestampKey);
        
        if (data != null && timestamp != null) {
          final cachedResponse = CachedResponse(
            data: jsonDecode(data),
            timestamp: DateTime.parse(timestamp),
            queryParams: null, // Could store this if needed
          );
          
          if (!_isCacheExpired(cachedResponse)) {
            // Add to memory cache for faster access
            _memoryCache[path] = cachedResponse;
            return cachedResponse.data as T;
          } else {
            // Remove expired cache
            await prefs.remove(cacheKey);
            await prefs.remove(timestampKey);
          }
        }
      }
      
      return null;
    } catch (e) {
      _logger.e('Error getting cached response: $e');
      return null;
    }
  }

  /// Cache response data
  Future<void> _cacheResponse(
    String path,
    dynamic data,
    Map<String, dynamic>? queryParams,
  ) async {
    try {
      final cachedResponse = CachedResponse(
        data: data,
        timestamp: DateTime.now(),
        queryParams: queryParams,
      );
      
      // Store in memory cache
      _memoryCache[path] = cachedResponse;
      
      // Store in persistent storage
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _getCacheKey(path);
      final timestampKey = _getTimestampKey(path);
      
      await prefs.setString(cacheKey, jsonEncode(data));
      await prefs.setString(timestampKey, cachedResponse.timestamp.toIso8601String());
      
      _logger.d('Response cached for: $path');
    } catch (e) {
      _logger.e('Error caching response: $e');
    }
  }

  /// Check if cache is expired
  bool _isCacheExpired(CachedResponse cachedResponse) {
    final now = DateTime.now();
    final expiryDuration = Duration(minutes: 30); // 30 minutes cache expiry
    
    return now.difference(cachedResponse.timestamp) > expiryDuration;
  }

  /// Serve cached data when network error occurs
  void _serveCachedDataOnError(DioException err, ErrorInterceptorHandler handler) async {
    try {
      final cachedData = await getCachedResponse<dynamic>(err.requestOptions.path);
      if (cachedData != null) {
        _logger.i('Serving cached data due to network error for: ${err.requestOptions.path}');
        
        final response = Response(
          requestOptions: err.requestOptions,
          data: cachedData,
          statusCode: 200,
          headers: Headers.fromMap({
            'X-Cache': ['HIT-FALLBACK'],
            'X-Cache-Timestamp': [DateTime.now().toIso8601String()],
          }),
        );
        
        handler.resolve(response);
        return;
      }
    } catch (e) {
      _logger.e('Error serving cached data: $e');
    }
    
    handler.next(err);
  }

  /// Get cache key for path
  String _getCacheKey(String path) {
    return '$_cachePrefix${path.replaceAll('/', '_')}';
  }

  /// Get timestamp key for path
  String _getTimestampKey(String path) {
    return '$_cacheTimestampPrefix${path.replaceAll('/', '_')}';
  }

  /// Clear all cached data
  Future<void> clearCache() async {
    try {
      // Clear memory cache
      _memoryCache.clear();
      
      // Clear persistent cache
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      for (final key in keys) {
        if (key.startsWith(_cachePrefix) || key.startsWith(_cacheTimestampPrefix)) {
          await prefs.remove(key);
        }
      }
      
      _logger.i('Cache cleared successfully');
    } catch (e) {
      _logger.e('Error clearing cache: $e');
    }
  }

  /// Clear cache for specific path
  Future<void> clearCacheForPath(String path) async {
    try {
      // Remove from memory cache
      _memoryCache.remove(path);
      
      // Remove from persistent storage
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _getCacheKey(path);
      final timestampKey = _getTimestampKey(path);
      
      await prefs.remove(cacheKey);
      await prefs.remove(timestampKey);
      
      _logger.d('Cache cleared for path: $path');
    } catch (e) {
      _logger.e('Error clearing cache for path: $e');
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    return {
      'memoryCacheSize': _memoryCache.length,
      'cachedPaths': _memoryCache.keys.toList(),
      'totalMemoryUsage': _estimateMemoryUsage(),
    };
  }

  /// Estimate memory usage of cache
  int _estimateMemoryUsage() {
    int totalSize = 0;
    for (final entry in _memoryCache.entries) {
      totalSize += entry.key.length;
      totalSize += entry.value.data.toString().length;
    }
    return totalSize;
  }
}

/// Represents a cached API response
class CachedResponse {
  final dynamic data;
  final DateTime timestamp;
  final Map<String, dynamic>? queryParams;

  CachedResponse({
    required this.data,
    required this.timestamp,
    this.queryParams,
  });
}
