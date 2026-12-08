import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../api_config.dart';
import '../../connectivity/connectivity_service.dart';

/// Interceptor to check internet connectivity before making API requests
/// Prevents unnecessary requests when device is offline
/// Provides better user experience with immediate feedback
class ConnectivityInterceptor extends Interceptor {
  final Logger _logger;
  final ConnectivityService _connectivityService;

  ConnectivityInterceptor({
    required Logger logger,
    ConnectivityService? connectivityService,
  })  : _logger = logger,
        _connectivityService = connectivityService ?? ConnectivityService();

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Check connectivity before making request
    final connectivityStatus = await _connectivityService.checkConnectivity();

    if (connectivityStatus.isDisconnected) {
      _logger.w(
        'Request blocked: No internet connection - ${options.path}',
      );

      // Return error immediately without making the request
      final error = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: 'No internet connection',
        message: ApiConfig.offline,
      );

      handler.reject(error);
      return;
    }

    if (connectivityStatus == ConnectivityStatus.unknown) {
      _logger.w(
        'Connectivity status unknown, proceeding with request - ${options.path}',
      );
      // Proceed with request even if status is unknown
      // The actual network call will determine if connection exists
    } else {
      _logger.d(
        'Connectivity check passed: ${connectivityStatus.displayName} - ${options.path}',
      );
    }

    // Proceed with request
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // If it's a connection error, double-check connectivity
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout) {
      _connectivityService.checkConnectivity().then((status) {
        if (status.isDisconnected) {
          _logger.w(
            'Connection error confirmed: Device is offline - ${err.requestOptions.path}',
          );
        }
      });
    }

    handler.next(err);
  }
}

