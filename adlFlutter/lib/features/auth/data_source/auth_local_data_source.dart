import 'package:flutter/cupertino.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/api/services/token_service.dart';
import '../../../../core/database/database_manager.dart';
import '../models/user_data.dart';

class AuthLocalDataSource {
  static final AuthLocalDataSource _instance = AuthLocalDataSource._internal();
  factory AuthLocalDataSource() => _instance;
  AuthLocalDataSource._internal();

  final DatabaseManager _dbManager = DatabaseManager();
  final TokenService _tokenService = TokenService();

  Future<int?> _loggedInUserIdFromToken() async {
    final raw = await _tokenService.getUserId();
    if (raw == null || raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  /// Logged-in account id from the current token, or null if signed out.
  Future<int?> getLoggedInUserId() => _loggedInUserIdFromToken();

  /// Save user data locally (single active session user).
  Future<void> saveUser(UserData user) async {
    debugPrint(
      '[AuthLocalDataSource] saveUser() called - id: ${user.id}, name: ${user.name}, username: ${user.username}, email: ${user.email}',
    );
    try {
      final db = await database;
      final userJson = user.toJson();
      debugPrint('[AuthLocalDataSource] Saving user JSON: $userJson');
      final tokenUserId = await _loggedInUserIdFromToken();
      if (tokenUserId == null || tokenUserId != user.id) {
        debugPrint(
          '[AuthLocalDataSource] Refusing to save user ${user.id} '
          '(token user: $tokenUserId)',
        );
        return;
      }

      await db.transaction((txn) async {
        await txn.delete('users', where: 'id != ?', whereArgs: [user.id]);
        await txn.insert(
          'users',
          userJson,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      });
      debugPrint('[AuthLocalDataSource] User saved successfully');

      // Verify immediately after save
      final saved = await getCurrentUser();
      debugPrint(
        '[AuthLocalDataSource] Immediately after save - id: ${saved?.id}, name: ${saved?.name}, username: ${saved?.username}',
      );
    } catch (e) {
      debugPrint('[AuthLocalDataSource] Error saving user: $e');
      rethrow;
    }
  }

  Future<Database> get database async {
    return await _dbManager.database;
  }

  /// Get user by email
  Future<UserData?> getUserByEmail(String email) async {
    debugPrint('[AuthLocalDataSource] getUserByEmail() called for: $email');
    try {
      final db = await database;
      final maps = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );

      if (maps.isEmpty) {
        debugPrint('[AuthLocalDataSource] User not found in local database');
        return null;
      }

      debugPrint('[AuthLocalDataSource] User found in local database');
      return UserData.fromJson(maps.first);
    } catch (e) {
      debugPrint('[AuthLocalDataSource] Error getting user: $e');
      return null;
    }
  }

  /// Get user by ID
  Future<UserData?> getUserById(int id) async {
    debugPrint('[AuthLocalDataSource] getUserById() called for: $id');
    try {
      final db = await database;
      final maps = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isEmpty) {
        debugPrint('[AuthLocalDataSource] User not found in local database');
        return null;
      }

      debugPrint('[AuthLocalDataSource] User found in local database');
      return UserData.fromJson(maps.first);
    } catch (e) {
      debugPrint('[AuthLocalDataSource] Error getting user: $e');
      return null;
    }
  }

  /// Get the logged-in user. Never returns a leftover row from a previous account.
  Future<UserData?> getCurrentUser() async {
    debugPrint('[AuthLocalDataSource] getCurrentUser() called');
    try {
      final tokenUserId = await _loggedInUserIdFromToken();
      if (tokenUserId == null) {
        debugPrint('[AuthLocalDataSource] No token user id, returning null');
        return null;
      }

      final db = await database;
      final maps = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [tokenUserId],
        limit: 1,
      );
      if (maps.isEmpty) {
        debugPrint(
          '[AuthLocalDataSource] No row for token id=$tokenUserId',
        );
        return null;
      }

      debugPrint(
        '[AuthLocalDataSource] Current user found by token id=$tokenUserId',
      );
      return UserData.fromJson(maps.first);
    } catch (e) {
      debugPrint('[AuthLocalDataSource] Error getting current user: $e');
      return null;
    }
  }

  /// Clear all user data
  Future<void> clearUserData() async {
    debugPrint('[AuthLocalDataSource] clearUserData() called');
    try {
      final db = await database;
      await db.delete('users');
      debugPrint('[AuthLocalDataSource] User data cleared successfully');
    } catch (e) {
      debugPrint('[AuthLocalDataSource] Error clearing user data: $e');
      rethrow;
    }
  }
}
