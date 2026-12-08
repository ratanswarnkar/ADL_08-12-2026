import 'package:shared_preferences/shared_preferences.dart';
import 'package:grandMastii/core/api/services/push_notification_service.dart';

/// Manages topic subscriptions across all user devices
/// Handles synchronization, storage, and background re-subscription
class SubscriptionManager {
  static final SubscriptionManager _instance = SubscriptionManager._internal();
  static SubscriptionManager get instance => _instance;

  SubscriptionManager._internal();

  static const String _followedUsersKey = 'followed_users';
  static const String _followedRoomsKey = 'followed_rooms';
  static const String _lastSyncKey = 'subscriptions_last_sync';
  static const String _syncInProgressKey = 'sync_in_progress';

  final PushNotificationService _pushService = PushNotificationService.instance;

  /// ==========================================
  /// PUBLIC API METHODS
  /// ==========================================

  /// Call this after successful login to sync all subscriptions
  Future<void> syncSubscriptionsAfterLogin(int userId) async {
    try {
      // Prevent multiple simultaneous syncs
      if (await _isSyncInProgress()) {
        print('[SubscriptionManager] Sync already in progress, skipping');
        return;
      }

      print('[SubscriptionManager] Starting subscription sync for user $userId');

      await _setSyncInProgress(true);

      // Sync subscriptions from server data
      await _syncSubscriptionsFromServer(userId);

      // Subscribe to general topics
      await _subscribeToGeneralTopics();

      // Update sync timestamp
      await _updateLastSyncTime();

      await _setSyncInProgress(false);

      print('[SubscriptionManager] Subscription sync completed successfully');
    } catch (e) {
      print('[SubscriptionManager] Error during subscription sync: $e');
      await _setSyncInProgress(false);
      rethrow;
    }
  }

  /// Subscribe to a user topic (when following someone)
  Future<void> subscribeToUserTopic(int followedUserId) async {
    final topic = 'follower_$followedUserId';

    try {
      await _pushService.subscribeToTopic(topic);
      await _storeFollowedUser(followedUserId);
      print('[SubscriptionManager] Subscribed to user topic: $topic');
    } catch (e) {
      print('[SubscriptionManager] Failed to subscribe to user topic: $e');
      rethrow;
    }
  }

  /// Subscribe to a room topic (when following a room)
  Future<void> subscribeToRoomTopic(int roomId) async {
    final topic = 'roomfollower_$roomId';

    try {
      await _pushService.subscribeToTopic(topic);
      await _storeFollowedRoom(roomId);
      print('[SubscriptionManager] Subscribed to room topic: $topic');
    } catch (e) {
      print('[SubscriptionManager] Failed to subscribe to room topic: $e');
      rethrow;
    }
  }

  /// Unsubscribe from a user topic (when unfollowing someone)
  Future<void> unsubscribeFromUserTopic(int followedUserId) async {
    final topic = 'follower_$followedUserId';

    try {
      await _pushService.unsubscribeFromTopic(topic);
      await _removeFollowedUser(followedUserId);
      print('[SubscriptionManager] Unsubscribed from user topic: $topic');
    } catch (e) {
      print('[SubscriptionManager] Failed to unsubscribe from user topic: $e');
      rethrow;
    }
  }

  /// Unsubscribe from a room topic (when unfollowing a room)
  Future<void> unsubscribeFromRoomTopic(int roomId) async {
    final topic = 'roomfollower_$roomId';

    try {
      await _pushService.unsubscribeFromTopic(topic);
      await _removeFollowedRoom(roomId);
      print('[SubscriptionManager] Unsubscribed from room topic: $topic');
    } catch (e) {
      print('[SubscriptionManager] Failed to unsubscribe from room topic: $e');
      rethrow;
    }
  }

  /// Sync room subscriptions when room list is fetched
  Future<void> syncRoomSubscriptions(List<dynamic> rooms) async {
    try {
      final roomIds = rooms.map((room) {
        // Handle both Room objects and plain IDs
        if (room is int) return room;
        if (room is Map && room.containsKey('id')) return room['id'] as int;
        return room as int; // Assume it's already an ID
      }).toList();

      final localRooms = await _getLocalFollowedRooms();

      // Subscribe to missing rooms
      for (final roomId in roomIds) {
        if (!localRooms.contains(roomId)) {
          await subscribeToRoomTopic(roomId);
        }
      }

      // Unsubscribe from rooms no longer followed
      for (final roomId in localRooms) {
        if (!roomIds.contains(roomId)) {
          await unsubscribeFromRoomTopic(roomId);
        }
      }

      print('[SubscriptionManager] Synced ${roomIds.length} rooms');
    } catch (e) {
      print('[SubscriptionManager] Error syncing room subscriptions: $e');
    }
  }

  /// Sync follower subscriptions when following list is fetched
  Future<void> syncFollowerSubscriptions(List<int> followedUserIds) async {
    try {
      final localUsers = await _getLocalFollowedUsers();

      // Subscribe to missing users
      for (final userId in followedUserIds) {
        if (!localUsers.contains(userId)) {
          await subscribeToUserTopic(userId);
        }
      }

      // Unsubscribe from users no longer followed
      for (final userId in localUsers) {
        if (!followedUserIds.contains(userId)) {
          await unsubscribeFromUserTopic(userId);
        }
      }

      print('[SubscriptionManager] Synced ${followedUserIds.length} followers');
    } catch (e) {
      print('[SubscriptionManager] Error syncing follower subscriptions: $e');
    }
  }

  /// Check if sync is needed (every 24 hours or when forced)
  Future<bool> isSyncNeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Don't sync if already in progress
      if (await _isSyncInProgress()) return false;

      // Check last sync time (sync every 24 hours)
      final lastSync = prefs.getInt(_lastSyncKey) ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSinceLastSync = (now - lastSync) / (1000 * 60 * 60);

      return hoursSinceLastSync > 24;
    } catch (e) {
      print('[SubscriptionManager] Error checking sync need: $e');
      return true; // Sync if we can't determine
    }
  }

  /// Force a fresh sync
  Future<void> forceSync(int userId) async {
    await syncSubscriptionsAfterLogin(userId);
  }

  /// ==========================================
  /// PRIVATE HELPER METHODS
  /// ==========================================

  /// Sync subscriptions by fetching from server and comparing with local
  Future<void> _syncSubscriptionsFromServer(int userId) async {
    try {
      // This is a placeholder - you'll need to implement the API call
      // to fetch user's followed users and rooms from server
      // For now, we'll rely on the sync methods called during data fetching

      print('[SubscriptionManager] Server sync placeholder - implement API call');
    } catch (e) {
      print('[SubscriptionManager] Error syncing from server: $e');
    }
  }

  /// Subscribe to general app-wide topics
  Future<void> _subscribeToGeneralTopics() async {
    try {
      await _pushService.subscribeToTopic('global_posts');
      await _pushService.subscribeToTopic('trending');
      print('[SubscriptionManager] Subscribed to general topics');
    } catch (e) {
      print('[SubscriptionManager] Failed to subscribe to general topics: $e');
    }
  }

  /// Store followed user locally
  Future<void> _storeFollowedUser(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final followed = prefs.getStringList(_followedUsersKey) ?? [];

      final userIdStr = userId.toString();
      if (!followed.contains(userIdStr)) {
        followed.add(userIdStr);
        await prefs.setStringList(_followedUsersKey, followed);
      }
    } catch (e) {
      print('[SubscriptionManager] Failed to store followed user: $e');
      rethrow;
    }
  }

  /// Store followed room locally
  Future<void> _storeFollowedRoom(int roomId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final followed = prefs.getStringList(_followedRoomsKey) ?? [];

      final roomIdStr = roomId.toString();
      if (!followed.contains(roomIdStr)) {
        followed.add(roomIdStr);
        await prefs.setStringList(_followedRoomsKey, followed);
      }
    } catch (e) {
      print('[SubscriptionManager] Failed to store followed room: $e');
      rethrow;
    }
  }

  /// Remove followed user from local storage
  Future<void> _removeFollowedUser(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final followed = prefs.getStringList(_followedUsersKey) ?? [];

      followed.remove(userId.toString());
      await prefs.setStringList(_followedUsersKey, followed);
    } catch (e) {
      print('[SubscriptionManager] Failed to remove followed user: $e');
      rethrow;
    }
  }

  /// Remove followed room from local storage
  Future<void> _removeFollowedRoom(int roomId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final followed = prefs.getStringList(_followedRoomsKey) ?? [];

      followed.remove(roomId.toString());
      await prefs.setStringList(_followedRoomsKey, followed);
    } catch (e) {
      print('[SubscriptionManager] Failed to remove followed room: $e');
      rethrow;
    }
  }

  /// Get locally stored followed rooms
  Future<List<int>> _getLocalFollowedRooms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rooms = prefs.getStringList(_followedRoomsKey) ?? [];
      return rooms.map((id) => int.parse(id)).toList();
    } catch (e) {
      print('[SubscriptionManager] Failed to get followed rooms: $e');
      return [];
    }
  }

  /// Get locally stored followed users
  Future<List<int>> _getLocalFollowedUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final users = prefs.getStringList(_followedUsersKey) ?? [];
      return users.map((id) => int.parse(id)).toList();
    } catch (e) {
      print('[SubscriptionManager] Failed to get followed users: $e');
      return [];
    }
  }

  /// Update last sync timestamp
  Future<void> _updateLastSyncTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastSyncKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('[SubscriptionManager] Failed to update sync time: $e');
    }
  }

  /// Check if sync is in progress
  Future<bool> _isSyncInProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_syncInProgressKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Set sync in progress flag
  Future<void> _setSyncInProgress(bool inProgress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_syncInProgressKey, inProgress);
    } catch (e) {
      print('[SubscriptionManager] Failed to set sync progress: $e');
    }
  }
}
