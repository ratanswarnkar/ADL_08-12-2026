import '../../../core/database/database_manager.dart';
import '../models/room_gift_category.dart';
import '../models/room_gift_subcategory.dart';
import '../models/room_gift.dart';

class RoomGiftLocalDataSource {
  final DatabaseManager _db = DatabaseManager();

  Future<List<RoomGiftCategory>> getRoomGiftCategories() async {
    try {
      final db = await _db.database;
      final result = await db.query('room_gift_categories', orderBy: 'sort_order ASC');

      return result.map((json) => RoomGiftCategory.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<RoomGiftSubcategory>> getRoomGiftSubcategories() async {
    try {
      final db = await _db.database;
      final result = await db.query('room_gift_subcategories', orderBy: 'sort_order ASC');

      return result.map((json) => RoomGiftSubcategory.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<RoomGift>> getRoomGifts() async {
    try {
      final db = await _db.database;
      final result = await db.query('room_gifts', orderBy: 'coin_value ASC');

      return result.map((json) => RoomGift.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<RoomGiftSubcategory>> getSubcategoriesForCategory(int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'room_gift_subcategories',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        orderBy: 'sort_order ASC',
      );

      return result.map((json) => RoomGiftSubcategory.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<RoomGift>> getRoomGiftsForCategory(int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'room_gifts',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        orderBy: 'coin_value ASC',
      );

      return result.map((json) => RoomGift.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<RoomGift>> getRoomGiftsForSubcategory(int subcategoryId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'room_gifts',
        where: 'subcategory_id = ?',
        whereArgs: [subcategoryId],
        orderBy: 'coin_value ASC',
      );

      return result.map((json) => RoomGift.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }
}
