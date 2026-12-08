import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_manager.dart';
import '../models/live_room.dart';

class LiveRoomDao {
  static const String tableRooms = 'live_rooms';

  Future<Database> get _db => DatabaseManager().database;

  /// Save rooms to database
  Future<void> saveRooms(List<LiveRoom> rooms) async {
    final db = await _db;
    final batch = db.batch();

    for (final room in rooms) {
      batch.insert(
        tableRooms,
        {
          'id': room.id,
          'json': jsonEncode(room.toJson()),
          'created_at': room.createdAt.toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
          'is_deleted': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Get all live rooms from database
  Future<List<LiveRoom>> getLiveRooms({
    int? limit,
    int? offset,
    bool includeDeleted = false,
  }) async {
    final db = await _db;
    final whereClause = includeDeleted
        ? null
        : 'is_deleted = 0';

    final result = await db.query(
      tableRooms,
      where: whereClause,
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );

    return result.map((row) {
      final jsonString = row['json'] as String;
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return LiveRoom.fromJson(jsonMap);
    }).toList();
  }

  /// Get room by ID
  Future<LiveRoom?> getRoomById(int roomId) async {
    final db = await _db;
    final result = await db.query(
      tableRooms,
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [roomId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final row = result.first;
      final jsonString = row['json'] as String;
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return LiveRoom.fromJson(jsonMap);
    }
    return null;
  }

  /// Update a single room
  Future<void> updateRoom(LiveRoom room) async {
    final db = await _db;
    await db.update(
      tableRooms,
      {
        'json': jsonEncode(room.toJson()),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [room.id],
    );
  }

  /// Mark room as deleted (soft delete)
  Future<void> markRoomAsDeleted(int roomId) async {
    final db = await _db;
    await db.update(
      tableRooms,
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [roomId],
    );
  }

  /// Clear old rooms (keep only recent ones to save space)
  Future<void> clearOldRooms({int keepCount = 50}) async {
    final db = await _db;

    // Get rooms to delete (older than the keep count)
    final roomsToDelete = await db.query(
      tableRooms,
      where: 'is_deleted = 0',
      orderBy: 'created_at DESC',
      offset: keepCount,
    );

    if (roomsToDelete.isNotEmpty) {
      final idsToDelete = roomsToDelete.map((row) => row['id']).toList();
      await db.update(
        tableRooms,
        {'is_deleted': 1},
        where: 'id IN (${List.filled(idsToDelete.length, '?').join(',')})',
        whereArgs: idsToDelete,
      );
    }
  }

  /// Get room count
  Future<int> getRoomCount({bool includeDeleted = false}) async {
    final db = await _db;
    final whereClause = includeDeleted
        ? null
        : 'is_deleted = 0';

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableRooms ${whereClause != null ? 'WHERE $whereClause' : ''}',
      whereClause != null ? [] : null,
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Clear all rooms
  Future<void> clearAllRooms() async {
    final db = await _db;
    await db.delete(tableRooms);
  }

  /// Replace all rooms (useful for full refresh from socket)
  Future<void> replaceAllRooms(List<LiveRoom> rooms) async {
    final db = await _db;
    await db.transaction((txn) async {
      // Clear existing rooms
      await txn.delete(tableRooms);
      // Insert new rooms
      for (final room in rooms) {
        await txn.insert(
          tableRooms,
          {
            'id': room.id,
            'json': jsonEncode(room.toJson()),
            'created_at': room.createdAt.toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
            'is_deleted': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
