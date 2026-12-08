import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/e-commerce/repository/favourite_repository.dart';

class FavouriteItemState {
  final bool isLoading;
  final bool isFavourite;
  final String? message;
  final String? error;

  const FavouriteItemState({
    this.isLoading = false,
    this.isFavourite = false,
    this.message,
    this.error,
  });

  FavouriteItemState copyWith({
    bool? isLoading,
    bool? isFavourite,
    String? message,
    String? error,
  }) {
    return FavouriteItemState(
      isLoading: isLoading ?? this.isLoading,
      isFavourite: isFavourite ?? this.isFavourite,
      message: message,
      error: error,
    );
  }
}

class FavouriteState {
  final Map<int, FavouriteItemState> itemsByProduct;

  const FavouriteState({this.itemsByProduct = const {}});

  FavouriteState copyWith({Map<int, FavouriteItemState>? itemsByProduct}) {
    return FavouriteState(
      itemsByProduct: itemsByProduct ?? this.itemsByProduct,
    );
  }
}

class FavouriteController extends StateNotifier<FavouriteState> {
  FavouriteController() : super(const FavouriteState());

  final FavouriteRepository _repository = FavouriteRepository();

  void setFavouriteState({required int productId, required bool isFavourite}) {
    final current = state.itemsByProduct[productId];
    if (current != null && current.isFavourite == isFavourite) return;

    final updatedMap = Map<int, FavouriteItemState>.from(state.itemsByProduct)
      ..[productId] = FavouriteItemState(
        isLoading: false,
        isFavourite: isFavourite,
        message: current?.message,
        error: current?.error,
      );
    state = state.copyWith(itemsByProduct: updatedMap);
  }

  Future<void> addFavourite({
    required int userId,
    required int productId,
  }) async {
    final current =
        state.itemsByProduct[productId] ?? const FavouriteItemState();
    final nextMap = Map<int, FavouriteItemState>.from(state.itemsByProduct)
      ..[productId] = current.copyWith(
        isLoading: true,
        message: null,
        error: null,
      );
    state = state.copyWith(itemsByProduct: nextMap);

    try {
      final result = await _repository.addFavourite(
        userId: userId,
        productId: productId,
      );

      final updatedMap = Map<int, FavouriteItemState>.from(state.itemsByProduct)
        ..[productId] = FavouriteItemState(
          isLoading: false,
          isFavourite: result.isFavourite,
          message: result.message,
          error: null,
        );
      state = state.copyWith(itemsByProduct: updatedMap);
    } catch (e) {
      final updatedMap = Map<int, FavouriteItemState>.from(state.itemsByProduct)
        ..[productId] = FavouriteItemState(
          isLoading: false,
          isFavourite: current.isFavourite,
          message: null,
          error: e.toString().replaceFirst('Exception: ', ''),
        );
      state = state.copyWith(itemsByProduct: updatedMap);
    }
  }

  void clearMessage(int productId) {
    final current = state.itemsByProduct[productId];
    if (current == null) return;
    final updatedMap = Map<int, FavouriteItemState>.from(state.itemsByProduct)
      ..[productId] = current.copyWith(message: null, error: null);
    state = state.copyWith(itemsByProduct: updatedMap);
  }
}

final favouriteControllerProvider =
    StateNotifierProvider<FavouriteController, FavouriteState>(
      (ref) => FavouriteController(),
    );
