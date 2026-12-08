import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/e-commerce/repository/review_repository.dart';

// ─── State ────────────────────────────────────────────────────────────────────

enum ReviewStatus { idle, loading, success, error }

class ReviewState {
  final ReviewStatus status;
  final String? errorMessage;

  const ReviewState({this.status = ReviewStatus.idle, this.errorMessage});

  ReviewState copyWith({ReviewStatus? status, String? errorMessage}) {
    return ReviewState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isLoading => status == ReviewStatus.loading;
  bool get isSuccess => status == ReviewStatus.success;
  bool get isError => status == ReviewStatus.error;
}

// ─── Controller ───────────────────────────────────────────────────────────────

class ReviewController extends StateNotifier<ReviewState> {
  ReviewController() : super(const ReviewState());

  final ReviewRepository _repository = ReviewRepository();

  Future<void> submit({
    required int productId,
    required int userId,
    required int rating,
    required String review,
  }) async {
    state = const ReviewState(status: ReviewStatus.loading);
    try {
      await _repository.addReview(
        productId: productId,
        userId: userId,
        rating: rating,
        review: review,
      );
      state = const ReviewState(status: ReviewStatus.success);
    } catch (e) {
      state = ReviewState(
        status: ReviewStatus.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void reset() {
    state = const ReviewState();
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final reviewControllerProvider =
    StateNotifierProvider<ReviewController, ReviewState>(
      (ref) => ReviewController(),
    );
