import 'room_gift_category.dart';
import 'room_gift_subcategory.dart';
import 'room_gift.dart';

enum RoomGiftStatus { initial, loading, loaded, error }

class RoomGiftState {
  final RoomGiftStatus status;
  final List<RoomGiftCategory> categories;
  final List<RoomGiftSubcategory> subcategories;
  final List<RoomGift> gifts;
  final RoomGiftCategory? selectedCategory;
  final RoomGiftSubcategory? selectedSubcategory;
  final String? errorMessage;

  const RoomGiftState({
    this.status = RoomGiftStatus.initial,
    this.categories = const [],
    this.subcategories = const [],
    this.gifts = const [],
    this.selectedCategory,
    this.selectedSubcategory,
    this.errorMessage,
  });

  RoomGiftState copyWith({
    RoomGiftStatus? status,
    List<RoomGiftCategory>? categories,
    List<RoomGiftSubcategory>? subcategories,
    List<RoomGift>? gifts,
    RoomGiftCategory? selectedCategory,
    RoomGiftSubcategory? selectedSubcategory,
    String? errorMessage,
  }) {
    return RoomGiftState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      subcategories: subcategories ?? this.subcategories,
      gifts: gifts ?? this.gifts,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSubcategory: selectedSubcategory ?? this.selectedSubcategory,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  List<RoomGiftSubcategory> getSubcategoriesForCategory(int categoryId) {
    return subcategories.where((sub) => sub.categoryId == categoryId).toList();
  }

  List<RoomGift> getGiftsForCategory(int categoryId) {
    return gifts.where((gift) => gift.categoryId == categoryId).toList();
  }

  List<RoomGift> getGiftsForSubcategory(int subcategoryId) {
    return gifts.where((gift) => gift.subcategoryId == subcategoryId).toList();
  }
}
