import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sqflite/sqflite.dart';
import '../../../firebase_options.dart';
import '../../database/database_manager.dart';

/// Service to handle Firebase Cloud Messaging (FCM) push notifications
class PushNotificationService {
  static final PushNotificationService _instance =
      PushNotificationService._internal();
  static PushNotificationService get instance => _instance;

  PushNotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  bool _isInitialized = false;

  /// Get the current FCM token
  String? get fcmToken => _fcmToken;

  /// Check if FCM is initialized
  bool get isInitialized => _isInitialized;

  /// Initialize Firebase Cloud Messaging
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Request permission for iOS
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (kDebugMode) {
        print(
          '[PushNotificationService] Permission granted: ${settings.authorizationStatus}',
        );
      }

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Get FCM token
      await _getFCMToken();

      // Configure message handlers
      await _configureMessageHandlers();

      _isInitialized = true;

      if (kDebugMode) {
        print('[PushNotificationService] FCM initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error initializing FCM: $e');
      }
      rethrow;
    }
  }

  /// Initialize local notifications for foreground messages
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
  }

  /// Get FCM token and store it
  Future<void> _getFCMToken() async {
    try {
      _fcmToken = await _firebaseMessaging.getToken();

      if (_fcmToken != null) {
        // Store FCM token locally for persistence
        await _storeFCMTokenLocally(_fcmToken!);

        if (kDebugMode) {
          print('[PushNotificationService] FCM Token: $_fcmToken');
        }
      }

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen((String token) {
        _fcmToken = token;
        _storeFCMTokenLocally(token);
        if (kDebugMode) {
          print('[PushNotificationService] FCM Token refreshed: $token');
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error getting FCM token: $e');
      }
    }
  }

  /// Configure message handlers for different app states
  Future<void> _configureMessageHandlers() async {
    // Handle messages when app is in foreground
    // FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle messages when app is opened from background
    // FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessageTap);

    // Handle messages when app is terminated
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message != null) {
        _handleTerminatedMessageTap(message);
      }
    });
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    if (kDebugMode) {
      print(
        '[PushNotificationService] Received foreground message: ${message.notification?.title}',
      );
    }

    _showLocalNotification(message);
  }

  /// Handle background message tap
  void _handleBackgroundMessageTap(RemoteMessage message) {
    if (kDebugMode) {
      print(
        '[PushNotificationService] Background message tapped: ${message.notification?.title}',
      );
    }

    _navigateToMessageScreen(message);
  }

  /// Handle terminated message tap
  void _handleTerminatedMessageTap(RemoteMessage message) {
    if (kDebugMode) {
      print(
        '[PushNotificationService] Terminated message tapped: ${message.notification?.title}',
      );
    }

    _navigateToMessageScreen(message);
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      try {
        final Map<String, dynamic> data = json.decode(response.payload!);
        _handleNotificationPayload(data);
      } catch (e) {
        if (kDebugMode) {
          print(
            '[PushNotificationService] Error parsing notification payload: $e',
          );
        }
      }
    }
  }

  /// Show local notification for foreground messages
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification == null) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel', // channel Id
          'High Importance Notifications', // channel Name
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: false,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      platformDetails,
      payload: json.encode(data),
    );
  }

  /// Navigate to appropriate screen based on message data
  void _navigateToMessageScreen(RemoteMessage message) {
    final data = message.data;

    // Handle different notification types
    final type = data['type'];
    final id = data['id'];

    if (kDebugMode) {
      print('[PushNotificationService] Navigating with type: $type, id: $id');
    }

    // TODO: Implement navigation logic based on notification type
    // This will need to be integrated with your app's navigation system
  }

  /// Handle notification payload
  void _handleNotificationPayload(Map<String, dynamic> data) {
    final type = data['type'];
    final id = data['id'];

    if (kDebugMode) {
      print('[PushNotificationService] Handling payload type: $type, id: $id');
    }

    // TODO: Implement payload handling logic
  }

  /// Store FCM token locally in database
  Future<void> _storeFCMTokenLocally(String token) async {
    try {
      final dbManager = DatabaseManager();
      final db = await dbManager.database;

      // Store in a simple key-value table (you might need to create this table)
      await db.insert('app_config', {
        'key': 'fcm_token',
        'value': token,
        'updated_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error storing FCM token: $e');
      }
    }
  }

  /// Get stored FCM token from local database
  Future<String?> getStoredFCMToken() async {
    try {
      final dbManager = DatabaseManager();
      final db = await dbManager.database;

      final result = await db.query(
        'app_config',
        where: 'key = ?',
        whereArgs: ['fcm_token'],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return result.first['value'] as String?;
      }
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error getting stored FCM token: $e');
      }
    }
    return null;
  }

  /// Refresh FCM token
  Future<String?> refreshFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        _fcmToken = token;
        await _storeFCMTokenLocally(token);
      }
      return token;
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error refreshing FCM token: $e');
      }
      return null;
    }
  }

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      if (kDebugMode) {
        print('[PushNotificationService] Subscribed to topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error subscribing to topic: $e');
      }
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      if (kDebugMode) {
        print('[PushNotificationService] Unsubscribed from topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error unsubscribing from topic: $e');
      }
    }
  }

  /// Delete FCM token (useful for logout)
  Future<void> deleteFCMToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      _fcmToken = null;

      // Remove from local storage
      final dbManager = DatabaseManager();
      final db = await dbManager.database;
      await db.delete('app_config', where: 'key = ?', whereArgs: ['fcm_token']);

      if (kDebugMode) {
        print('[PushNotificationService] FCM token deleted');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[PushNotificationService] Error deleting FCM token: $e');
      }
    }
  }
}

/// Background message handler (must be a top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if not already initialized
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (kDebugMode) {
    print(
      '[BackgroundHandler] Received background message: ${message.notification?.title}',
    );
  }

  // You can perform background processing here
  // For example, updating local database, sending analytics, etc.
}
