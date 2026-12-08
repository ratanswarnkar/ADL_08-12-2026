import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_manager.dart';
import '../../auth/models/user_data.dart';
import '../models/avatar_history.dart';

class AvatarHistoryLocalDataSource {
  static final AvatarHistoryLocalDataSource _instance = AvatarHistoryLocalDataSource._internal();
  factory AvatarHistoryLocalDataSource() => _instance;
  AvatarHistoryLocalDataSource._internal();

  final DatabaseManager _dbManager = DatabaseManager();

  Future<Database> get database async {
    return await _dbManager.database;
  }

  /// Add or update an avatar in history
  Future<void> addAvatarHistory(AvatarHistory avatarHistory) async {
    debugPrint('[AvatarHistoryLocalDataSource] addAvatarHistory() called for user ${avatarHistory.userId}');
    try {
      final db = await database;
      final avatarJson = avatarHistory.toJson();
      debugPrint('[AvatarHistoryLocalDataSource] Saving avatar history: $avatarJson');

      // First, mark all existing avatars for this user as inactive
      await db.update(
        'avatar_history',
        {'is_active': 0},
        where: 'user_id = ?',
        whereArgs: [avatarHistory.userId],
      );

      // Then insert/update the new avatar history entry
      await db.insert(
        'avatar_history',
        avatarJson,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      debugPrint('[AvatarHistoryLocalDataSource] Avatar history saved successfully');
    } catch (e) {
      debugPrint('[AvatarHistoryLocalDataSource] Error saving avatar history: $e');
      rethrow;
    }
  }

  /// Get avatar history for a specific user
  Future<List<AvatarHistory>> getAvatarHistory(int userId) async {
    debugPrint('[AvatarHistoryLocalDataSource] getAvatarHistory() called for user $userId');
    try {
      final db = await database;
      final maps = await db.query(
        'avatar_history',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );

      final avatarHistory = maps.map((map) => AvatarHistory.fromJson(map)).toList();
      debugPrint('[AvatarHistoryLocalDataSource] Found ${avatarHistory.length} avatar history entries');
      return avatarHistory;
    } catch (e) {
      debugPrint('[AvatarHistoryLocalDataSource] Error getting avatar history: $e');
      return [];
    }
  }

  /// Get the current active avatar for a user
  Future<AvatarHistory?> getCurrentAvatar(int userId) async {
    debugPrint('[AvatarHistoryLocalDataSource] getCurrentAvatar() called for user $userId');
    try {
      final db = await database;
      final maps = await db.query(
        'avatar_history',
        where: 'user_id = ? AND is_active = 1',
        whereArgs: [userId],
        limit: 1,
      );

      if (maps.isEmpty) {
        debugPrint('[AvatarHistoryLocalDataSource] No current avatar found');
        return null;
      }

      return AvatarHistory.fromJson(maps.first);
    } catch (e) {
      debugPrint('[AvatarHistoryLocalDataSource] Error getting current avatar: $e');
      return null;
    }
  }

  /// Set an avatar as active (current avatar)
  Future<void> setActiveAvatar(int userId, String avatarUrl) async {
    debugPrint('[AvatarHistoryLocalDataSource] setActiveAvatar() called for user $userId, avatar: $avatarUrl');
    try {
      final db = await database;

      // Mark all avatars as inactive first
      await db.update(
        'avatar_history',
        {'is_active': 0},
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      // Mark the specified avatar as active
      await db.update(
        'avatar_history',
        {'is_active': 1},
        where: 'user_id = ? AND avatar_url = ?',
        whereArgs: [userId, avatarUrl],
      );

      debugPrint('[AvatarHistoryLocalDataSource] Avatar set as active successfully');
    } catch (e) {
      debugPrint('[AvatarHistoryLocalDataSource] Error setting active avatar: $e');
      rethrow;
    }
  }

  /// Delete avatar history for a user (useful for logout/data clearing)
  Future<void> clearAvatarHistory(int userId) async {
    debugPrint('[AvatarHistoryLocalDataSource] clearAvatarHistory() called for user $userId');
    try {
      final db = await database;
      await db.delete(
        'avatar_history',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      debugPrint('[AvatarHistoryLocalDataSource] Avatar history cleared successfully');
    } catch (e) {
      debugPrint('[AvatarHistoryLocalDataSource] Error clearing avatar history: $e');
      rethrow;
    }
  }

  /// Delete all avatar history (for testing/admin purposes)
  Future<void> clearAllAvatarHistory() async {
    debugPrint('[AvatarHistoryLocalDataSource] clearAllAvatarHistory() called');
    try {
      final db = await database;
      await db.delete('avatar_history');
      debugPrint('[AvatarHistoryLocalDataSource] All avatar history cleared successfully');
    } catch (e) {
      debugPrint('[AvatarHistoryLocalDataSource] Error clearing all avatar history: $e');
      rethrow;
    }
  }



}
