import '../data_source/store_local_data_source.dart';
import '../../../features/settings/models/gift_category.dart';
import '../../../features/settings/models/gift_subcategory.dart';
import '../../../features/settings/models/gift.dart';

class StoreRepository {
  final StoreLocalDataSource _localDataSource = StoreLocalDataSource();

  Future<List<GiftCategory>> getGiftCategories() async {
    return await _localDataSource.getGiftCategories();
  }

  Future<List<GiftSubcategory>> getGiftSubcategories() async {
    return await _localDataSource.getGiftSubcategories();
  }

  Future<List<Gift>> getGifts() async {
    return await _localDataSource.getGifts();
  }

  Future<List<GiftSubcategory>> getSubcategoriesForCategory(int categoryId) async {
    return await _localDataSource.getSubcategoriesForCategory(categoryId);
  }

  Future<List<Gift>> getGiftsForCategory(int categoryId) async {
    return await _localDataSource.getGiftsForCategory(categoryId);
  }

  Future<List<Gift>> getGiftsForSubcategory(int subcategoryId) async {
    return await _localDataSource.getGiftsForSubcategory(subcategoryId);
  }
}
