# 🚀 Enhanced API Client - HealthEase

## Overview

This enhanced API client provides enterprise-level features for building scalable, robust healthcare applications. It includes intelligent caching, automatic retry mechanisms, offline support, comprehensive error handling, and detailed logging.

## ✨ Key Features

- **🔄 Automatic Retry**: Exponential backoff with jitter for failed requests
- **💾 Intelligent Caching**: Memory and persistent storage with offline support
- **🔐 Authentication Management**: Automatic token handling and refresh
- **📊 Comprehensive Logging**: Request/response tracking with performance metrics
- **🌐 Offline Support**: Request queuing and cache fallback
- **⚡ Performance Optimization**: Connection pooling and request optimization
- **🛡️ Error Handling**: Structured error responses with actionable suggestions

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    API Client Layer                        │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐          │
│  │   Logging   │ │     Auth    │ │    Cache    │          │
│  │ Interceptor │ │ Interceptor │ │ Interceptor │          │
│  └─────────────┘ └─────────────┘ └─────────────┘          │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐          │
│  │    Retry    │ │  Request    │ │   Error     │          │
│  │ Interceptor │ │   Queue     │ │  Handler    │          │
│  └─────────────┘ └─────────────┘ └─────────────┘          │
└─────────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### 1. Initialize the API Client

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize API client
  await ApiClient.instance.initialize();
  
  runApp(const MyApp());
}
```

### 2. Basic Usage

```dart
class UserService {
  final ApiClient _apiClient = ApiClient.instance;
  
  Future<ApiResponse<User>> getUser(int userId) async {
    return await _apiClient.get<User>(
      '/users/$userId',
      useCache: true, // Enable caching
    );
  }
  
  Future<ApiResponse<User>> createUser(User user) async {
    return await _apiClient.post<User>(
      '/users',
      data: user.toJson(),
    );
  }
}
```

### 3. Handle Responses

```dart
Future<void> loadUser() async {
  final response = await userService.getUser(123);
  
  response.fold(
    onSuccess: (user) {
      // Handle successful response
      print('User loaded: ${user.name}');
    },
    onError: (error) {
      // Handle error
      if (error.isAuthenticationError) {
        // Navigate to login
        Navigator.pushNamed(context, '/login');
      } else if (error.isRetryable) {
        // Show retry option
        showRetryDialog();
      } else {
        // Show error message
        showErrorSnackBar(error.message);
      }
    },
  );
}
```

## 🔧 Configuration

### API Configuration

```dart
class ApiConfig {
  // Base URLs for different environments
  static const String baseUrl = 'https://api.healthease.com/v1';
  static const String stagingBaseUrl = 'https://staging-api.healthease.com/v1';
  static const String devBaseUrl = 'http://localhost:3000/v1';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // Retry configuration
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  // Cache configuration
  static const Duration cacheExpiry = Duration(hours: 1);
  static const int maxCacheSize = 100;
}
```

### Environment Variables

```bash
# Set environment for different builds
flutter build apk --dart-define=ENVIRONMENT=production
flutter build apk --dart-define=ENVIRONMENT=staging
flutter build apk --dart-define=ENVIRONMENT=development
```

## 📱 Advanced Usage

### 1. Custom Interceptors

```dart
class CustomInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add custom headers
    options.headers['X-Custom-Header'] = 'CustomValue';
    
    // Add request metadata
    options.extra['request_timestamp'] = DateTime.now();
    
    handler.next(options);
  }
}

// Add to API client
ApiClient.instance.dio.interceptors.add(CustomInterceptor());
```

### 2. Request Cancellation

```dart
class SearchService {
  CancelToken? _searchCancelToken;
  
  Future<ApiResponse<List<SearchResult>>> search(String query) async {
    // Cancel previous search
    _searchCancelToken?.cancel('New search started');
    
    // Create new cancel token
    _searchCancelToken = CancelToken();
    
    return await ApiClient.instance.get<List<SearchResult>>(
      '/search',
      queryParameters: {'q': query},
      cancelToken: _searchCancelToken,
    );
  }
}
```

### 3. Offline-First Approach

```dart
class OfflineFirstService {
  Future<ApiResponse<List<Medicine>>> getMedicines() async {
    // Try to get from cache first
    final cachedResponse = await ApiClient.instance
        .cacheInterceptor
        .getCachedResponse<List<Medicine>>('/medicines');
    
    if (cachedResponse != null) {
      return ApiResponse.success(
        cachedResponse,
        200,
        fromCache: true,
      );
    }
    
    // If no cache, make API request
    return await ApiClient.instance.get<List<Medicine>>('/medicines');
  }
}
```

## 🧪 Testing

### Mock API Client for Testing

```dart
class MockApiClient extends ApiClient {
  final Map<String, dynamic> mockResponses = {};
  
  @override
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool useCache = true,
  }) async {
    if (mockResponses.containsKey(path)) {
      return ApiResponse.success(
        mockResponses[path] as T,
        200,
      );
    }
    
    return ApiResponse.error(
      ApiError.notFound('Endpoint not found: $path'),
    );
  }
}

// Usage in tests
void main() {
  test('should return user data', () async {
    final mockClient = MockApiClient();
    mockClient.mockResponses['/users/1'] = User(id: 1, name: 'John');
    
    final response = await mockClient.get<User>('/users/1');
    
    expect(response.isSuccess, true);
    expect(response.data?.name, 'John');
  });
}
```

## 📊 Monitoring and Debugging

### Get Client Statistics

```dart
void printClientStats() {
  final apiClient = ApiClient.instance;
  
  // Cache statistics
  final cacheStats = apiClient.cacheInterceptor.getCacheStats();
  print('Cache: $cacheStats');
  
  // Retry statistics
  final retryStats = apiClient.retryInterceptor.getRetryStats();
  print('Retry: $retryStats');
  
  // Request statistics
  final requestStats = apiClient.loggingInterceptor.getRequestStats();
  print('Requests: $requestStats');
}
```

### Clear Cache

```dart
// Clear all cache
await ApiClient.instance.clearCache();

// Clear specific endpoint cache
await ApiClient.instance.cacheInterceptor.clearCacheForPath('/users');
```

## 🔒 Security Features

### Authentication

```dart
class AuthService {
  final ApiClient _apiClient = ApiClient.instance;
  
  Future<void> login(String email, String password) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );
    
    if (response.isSuccess) {
      final token = response.data!['token'];
      await _storeToken(token);
    }
  }
  
  Future<void> logout() async {
    await _apiClient.authInterceptor.clearAuthData();
  }
}
```

### Token Refresh

```dart
// Automatic token refresh is handled by AuthInterceptor
// You can also manually refresh:

Future<void> refreshToken() async {
  final response = await _apiClient.post<Map<String, dynamic>>(
    '/auth/refresh',
    data: {'refresh_token': await _getRefreshToken()},
  );
  
  if (response.isSuccess) {
    final newToken = response.data!['token'];
    await _storeToken(newToken);
  }
}
```

## 🚨 Error Handling

### Error Types

```dart
void handleError(ApiError error) {
  switch (error.code) {
    case 'UNAUTHORIZED':
      // Handle authentication error
      Navigator.pushReplacementNamed(context, '/login');
      break;
      
    case 'FORBIDDEN':
      // Handle permission error
      showPermissionDeniedDialog();
      break;
      
    case 'NOT_FOUND':
      // Handle resource not found
      showNotFoundMessage();
      break;
      
    case 'RATE_LIMITED':
      // Handle rate limiting
      showRateLimitMessage();
      break;
      
    case 'SERVER_ERROR':
      // Handle server error
      if (error.isRetryable) {
        showRetryOption();
      } else {
        showServerError();
      }
      break;
      
    case 'NETWORK_ERROR':
      // Handle network error
      showNetworkError();
      break;
      
    default:
      // Handle unknown error
      showGenericError(error.message);
  }
}
```

### Retry Logic

```dart
Future<ApiResponse<T>> retryRequest<T>(
  Future<ApiResponse<T>> Function() request,
  {int maxAttempts = 3}
) async {
  int attempts = 0;
  
  while (attempts < maxAttempts) {
    try {
      final response = await request();
      
      if (response.isSuccess) {
        return response;
      }
      
      if (!response.error!.isRetryable) {
        return response;
      }
      
      attempts++;
      if (attempts < maxAttempts) {
        await Future.delayed(Duration(seconds: attempts * 2));
      }
    } catch (e) {
      attempts++;
      if (attempts >= maxAttempts) {
        return ApiResponse.error(
          ApiError(
            message: 'Request failed after $maxAttempts attempts: $e',
            code: 'MAX_RETRIES_EXCEEDED',
            statusCode: 0,
          ),
        );
      }
    }
  }
  
  return ApiResponse.error(
    ApiError(
      message: 'Request failed after $maxAttempts attempts',
      code: 'MAX_RETRIES_EXCEEDED',
      statusCode: 0,
    ),
  );
}
```

## 📈 Performance Optimization

### Connection Pooling

```dart
// The API client automatically manages connection pooling
// You can configure it in ApiConfig:

class ApiConfig {
  // Connection pool settings
  static const int maxConnections = 10;
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration idleTimeout = Duration(minutes: 5);
}
```

### Request Batching

```dart
class BatchService {
  Future<List<ApiResponse<User>>> getUsers(List<int> userIds) async {
    final futures = userIds.map((id) => 
      ApiClient.instance.get<User>('/users/$id')
    );
    
    return await Future.wait(futures);
  }
}
```

## 🧹 Cleanup

### Dispose Resources

```dart
@override
void dispose() {
  // Cancel all pending requests
  ApiClient.instance.cancelAllRequests();
  
  // Clear cache
  ApiClient.instance.clearCache();
  
  // Dispose client
  ApiClient.instance.dispose();
  
  super.dispose();
}
```

## 📚 Best Practices

1. **Always handle errors gracefully** using the `fold` method
2. **Use caching for read-only data** to improve performance
3. **Implement retry logic** for transient failures
4. **Monitor performance** using the built-in metrics
5. **Handle offline scenarios** with proper fallbacks
6. **Use type-safe responses** with generics
7. **Implement proper cleanup** in dispose methods
8. **Test with mock clients** for reliable unit tests

## 🔧 Troubleshooting

### Common Issues

1. **Cache not working**: Check if the endpoint is cacheable
2. **Retry not working**: Verify the error is retryable
3. **Authentication failing**: Check token storage and refresh logic
4. **Performance issues**: Monitor request times and cache hit rates

### Debug Mode

```dart
// Enable debug logging
Logger.level = Level.debug;

// Get detailed request information
final stats = ApiClient.instance.loggingInterceptor.getRequestStats();
print('Active requests: ${stats['activeRequests']}');
```

## 📄 License

This API client is part of the HealthEase project and follows the same licensing terms.

---

**Happy coding! 🎉**

For more information, check the individual interceptor files and the main API client implementation.
