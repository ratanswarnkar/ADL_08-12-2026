import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_manager.dart';
import '../../settings/models/gift.dart';
import '../models/gift_transaction.dart';

class GiftTransactionLocalDataSource {
  final DatabaseManager _dbManager = DatabaseManager();

  Future<Database> get database async {
    return await _dbManager.database;
  }

  /// Save a gift transaction
  Future<void> saveGiftTransaction(GiftTransaction transaction) async {
    final db = await database;
    await db.insert(
      'gift_transactions',
      transaction.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Save multiple gift transactions
  Future<void> saveGiftTransactions(List<GiftTransaction> transactions) async {
    final db = await database;
    final batch = db.batch();

    for (final transaction in transactions) {
      batch.insert(
        'gift_transactions',
        transaction.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Get all gift transactions for a user
  Future<List<GiftTransaction>> getGiftTransactions(int userId) async {
    final db = await database;
    final result = await db.query(
      'gift_transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return result.map((json) => GiftTransaction.fromJson(json)).toList();
  }

  /// Get available gift transactions for a user (is_availble = 1)
  Future<List<GiftTransaction>> getAvailableGiftTransactions(int userId) async {
    final db = await database;
    final result = await db.query(
      'gift_transactions',
      where: 'user_id = ? AND is_availble = ?',
      whereArgs: [userId, 1],
      orderBy: 'created_at DESC',
    );

    return result.map((json) => GiftTransaction.fromJson(json)).toList();
  }

  /// Get gift transaction by ID
  Future<GiftTransaction?> getGiftTransactionById(int transactionId) async {
    final db = await database;
    final result = await db.query(
      'gift_transactions',
      where: 'id = ?',
      whereArgs: [transactionId],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return GiftTransaction.fromJson(result.first);
  }

  /// Delete gift transaction
  Future<void> deleteGiftTransaction(int transactionId) async {
    final db = await database;
    await db.delete(
      'gift_transactions',
      where: 'id = ?',
      whereArgs: [transactionId],
    );
  }

  /// Delete all gift transactions for a user
  Future<void> deleteGiftTransactionsForUser(int userId) async {
    final db = await database;
    await db.delete(
      'gift_transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Restore purchased gifts from profile after reinstall / login.
  /// Keeps existing purchase rows and only inserts missing gift ids.
  Future<void> syncFromPurchasedGifts({
    required int userId,
    required List<Gift> purchasedGifts,
    List<GiftTransaction> apiTransactions = const [],
  }) async {
    if (apiTransactions.isNotEmpty) {
      await saveGiftTransactions(apiTransactions);
    }

    if (purchasedGifts.isEmpty) return;

    final existing = await getGiftTransactions(userId);
    final ownedGiftIds = existing.map((t) => t.giftId).toSet();

    final missing = purchasedGifts
        .where((gift) => !ownedGiftIds.contains(gift.id))
        .map(
          (gift) => GiftTransaction.fromPurchasedGift(
            userId: userId,
            gift: gift,
          ),
        )
        .toList();

    if (missing.isNotEmpty) {
      await saveGiftTransactions(missing);
    }
  }
}
