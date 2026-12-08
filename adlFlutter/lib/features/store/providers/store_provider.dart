import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import '../models/store_state.dart';
import '../repository/store_repository.dart';
import '../../../features/settings/models/gift_category.dart';
import '../../../features/settings/models/gift_subcategory.dart';

class StoreController extends StateNotifier<StoreState> {
  StoreController() : super(const StoreState()) {
    _initialize();
  }

  final StoreRepository _repository = StoreRepository();

  Future<void> _initialize() async {
    await loadStoreData();
  }

  Future<void> loadStoreData() async {
    state = state.copyWith(status: StoreStatus.loading);

    try {
      final categories = await _repository.getGiftCategories();
      final subcategories = await _repository.getGiftSubcategories();
      final gifts = await _repository.getGifts();

      state = state.copyWith(
        status: StoreStatus.loaded,
        categories: categories,
        subcategories: subcategories,
        gifts: gifts,
      );
    } catch (e) {
      state = state.copyWith(
        status: StoreStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void selectCategory(GiftCategory category) {
    state = state.copyWith(
      selectedCategory: category,
      selectedSubcategory: null, // Reset subcategory when category changes
    );
  }

  void selectSubcategory(GiftSubcategory subcategory) {
    state = state.copyWith(selectedSubcategory: subcategory);
  }

  void clearSelection() {
    state = state.copyWith(
      selectedCategory: null,
      selectedSubcategory: null,
    );
  }

  Future<List<GiftSubcategory>> getSubcategoriesForSelectedCategory() async {
    final selectedCategory = state.selectedCategory;
    if (selectedCategory == null) return [];

    return await _repository.getSubcategoriesForCategory(selectedCategory.id);
  }

  Future<List<dynamic>> getGiftsForSelection() async {
    final selectedSubcategory = state.selectedSubcategory;
    final selectedCategory = state.selectedCategory;

    if (selectedSubcategory != null) {
      return await _repository.getGiftsForSubcategory(selectedSubcategory.id);
    } else if (selectedCategory != null) {
      return await _repository.getGiftsForCategory(selectedCategory.id);
    }

    return state.gifts;
  }

  Future<List<GiftSubcategory>> getSubcategoriesForCategory(int categoryId) async {
    return await _repository.getSubcategoriesForCategory(categoryId);
  }

  // Refresh data from local storage
  Future<void> refreshData() async {
    await loadStoreData();
  }
}

// Providers
final storeControllerProvider =
    StateNotifierProvider<StoreController, StoreState>(
  (ref) => StoreController(),
);

final storeCategoriesProvider = Provider((ref) {
  final state = ref.watch(storeControllerProvider);
  return state.categories;
});

final storeSubcategoriesProvider = Provider((ref) {
  final state = ref.watch(storeControllerProvider);
  return state.subcategories;
});

final storeGiftsProvider = Provider((ref) {
  final state = ref.watch(storeControllerProvider);
  return state.gifts;
});

final selectedCategoryProvider = Provider((ref) {
  final state = ref.watch(storeControllerProvider);
  return state.selectedCategory;
});

final selectedSubcategoryProvider = Provider((ref) {
  final state = ref.watch(storeControllerProvider);
  return state.selectedSubcategory;
});

final subcategoriesForSelectedCategoryProvider = FutureProvider((ref) async {
  final controller = ref.watch(storeControllerProvider.notifier);
  return await controller.getSubcategoriesForSelectedCategory();
});

final giftsForSelectionProvider = FutureProvider((ref) async {
  final controller = ref.watch(storeControllerProvider.notifier);
  return await controller.getGiftsForSelection();
});
