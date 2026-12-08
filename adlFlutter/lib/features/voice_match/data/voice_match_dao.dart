import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_manager.dart';
import '../models/voice_match_user.dart';

class VoiceMatchDao {
  static const String tableVoiceMatchUsers = 'voice_match_users';

  Future<Database> get _db => DatabaseManager().database;

  /// Ensure the voice_match_users table exists
  Future<void> _ensureTableExists() async {
    final db = await _db;
    const createTableSql = '''
      CREATE TABLE IF NOT EXISTS voice_match_users (
        id INTEGER PRIMARY KEY,
        json TEXT,
        created_at TEXT,
        updated_at TEXT,
        is_deleted INTEGER DEFAULT 0
      )
    ''';
    await db.execute(createTableSql);
  }

  /// Save voice match users to database
  Future<void> saveUsers(List<VoiceMatchUser> users) async {
    await _ensureTableExists();
    final db = await _db;
    final batch = db.batch();

    for (final user in users) {
      batch.insert(
        tableVoiceMatchUsers,
        {
          'id': user.id,
          'json': jsonEncode(user.toJson()),
          'created_at': user.createdAt.toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
          'is_deleted': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Get cached voice match users from database
  Future<List<VoiceMatchUser>> getCachedUsers({
    int? limit,
    int? offset,
    bool includeDeleted = false,
  }) async {
    await _ensureTableExists();
    final db = await _db;
    final whereClause = includeDeleted
        ? null
        : 'is_deleted = 0';

    final result = await db.query(
      tableVoiceMatchUsers,
      where: whereClause,
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );

    return result.map((row) {
      final jsonData = jsonDecode(row['json'] as String);
      return VoiceMatchUser.fromJson(jsonData as Map<String, dynamic>);
    }).toList();
  }

  /// Get user by ID
  Future<VoiceMatchUser?> getUserById(int userId) async {
    await _ensureTableExists();
    final db = await _db;
    final result = await db.query(
      tableVoiceMatchUsers,
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [userId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final jsonData = jsonDecode(result.first['json'] as String);
      return VoiceMatchUser.fromJson(jsonData as Map<String, dynamic>);
    }
    return null;
  }

  /// Mark user as deleted
  Future<void> markUserAsDeleted(int userId) async {
    await _ensureTableExists();
    final db = await _db;
    await db.update(
      tableVoiceMatchUsers,
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Clear old cached users (keep only recent ones)
  Future<void> clearOldUsers({int keepCount = 100}) async {
    await _ensureTableExists();
    final db = await _db;

    // Get all user IDs ordered by creation date (newest first)
    final result = await db.query(
      tableVoiceMatchUsers,
      columns: ['id'],
      orderBy: 'created_at DESC',
      offset: keepCount,
    );

    if (result.isNotEmpty) {
      final idsToDelete = result.map((row) => row['id'] as int).toList();
      await db.delete(
        tableVoiceMatchUsers,
        where: 'id IN (${List.filled(idsToDelete.length, '?').join(',')})',
        whereArgs: idsToDelete,
      );
    }
  }

  /// Get user count
  Future<int> getUserCount() async {
    await _ensureTableExists();
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableVoiceMatchUsers WHERE is_deleted = 0',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Replace all users (useful for full refresh)
  Future<void> replaceAllUsers(List<VoiceMatchUser> users) async {
    await _ensureTableExists();
    final db = await _db;
    await db.transaction((txn) async {
      // Clear existing users
      await txn.delete(tableVoiceMatchUsers);

      // Insert new users
      final batch = txn.batch();
      for (final user in users) {
        batch.insert(
          tableVoiceMatchUsers,
          {
            'id': user.id,
            'json': jsonEncode(user.toJson()),
            'created_at': user.createdAt.toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
            'is_deleted': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }
}
