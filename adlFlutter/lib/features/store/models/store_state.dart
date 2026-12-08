import '../../../features/settings/models/gift_category.dart';
import '../../../features/settings/models/gift_subcategory.dart';
import '../../../features/settings/models/gift.dart';

enum StoreStatus { initial, loading, loaded, error }

class StoreState {
  final StoreStatus status;
  final List<GiftCategory> categories;
  final List<GiftSubcategory> subcategories;
  final List<Gift> gifts;
  final GiftCategory? selectedCategory;
  final GiftSubcategory? selectedSubcategory;
  final String? errorMessage;

  const StoreState({
    this.status = StoreStatus.initial,
    this.categories = const [],
    this.subcategories = const [],
    this.gifts = const [],
    this.selectedCategory,
    this.selectedSubcategory,
    this.errorMessage,
  });

  StoreState copyWith({
    StoreStatus? status,
    List<GiftCategory>? categories,
    List<GiftSubcategory>? subcategories,
    List<Gift>? gifts,
    GiftCategory? selectedCategory,
    GiftSubcategory? selectedSubcategory,
    String? errorMessage,
  }) {
    return StoreState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      subcategories: subcategories ?? this.subcategories,
      gifts: gifts ?? this.gifts,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSubcategory: selectedSubcategory ?? this.selectedSubcategory,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  List<GiftSubcategory> getSubcategoriesForCategory(int categoryId) {
    return subcategories.where((sub) => sub.categoryId == categoryId).toList();
  }

  List<Gift> getGiftsForCategory(int categoryId) {
    return gifts.where((gift) => gift.categoryId == categoryId).toList();
  }

  List<Gift> getGiftsForSubcategory(int subcategoryId) {
    return gifts.where((gift) => gift.subcategoryId == subcategoryId).toList();
  }
}
