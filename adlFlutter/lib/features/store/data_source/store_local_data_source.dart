import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_manager.dart';
import '../../../features/settings/models/gift_category.dart';
import '../../../features/settings/models/gift_subcategory.dart';
import '../../../features/settings/models/gift.dart';

class StoreLocalDataSource {
  final DatabaseManager _db = DatabaseManager();

  Future<List<GiftCategory>> getGiftCategories() async {
    try {
      final db = await _db.database;
      final result = await db.query('gift_categories', orderBy: 'sort_order ASC');

      return result.map((json) => GiftCategory.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<GiftSubcategory>> getGiftSubcategories() async {
    try {
      final db = await _db.database;
      final result = await db.query('gift_subcategories', orderBy: 'sort_order ASC');

      return result.map((json) => GiftSubcategory.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Gift>> getGifts() async {
    try {
      final db = await _db.database;
      final result = await db.query('gifts', orderBy: 'coin_value ASC');

      return result.map((json) => Gift.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<GiftSubcategory>> getSubcategoriesForCategory(int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'gift_subcategories',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        orderBy: 'sort_order ASC',
      );

      return result.map((json) => GiftSubcategory.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Gift>> getGiftsForCategory(int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'gifts',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        orderBy: 'coin_value ASC',
      );

      return result.map((json) => Gift.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Gift>> getGiftsForSubcategory(int subcategoryId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'gifts',
        where: 'subcategory_id = ?',
        whereArgs: [subcategoryId],
        orderBy: 'coin_value ASC',
      );

      return result.map((json) => Gift.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Gift?> getGiftById(int id) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'gifts',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (result.isEmpty) return null;
      return Gift.fromJson(result.first);
    } catch (e) {
      return null;
    }
  }

  /// Persist gifts from profile `purchased_gifts` so backpack can resolve them
  /// after reinstall, even if config catalog has not loaded yet.
  Future<void> upsertGifts(List<Gift> gifts) async {
    if (gifts.isEmpty) return;
    try {
      final db = await _db.database;
      final batch = db.batch();
      final categoryIds = <int>{};

      for (final gift in gifts) {
        if (gift.categoryId > 0) {
          categoryIds.add(gift.categoryId);
        }
      }

      for (final categoryId in categoryIds) {
        final existing = await db.query(
          'gift_categories',
          where: 'id = ?',
          whereArgs: [categoryId],
          limit: 1,
        );
        if (existing.isEmpty) {
          final matching = gifts.firstWhere(
            (g) => g.categoryId == categoryId,
          );
          batch.insert(
            'gift_categories',
            {
              'id': categoryId,
              'name': matching.icon.isNotEmpty ? matching.icon : matching.name,
              'icon': matching.icon,
              'sort_order': 0,
              'status': 1,
              'created_at': matching.createdAt,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }

      for (final gift in gifts) {
        batch.insert(
          'gifts',
          gift.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    } catch (_) {
      // Keep profile fetch successful even if local catalog upsert fails.
    }
  }

  Future<GiftCategory?> getCategoryById(int id) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'gift_categories',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (result.isEmpty) return null;
      return GiftCategory.fromJson(result.first);
    } catch (e) {
      return null;
    }
  }
}
