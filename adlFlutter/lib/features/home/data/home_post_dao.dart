import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_manager.dart';
import '../models/home_feed_models.dart';

class HomePostDao {
  static const String tablePosts = 'posts';
  static const String tableTimelineMeta = 'timeline_meta';

  Future<Database> get _db => DatabaseManager().database;

  /// Save posts for a specific timeline/tab
  Future<void> savePosts(String timelineKey, List<HomePost> posts) async {
    final db = await _db;
    final batch = db.batch();

    for (final post in posts) {
      batch.insert(
        tablePosts,
        {
          'id': post.id,
          'user_id': post.userId,
          'timeline_key': timelineKey,
          'json': jsonEncode(post.toJson()),
          'created_at': post.createdAt?.toIso8601String(),
          'updated_at': post.updatedAt?.toIso8601String(),
          'is_deleted': 0,
          'is_pinned': post.isPinned ? 1 : 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Get posts for a specific timeline/tab with pagination
  Future<List<HomePost>> getPosts(
    String timelineKey, {
    int? limit,
    int? offset,
    bool includeDeleted = false,
  }) async {
    final db = await _db;
    final whereClause = includeDeleted
        ? 'timeline_key = ?'
        : 'timeline_key = ? AND is_deleted = 0';

    final result = await db.query(
      tablePosts,
      where: whereClause,
      whereArgs: [timelineKey],
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );

    return result.map((row) {
      final jsonString = row['json'] as String;
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return HomePost.fromJson(jsonMap);
    }).toList();
  }

  /// Update timeline metadata (cursor, snapshot, etc.)
  Future<void> updateTimelineMeta(
    String timelineKey, {
    String? snapshotId,
    String? nextCursor,
  }) async {
    final db = await _db;
    await db.insert(
      tableTimelineMeta,
      {
        'timeline_key': timelineKey,
        'snapshot_id': snapshotId,
        'next_cursor': nextCursor,
        'last_fetched_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get timeline metadata
  Future<Map<String, dynamic>?> getTimelineMeta(String timelineKey) async {
    final db = await _db;
    final result = await db.query(
      tableTimelineMeta,
      where: 'timeline_key = ?',
      whereArgs: [timelineKey],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  /// Mark post as deleted (soft delete)
  Future<void> markPostAsDeleted(int postId) async {
    final db = await _db;
    await db.update(
      tablePosts,
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [postId],
    );
  }

  /// Mark post as liked/unliked
  Future<void> updatePostLike(int postId, bool isLiked, int likeCount) async {
    final db = await _db;

    // Get current post JSON
    final result = await db.query(
      tablePosts,
      where: 'id = ?',
      whereArgs: [postId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final row = result.first;
      final jsonString = row['json'] as String;
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      json['is_liked'] = isLiked;
      json['like_count'] = likeCount;

      await db.update(
        tablePosts,
        {
          'json': jsonEncode(json),
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [postId],
      );
    }
  }

  /// Update post comment count
  Future<void> updatePostCommentCount(int postId, int commentCount) async {
    final db = await _db;

    final result = await db.query(
      tablePosts,
      where: 'id = ?',
      whereArgs: [postId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final row = result.first;
      final jsonString = row['json'] as String;
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      json['comment_count'] = commentCount;

      await db.update(
        tablePosts,
        {
          'json': jsonEncode(json),
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [postId],
      );
    }
  }

  /// Update follow status for a specific post
  Future<void> updatePostFollowStatus(int postId, bool isFollowing) async {
    final db = await _db;

    final result = await db.query(
      tablePosts,
      where: 'id = ?',
      whereArgs: [postId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final row = result.first;
      final jsonString = row['json'] as String;
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      json['is_following'] = isFollowing;

      await db.update(
        tablePosts,
        {
          'json': jsonEncode(json),
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [postId],
      );
    }
  }

  /// Update follow status for all posts by a specific user
  Future<void> updateUserFollowStatus(int userId, bool isFollowing) async {
    final db = await _db;

    final result = await db.query(
      tablePosts,
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
    );

    if (result.isNotEmpty) {
      final batch = db.batch();
      for (final row in result) {
        final jsonString = row['json'] as String;
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        json['is_following'] = isFollowing;

        batch.update(
          tablePosts,
          {
            'json': jsonEncode(json),
            'updated_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }
      await batch.commit(noResult: true);
    }
  }

  /// Clear old posts (keep only recent ones to save space)
  Future<void> clearOldPosts(String timelineKey, {int keepCount = 100}) async {
    final db = await _db;

    // Get posts to delete (older than the keep count)
    final postsToDelete = await db.query(
      tablePosts,
      where: 'timeline_key = ? AND is_deleted = 0',
      whereArgs: [timelineKey],
      orderBy: 'created_at DESC',
      offset: keepCount,
    );

    if (postsToDelete.isNotEmpty) {
      final idsToDelete = postsToDelete.map((row) => row['id']).toList();
      await db.update(
        tablePosts,
        {'is_deleted': 1},
        where: 'id IN (${List.filled(idsToDelete.length, '?').join(',')})',
        whereArgs: idsToDelete,
      );
    }
  }

  /// Get post count for a timeline
  Future<int> getPostCount(String timelineKey, {bool includeDeleted = false}) async {
    final db = await _db;
    final whereClause = includeDeleted
        ? 'timeline_key = ?'
        : 'timeline_key = ? AND is_deleted = 0';

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tablePosts WHERE $whereClause',
      [timelineKey],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Check if timeline has more data available
  Future<bool> hasMoreData(String timelineKey) async {
    final meta = await getTimelineMeta(timelineKey);
    final nextCursor = meta?['next_cursor'];
    return nextCursor != null && nextCursor.toString().isNotEmpty;
  }
}
