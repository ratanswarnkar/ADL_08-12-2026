import 'package:grandMastii/core/api/models/api_response.dart';

import '../data_source/feedback_remote_data_source.dart';
import '../models/feedback_submit_request.dart';
import '../models/my_feedback_item.dart';

class FeedbackRepository {
  final FeedbackRemoteDataSource _remoteDataSource = FeedbackRemoteDataSource();

  Future<ApiResponse<Map<String, dynamic>>> submitFeedback({
    required int userId,
    required String message,
  }) async {
    final request = FeedbackSubmitRequest(
      userId: userId,
      type: 'feedback',
      message: message,
    );
    return _remoteDataSource.submitFeedback(request);
  }

  Future<ApiResponse<List<MyFeedbackItem>>> getMyFeedbacks({
    required int userId,
  }) async {
    final response = await _remoteDataSource.getMyFeedbacks(userId: userId);
    if (!response.isSuccess || response.data == null) {
      return ApiResponse.error(
        response.error ??
            ApiError.networkError('Failed to fetch feedback list'),
      );
    }

    final rawList = response.data!['data'] as List? ?? [];
    final feedbacks = rawList
        .whereType<Map>()
        .map((e) => MyFeedbackItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return ApiResponse.success(feedbacks, response.statusCode);
  }
}
