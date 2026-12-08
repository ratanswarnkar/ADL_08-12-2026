import 'package:grandMastii/features/e-commerce/data_source/review_remote_data_source.dart';

class ReviewRepository {
  final ReviewRemoteDataSource _remote;

  ReviewRepository({ReviewRemoteDataSource? remote})
    : _remote = remote ?? ReviewRemoteDataSource();

  /// Submits a product review. Throws on failure.
  Future<void> addReview({
    required int productId,
    required int userId,
    required int rating,
    required String review,
  }) async {
    final response = await _remote.addReview(
      productId: productId,
      userId: userId,
      rating: rating,
      review: review,
    );

    if (!response.isSuccess) {
      throw Exception(
        response.error?.message ?? 'Failed to submit review',
      );
    }

    final data = response.data;
    if (data is Map<String, dynamic> && data['success'] == false) {
      throw Exception(data['message']?.toString() ?? 'Failed to submit review');
    }
  }
}
