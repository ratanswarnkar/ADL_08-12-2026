import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import '../models/room_gift_state.dart';
import '../repository/room_gift_repository.dart';
import '../models/room_gift_category.dart';
import '../models/room_gift_subcategory.dart';

class RoomGiftController extends StateNotifier<RoomGiftState> {
  RoomGiftController() : super(const RoomGiftState()) {
    _initialize();
  }

  final RoomGiftRepository _repository = RoomGiftRepository();

  Future<void> _initialize() async {
    await loadRoomGiftData();
  }

  Future<void> loadRoomGiftData() async {
    state = state.copyWith(status: RoomGiftStatus.loading);

    try {
      final categories = await _repository.getRoomGiftCategories();
      final subcategories = await _repository.getRoomGiftSubcategories();
      final gifts = await _repository.getRoomGifts();

      state = state.copyWith(
        status: RoomGiftStatus.loaded,
        categories: categories,
        subcategories: subcategories,
        gifts: gifts,
      );
    } catch (e) {
      state = state.copyWith(
        status: RoomGiftStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void selectCategory(RoomGiftCategory category) {
    state = state.copyWith(
      selectedCategory: category,
      selectedSubcategory: null, // Reset subcategory when category changes
    );
  }

  void selectSubcategory(RoomGiftSubcategory subcategory) {
    state = state.copyWith(selectedSubcategory: subcategory);
  }

  void clearSelection() {
    state = state.copyWith(
      selectedCategory: null,
      selectedSubcategory: null,
    );
  }

  Future<List<RoomGiftSubcategory>> getSubcategoriesForSelectedCategory() async {
    final selectedCategory = state.selectedCategory;
    if (selectedCategory == null) return [];

    return await _repository.getSubcategoriesForCategory(selectedCategory.id);
  }

  Future<List<dynamic>> getRoomGiftsForSelection() async {
    final selectedSubcategory = state.selectedSubcategory;
    final selectedCategory = state.selectedCategory;

    if (selectedSubcategory != null) {
      return await _repository.getRoomGiftsForSubcategory(selectedSubcategory.id);
    } else if (selectedCategory != null) {
      return await _repository.getRoomGiftsForCategory(selectedCategory.id);
    }

    return state.gifts;
  }

  Future<List<RoomGiftSubcategory>> getSubcategoriesForCategory(int categoryId) async {
    return await _repository.getSubcategoriesForCategory(categoryId);
  }

  // Refresh data from local storage
  Future<void> refreshData() async {
    await loadRoomGiftData();
  }
}

// Providers
final roomGiftControllerProvider =
    StateNotifierProvider<RoomGiftController, RoomGiftState>(
  (ref) => RoomGiftController(),
);

final roomGiftCategoriesProvider = Provider((ref) {
  final state = ref.watch(roomGiftControllerProvider);
  return state.categories;
});

final roomGiftSubcategoriesProvider = Provider((ref) {
  final state = ref.watch(roomGiftControllerProvider);
  return state.subcategories;
});

final roomGiftsProvider = Provider((ref) {
  final state = ref.watch(roomGiftControllerProvider);
  return state.gifts;
});

final selectedRoomGiftCategoryProvider = Provider((ref) {
  final state = ref.watch(roomGiftControllerProvider);
  return state.selectedCategory;
});

final selectedRoomGiftSubcategoryProvider = Provider((ref) {
  final state = ref.watch(roomGiftControllerProvider);
  return state.selectedSubcategory;
});

final subcategoriesForSelectedRoomGiftCategoryProvider = FutureProvider((ref) async {
  final controller = ref.watch(roomGiftControllerProvider.notifier);
  return await controller.getSubcategoriesForSelectedCategory();
});

final roomGiftsForSelectionProvider = FutureProvider((ref) async {
  final controller = ref.watch(roomGiftControllerProvider.notifier);
  return await controller.getRoomGiftsForSelection();
});
