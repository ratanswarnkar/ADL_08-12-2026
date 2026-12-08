// core/api/interceptors/auth_interceptor.dart
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../api_config.dart';
import '../services/token_refresh_service.dart';
import '../services/token_service.dart';

/// Enhanced interceptor for handling JWT authentication with automatic token refresh
/// - Adds Bearer token to all requests
/// - Automatically refreshes expired tokens
/// - Handles 401 errors with token refresh retry
/// - Supports single session (token invalidation on new device login)
/// - Automatically navigates to login on token expiry
class AuthInterceptor extends Interceptor {
  final Logger _logger;
  final TokenService _tokenService;
  // final NavigationService _navigationService;
  late final TokenRefreshService _tokenRefreshService;
  final Dio _dio;
  
  // Track if we're currently refreshing to avoid multiple simultaneous refreshes
  bool _isRefreshing = false;
  final List<RequestOptions> _pendingRequests = [];
  
  AuthInterceptor({
    required Logger logger,
    required TokenService tokenService,
    required Dio dio,
    // NavigationService? navigationService,
  })  : _logger = logger,
        _tokenService = tokenService,
        // _navigationService = navigationService ?? NavigationService(),
        _dio = dio {
    _tokenRefreshService = TokenRefreshService(
      dio: dio,
      tokenService: tokenService,
      logger: logger,
    );
    
    // Set up automatic token refresh callback
    _tokenService.setTokenRefreshCallback(_handleAutoRefresh);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      // Skip auth for certain endpoints (send OTP, verify OTP, register, refresh token)
      if (_shouldSkipAuth(options.path)) {
        _logger.d('Skipping auth for: ${options.path}');
        handler.next(options);
        return;
      }
      
      // Ensure we have a valid token before making request
      final hasValidToken = await _tokenRefreshService.ensureValidToken();
      
      if (!hasValidToken) {
        _logger.w('No valid token available for request: ${options.path}');
        // Let the request proceed without token - backend will return 401 if needed
        handler.next(options);
        return;
      }
      
      // Add authentication token
      final authHeader = await _tokenService.getAuthorizationHeader();
      final debugToken = await _tokenService.getAccessToken();
      _logger.d('[AuthInterceptor] For path: ${options.path}, candidate token: $debugToken');
      if (authHeader != null) {
        options.headers['Authorization'] = authHeader;
        _logger.d('Added auth token to request: ${options.path}');
      }
      
      // Add request timestamp for tracking
      options.headers['X-Request-Timestamp'] = DateTime.now().millisecondsSinceEpoch.toString();
      
      handler.next(options);
    } catch (e) {
      _logger.e('Error in auth interceptor onRequest: $e');
      handler.next(options);
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    
    // Handle 401 Unauthorized errors
    if (response?.statusCode == 401) {
      _logger.w('Received 401 Unauthorized for: ${err.requestOptions.path}');
      
      // Don't retry auth endpoints
      if (_shouldSkipAuth(err.requestOptions.path)) {
        _logger.d('Not retrying auth endpoint');
        handler.next(err);
        return;
      }
      
      // Try to refresh token and retry request
      final retrySuccess = await _retryRequestWithTokenRefresh(err.requestOptions, handler);
      
      if (!retrySuccess) {
        // Refresh failed, clear tokens and pass error
        _logger.e('Token refresh failed, clearing tokens');
        await _handleUnauthorized();
        handler.next(err);
      }
      // If retry succeeded, handler.resolve was already called
      return;
    }
    
    // Handle other errors normally
    handler.next(err);
  }

  /// Check if request path should skip authentication
  bool _shouldSkipAuth(String path) {
    final skipPaths = [
      '/auth/send-otp-service',
      '/auth/verify-otp-service',
      '/auth/refresh-token',
      '/auth/register',
      '/auth/register-doctor-step1',
    ];
    // Don't skip for step2 (documents). Only skip for obvious public/OTP endpoints.
    return skipPaths.any((skipPath) => path.contains(skipPath));
  }

  /// Retry failed request after refreshing token
  Future<bool> _retryRequestWithTokenRefresh(
    RequestOptions requestOptions,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      // Prevent multiple simultaneous refresh attempts
      if (_isRefreshing) {
        _logger.d('Token refresh already in progress, queuing request');
        _pendingRequests.add(requestOptions);
        return false;
      }
      
      _isRefreshing = true;
      _logger.i('Attempting to refresh token for retry...');
      
      // Try to refresh the token
      final refreshSuccess = await _tokenRefreshService.refreshAccessToken();
      
      if (!refreshSuccess) {
        _logger.e('Token refresh failed');
        _isRefreshing = false;
        return false;
      }
      
      _logger.i('Token refreshed successfully, retrying request');
      
      // Update the request with new token
      final newAuthHeader = await _tokenService.getAuthorizationHeader();
      if (newAuthHeader != null) {
        requestOptions.headers['Authorization'] = newAuthHeader;
      }
      
      // Retry the original request
      try {
        final response = await _dio.fetch(requestOptions);
        handler.resolve(response);
        
        // Process any pending requests
        await _processPendingRequests();
        
        _isRefreshing = false;
        return true;
      } catch (e) {
        _logger.e('Error retrying request after token refresh: $e');
        _isRefreshing = false;
        return false;
      }
    } catch (e) {
      _logger.e('Error in retry with token refresh: $e');
      _isRefreshing = false;
      return false;
    }
  }

  /// Process any requests that were queued during token refresh
  Future<void> _processPendingRequests() async {
    if (_pendingRequests.isEmpty) return;
    
    _logger.i('Processing ${_pendingRequests.length} pending requests');
    
    final requests = List<RequestOptions>.from(_pendingRequests);
    _pendingRequests.clear();
    
    for (final request in requests) {
      try {
        final newAuthHeader = await _tokenService.getAuthorizationHeader();
        if (newAuthHeader != null) {
          request.headers['Authorization'] = newAuthHeader;
        }
        
        await _dio.fetch(request);
      } catch (e) {
        _logger.e('Error processing pending request: $e');
      }
    }
  }

  /// Handle automatic token refresh callback
  void _handleAutoRefresh() {
    _logger.i('Auto-refresh triggered');
    _tokenRefreshService.refreshAccessToken().then((success) {
      if (success) {
        _logger.i('Auto-refresh completed successfully');
      } else {
        _logger.w('Auto-refresh failed');
      }
    });
  }

  /// Handle unauthorized access - clear all tokens and navigate to login
  Future<void> _handleUnauthorized() async {
    try {
      // Clear tokens first
      await _tokenService.clearTokens();
      _logger.w('Authentication data cleared due to unauthorized access');
      
      // Clear any pending requests
      _pendingRequests.clear();
      
      // Navigate to login screen (only if user was authenticated before)
      // _navigationService.navigateToLoginOnTokenExpiry(
      //   reason: 'Token expired or invalid - unauthorized access',
      // );
      
    } catch (e) {
      _logger.e('Error handling unauthorized access: $e');
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    return await _tokenService.hasValidTokens();
  }

  /// Get current access token
  Future<String?> getCurrentToken() async {
    return await _tokenService.getAccessToken();
  }

  /// Clear authentication data
  Future<void> clearAuthData() async {
    try {
      await _tokenService.clearTokens();
      _pendingRequests.clear();
      _logger.i('Authentication data cleared');
    } catch (e) {
      _logger.e('Error clearing auth data: $e');
    }
  }
}