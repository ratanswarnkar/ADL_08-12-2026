import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_manager.dart';
import '../models/question.dart';

/// Local data source for test results using SQLite
class TestLocalDataSource {
  final DatabaseManager _dbManager = DatabaseManager();

  /// Get test results for a user from local database
  Future<List<TestResultHistory>> getTestResults(int userId) async {
    final db = await _dbManager.database;

    // Ensure tables exist (migration safety check)
    await _ensureTablesExist(db);

    final results = await db.query(
      'test_results',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return results.map((result) => TestResultHistory.fromJson(result)).toList();
  }

  /// Get final analytics for a user from local database
  Future<FinalAnalytics?> getFinalAnalytics(int userId) async {
    final db = await _dbManager.database;

    // Ensure tables exist (migration safety check)
    await _ensureTablesExist(db);

    final result = await db.query(
      'user_analytics',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final analyticsData = result.first['analytics_data'] as String?;
      if (analyticsData != null && analyticsData.isNotEmpty) {
        final Map<String, dynamic> analyticsJson = jsonDecode(analyticsData);
        return FinalAnalytics.fromJson(analyticsJson);
      }
    }
    return null;
  }

  /// Save final analytics for a user
  Future<void> saveFinalAnalytics(int userId, FinalAnalytics analytics) async {
    final db = await _dbManager.database;

    // Ensure tables exist (migration safety check)
    await _ensureTablesExist(db);

    final analyticsJson = jsonEncode({
      'finalPercent': analytics.finalPercent,
      'totalTests': analytics.totalTests,
      'bestPercent': analytics.bestPercent,
      'lowestPercent': analytics.lowestPercent,
      'averagePercent': analytics.averagePercent,
      'rating': analytics.rating,
      'lastTest': analytics.lastTest != null ? {
        'testId': analytics.lastTest!.testId,
        'testTitle': analytics.lastTest!.testTitle,
        'percent': analytics.lastTest!.percent,
        'date': analytics.lastTest!.date,
      } : null,
      'trend': analytics.trend,
    });

    await db.insert(
      'user_analytics',
      {
        'user_id': userId,
        'analytics_data': analyticsJson,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Ensure required tables exist (safety check for migrations)
  Future<void> _ensureTablesExist(Database db) async {
    const userAnalyticsCreateSql = '''
      CREATE TABLE IF NOT EXISTS user_analytics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL UNIQUE,
        analytics_data TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''';

    await _dbManager.ensureTableExists('user_analytics', userAnalyticsCreateSql);
  }

  /// Save test result to local database
  Future<void> saveTestResult(int userId, TestResultHistory result) async {
    final db = await _dbManager.database;

    await db.insert(
      'test_results',
      {
        'user_id': userId,
        'test_id': result.testId,
        'result_label': result.resultLabel,
        'result_data': '{"totalScore":${result.resultData.totalScore},"maxScore":${result.resultData.maxScore},"percent":${result.resultData.percent}}',
        'created_at': result.createdAt,
        'title': result.title,
        'description': result.description,
        'image': result.image,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Save multiple test results to local database
  Future<void> saveTestResults(int userId, List<TestResultHistory> results) async {
    final db = await _dbManager.database;

    final batch = db.batch();
    for (final result in results) {
      batch.insert(
        'test_results',
        {
          'user_id': userId,
          'test_id': result.testId,
          'result_label': result.resultLabel,
          'result_data': '{"totalScore":${result.resultData.totalScore},"maxScore":${result.resultData.maxScore},"percent":${result.resultData.percent}}',
          'created_at': result.createdAt,
          'title': result.title,
          'description': result.description,
          'image': result.image,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Check if a user has already taken a specific test
  Future<bool> hasUserTakenTest(int userId, int testId) async {
    final db = await _dbManager.database;
    final result = await db.query(
      'test_results',
      where: 'user_id = ? AND test_id = ?',
      whereArgs: [userId, testId],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  /// Clear all test results for a user
  Future<void> clearUserResults(int userId) async {
    final db = await _dbManager.database;
    await db.delete(
      'test_results',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Delete a specific test result for a user
  Future<void> deleteTestResult(int userId, int testId) async {
    final db = await _dbManager.database;

    // Ensure tables exist (migration safety check)
    await _ensureTablesExist(db);

    await db.delete(
      'test_results',
      where: 'user_id = ? AND test_id = ?',
      whereArgs: [userId, testId],
    );
  }

  /// Clear all test results (for testing purposes)
  Future<void> clearAllResults() async {
    final db = await _dbManager.database;
    await db.delete('test_results');
  }

  /// Get count of test results for a user
  Future<int> getUserResultsCount(int userId) async {
    final db = await _dbManager.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM test_results WHERE user_id = ?',
      [userId],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }
}