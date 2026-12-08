import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import '../repository/cart_repository.dart';
import 'package:state_notifier/state_notifier.dart';

enum AddToCartStatus { initial, loading, success, error }

class AddToCartState {
  final AddToCartStatus status;
  final String? errorMessage;
  final String? successMessage;

  const AddToCartState({
    this.status = AddToCartStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  AddToCartState copyWith({
    AddToCartStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return AddToCartState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class AddToCartController extends StateNotifier<AddToCartState> {
  AddToCartController(this.ref) : super(const AddToCartState());

  final Ref ref;
  final CartRepository _repository = CartRepository();

  /// Adds product to cart. Accepts either a payload map or specific params.
  Future<bool> addToCart({required Map<String, dynamic> payload}) async {
    state = state.copyWith(status: AddToCartStatus.loading);

    try {
      final apiResponse = await _repository.addToCart(payload);

      if (apiResponse.isSuccess) {
        // Try to extract message
        String msg = 'Added to cart successfully';
        if (apiResponse.data is Map<String, dynamic>) {
          msg = apiResponse.data['message'] as String? ?? msg;
        }

        state = state.copyWith(status: AddToCartStatus.success, successMessage: msg);
        return true;
      } else {
        String err = 'Failed to add to cart';
        if (apiResponse.error != null && apiResponse.error!.message.isNotEmpty) {
          err = apiResponse.error!.message;
        } else if (apiResponse.data is Map<String, dynamic>) {
          final d = apiResponse.data as Map<String, dynamic>;
          err = d['message'] as String? ?? d['error'] as String? ?? err;
        }

        state = state.copyWith(status: AddToCartStatus.error, errorMessage: err);
        return false;
      }
    } catch (e) {
      state = state.copyWith(status: AddToCartStatus.error, errorMessage: e.toString());
      return false;
    }
  }

  void reset() {
    state = const AddToCartState();
  }
}

final addToCartControllerProvider =
    StateNotifierProvider<AddToCartController, AddToCartState>((ref) {
  return AddToCartController(ref);
});
