import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../../firebase_options.dart';
import '../api/api_client.dart';
import '../api/services/push_notification_service.dart';
import '../connectivity/connectivity_service.dart';
import '../database/database_manager.dart';

/// Centralized app initialization service
/// Handles all async initialization tasks before app starts
class AppInitialization {
  static final Logger _logger = Logger();
  static bool _isInitialized = false;
  static bool _firebaseInitialized = false;
  static bool _fcmInitialized = false;
  static bool _apiClientInitialized = false;
  static bool _databaseInitialized = false;
  static bool _connectivityInitialized = false;
  static DateTime? _lastInitAttempt;

  /// Initialize all critical services
  /// Returns true if successful, false otherwise
  static Future<bool> initialize() async {
    if (_isInitialized) {
      _logger.d('App already initialized, skipping');
      return true;
    }

    // Check if initialization started recently (prevent hot reload spam)
    final now = DateTime.now();
    if (_lastInitAttempt != null && now.difference(_lastInitAttempt!).inSeconds < 5) {
      _logger.d('App initialization attempted recently (${now.difference(_lastInitAttempt!).inSeconds}s ago), skipping');
      return true;
    }
    _lastInitAttempt = now;

    // Database initialization completed

    try {
      _logger.i('🚀 Starting app initialization...');
      final stopwatch = Stopwatch()..start();

      // Run critical initializations in parallel for better performance
      await Future.wait([
        _initializeFirebase(),
        _initializeFCM(),
        _initializeApiClient(),
        _initializeDatabase(),
        _initializeConnectivity(),
      ], eagerError: false); // Don't fail fast - try to initialize all

      stopwatch.stop();
      _logger.i('✅ App initialization completed in ${stopwatch.elapsedMilliseconds}ms');
      
      _isInitialized = true;
      return true;
    } catch (e, stackTrace) {
      _logger.e('❌ App initialization failed: $e', error: e, stackTrace: stackTrace);
      // Even if initialization fails, we can still try to run the app
      // Some features might not work, but the app won't crash
      return false;
    }
  }

  /// Initialize Firebase
  static Future<void> _initializeFirebase() async {
    if (_firebaseInitialized) {
      _logger.d('Firebase already initialized, skipping');
      return;
    }

    try {
      _logger.d('Initializing Firebase...');
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _firebaseInitialized = true;
      _logger.d('✅ Firebase initialized');
    } catch (e) {
      _logger.e('❌ Firebase initialization failed: $e');
      rethrow;
    }
  }

  /// Initialize Firebase Cloud Messaging
  static Future<void> _initializeFCM() async {
    if (_fcmInitialized) {
      _logger.d('FCM already initialized, skipping');
      return;
    }

    try {
      _logger.d('Initializing FCM...');
      await PushNotificationService.instance.initialize();
      _fcmInitialized = true;
      _logger.d('✅ FCM initialized');
    } catch (e) {
      _logger.e('❌ FCM initialization failed: $e');
      rethrow;
    }
  }

  /// Initialize API Client
  static Future<void> _initializeApiClient() async {
    if (_apiClientInitialized) {
      _logger.d('API Client already initialized, skipping');
      return;
    }

    try {
      _logger.d('Initializing API Client...');
      await ApiClient.instance.initialize();
      _apiClientInitialized = true;
      _logger.d('✅ API Client initialized');
    } catch (e) {
      _logger.e('❌ API Client initialization failed: $e');
      rethrow;
    }
  }

  /// Initialize Database
  static Future<void> _initializeDatabase() async {
    if (_databaseInitialized) {
      _logger.d('Database already initialized, skipping');
      return;
    }

    try {
      _logger.d('Initializing Database...');
      await DatabaseManager().database; // Lazy initialization
      _databaseInitialized = true;
      _logger.d('✅ Database initialized');
    } catch (e) {
      _logger.e('❌ Database initialization failed: $e');
      rethrow;
    }
  }

  /// Initialize Connectivity Service
  static Future<void> _initializeConnectivity() async {
    if (_connectivityInitialized) {
      _logger.d('Connectivity Service already initialized, skipping');
      return;
    }

    try {
      _logger.d('Initializing Connectivity Service...');
      await ConnectivityService().startMonitoring();
      _connectivityInitialized = true;
      _logger.d('✅ Connectivity Service initialized');
    } catch (e) {
      _logger.e('❌ Connectivity Service initialization failed: $e');
      rethrow;
    }
  }

  /// Check if app is initialized
  static bool get isInitialized => _isInitialized;

  /// Reset initialization state (useful for testing)
  @visibleForTesting
  static void reset() {
    _isInitialized = false;
    _firebaseInitialized = false;
    _fcmInitialized = false;
    _apiClientInitialized = false;
    _databaseInitialized = false;
    _connectivityInitialized = false;
  }
}

