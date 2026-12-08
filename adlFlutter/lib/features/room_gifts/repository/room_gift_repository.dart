import '../data_source/room_gift_local_data_source.dart';
import '../models/room_gift_category.dart';
import '../models/room_gift_subcategory.dart';
import '../models/room_gift.dart';

class RoomGiftRepository {
  final RoomGiftLocalDataSource _localDataSource = RoomGiftLocalDataSource();

  Future<List<RoomGiftCategory>> getRoomGiftCategories() async {
    return await _localDataSource.getRoomGiftCategories();
  }

  Future<List<RoomGiftSubcategory>> getRoomGiftSubcategories() async {
    return await _localDataSource.getRoomGiftSubcategories();
  }

  Future<List<RoomGift>> getRoomGifts() async {
    return await _localDataSource.getRoomGifts();
  }

  Future<List<RoomGiftSubcategory>> getSubcategoriesForCategory(int categoryId) async {
    return await _localDataSource.getSubcategoriesForCategory(categoryId);
  }

  Future<List<RoomGift>> getRoomGiftsForCategory(int categoryId) async {
    return await _localDataSource.getRoomGiftsForCategory(categoryId);
  }

  Future<List<RoomGift>> getRoomGiftsForSubcategory(int subcategoryId) async {
    return await _localDataSource.getRoomGiftsForSubcategory(subcategoryId);
  }
}
