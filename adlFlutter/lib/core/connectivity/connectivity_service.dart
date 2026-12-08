import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Centralized connectivity service for monitoring internet connectivity
/// Provides both network status (WiFi/Mobile) and actual internet reachability
class ConnectivityService {
  ConnectivityService._internal();
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;

  final Logger _logger = Logger();
  final Connectivity _connectivity = Connectivity();
  final Dio _dio = Dio(); // For actual internet reachability checks

  StreamController<ConnectivityStatus>? _statusController;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  ConnectivityStatus _currentStatus = ConnectivityStatus.unknown;
  bool _isMonitoring = false;

  /// Current connectivity status
  ConnectivityStatus get currentStatus => _currentStatus;

  /// Stream of connectivity status changes
  Stream<ConnectivityStatus> get statusStream {
    _statusController ??= StreamController<ConnectivityStatus>.broadcast(
      onListen: () {
        // Emit the latest known status immediately for new listeners
        _statusController?.add(_currentStatus);
      },
    );
    return _statusController!.stream;
  }

  /// Check if device is currently connected to internet
  bool get isConnected => _currentStatus == ConnectivityStatus.connected;

  /// Check if device is currently disconnected
  bool get isDisconnected => _currentStatus == ConnectivityStatus.disconnected;

  /// Start monitoring connectivity changes
  Future<void> startMonitoring() async {
    if (_isMonitoring) {
      _logger.d('Connectivity monitoring already started');
      return;
    }

    _isMonitoring = true;
    _logger.i('Starting connectivity monitoring...');

    // Get initial status
    await _checkConnectivity();

    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        _handleConnectivityChange(results);
      },
      onError: (error) {
        _logger.e('Connectivity stream error: $error');
      },
    );

    _logger.i('Connectivity monitoring started');
  }

  /// Stop monitoring connectivity changes
  void stopMonitoring() {
    if (!_isMonitoring) return;

    _isMonitoring = false;
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _statusController?.close();
    _statusController = null;
    _logger.i('Connectivity monitoring stopped');
  }

  /// Check current connectivity status
  Future<ConnectivityStatus> checkConnectivity() async {
    await _checkConnectivity();
    return _currentStatus;
  }

  /// Internal method to check connectivity
  Future<void> _checkConnectivity() async {
    try {
      // First check network connection status
      final connectivityResults = await _connectivity.checkConnectivity();

      // If no network connection, definitely offline
      if (connectivityResults.isEmpty ||
          connectivityResults.contains(ConnectivityResult.none)) {
        _updateStatus(ConnectivityStatus.disconnected);
        return;
      }

      // We have network connection, but need to verify actual internet access
      final hasInternet = await _checkInternetReachability();

      if (hasInternet) {
        _updateStatus(ConnectivityStatus.connected);
      } else {
        _updateStatus(ConnectivityStatus.disconnected);
      }
    } catch (e) {
      _logger.e('Error checking connectivity: $e');
      _updateStatus(ConnectivityStatus.unknown);
    }
  }

  /// Handle connectivity change events
  Future<void> _handleConnectivityChange(
    List<ConnectivityResult> results,
  ) async {
    _logger.d('Connectivity changed: $results');

    // If no network connection, definitely offline
    if (results.isEmpty || results.contains(ConnectivityResult.none)) {
      _updateStatus(ConnectivityStatus.disconnected);
      return;
    }

    // We have network connection, verify actual internet access
    final hasInternet = await _checkInternetReachability();

    if (hasInternet) {
      _updateStatus(ConnectivityStatus.connected);
    } else {
      _updateStatus(ConnectivityStatus.disconnected);
    }
  }

  /// Check actual internet reachability by making a lightweight request
  /// Uses a fast endpoint to verify internet access
  Future<bool> _checkInternetReachability() async {
    try {
      // Use a fast, reliable endpoint for connectivity check
      // Options: Google DNS, Cloudflare, or your own API health endpoint
      _dio.options.connectTimeout = const Duration(seconds: 3);
      _dio.options.receiveTimeout = const Duration(seconds: 3);

      // Try multiple endpoints for reliability
      final endpoints = [
        'https://www.google.com',
        'https://1.1.1.1', // Cloudflare DNS
        'https://8.8.8.8', // Google DNS
      ];

      for (final endpoint in endpoints) {
        try {
          final response = await _dio.get(
            endpoint,
            options: Options(
              validateStatus: (status) => status != null && status < 500,
            ),
          );

          // If we get any response (even 404), we have internet
          if (response.statusCode != null) {
            _logger.d('Internet reachability confirmed via $endpoint');
            return true;
          }
        } catch (e) {
          // Continue to next endpoint
          continue;
        }
      }

      _logger.w('Internet reachability check failed for all endpoints');
      return false;
    } catch (e) {
      _logger.w('Error checking internet reachability: $e');
      return false;
    }
  }

  /// Update connectivity status and notify listeners
  void _updateStatus(ConnectivityStatus newStatus) {
    if (_currentStatus == newStatus) {
      return; // No change
    }

    final oldStatus = _currentStatus;
    _currentStatus = newStatus;

    _logger.i('Connectivity status changed: $oldStatus -> $newStatus');

    // Notify listeners
    _statusController?.add(newStatus);
  }

  /// Dispose resources
  void dispose() {
    stopMonitoring();
    _dio.close();
  }
}

/// Connectivity status enum
enum ConnectivityStatus {
  /// Connectivity status is unknown
  unknown,

  /// Device is connected to internet
  connected,

  /// Device is disconnected from internet
  disconnected,
}

/// Extension to get user-friendly status messages
extension ConnectivityStatusExtension on ConnectivityStatus {
  String get displayName {
    switch (this) {
      case ConnectivityStatus.connected:
        return 'Connected';
      case ConnectivityStatus.disconnected:
        return 'No Internet';
      case ConnectivityStatus.unknown:
        return 'Checking...';
    }
  }

  bool get isConnected => this == ConnectivityStatus.connected;
  bool get isDisconnected => this == ConnectivityStatus.disconnected;
}
