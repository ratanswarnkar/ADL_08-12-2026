import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class SocialMediaRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Create a new post
  Future<ApiResponse<Map<String, dynamic>>> createPost({
    required int userId,
    required String description,
    String? location,
    required bool isCommentEnabled,
    required bool isLikedCountVisible,
    required List<Map<String, dynamic>> media,
    required List<String> tags,
    required String visibility,
  }) async {
    final data = {
      'user_id': userId,
      'description': description,
      if (location != null && location.isNotEmpty) 'location': location,
      'is_comment_enabled': isCommentEnabled,
      'is_liked_count_visible': isLikedCountVisible,
      'images': media,
      'tags': tags,
      'visibility': visibility,
    };

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.createPost,
      data: data,
    );

    return response;
  }

  Future<ApiResponse<Map<String, dynamic>>> likePost({
    required int userId,
    required int postId,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.likePost,
      data: {
        'user_id': userId,
        'post_id': postId,
      },
    );
    return response;
  }

  Future<ApiResponse<Map<String, dynamic>>> deletePost({
    required int userId,
    required int postId,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.deletePost,
      data: {
        'user_id': userId,
        'post_id': postId,
      },
    );
    return response;
  }

  Future<ApiResponse<Map<String, dynamic>>> fetchPostDetails({
    required int postId,
    required int userId,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.postDetails(postId, userId),
    );
    return response;
  }

  Future<ApiResponse<Map<String, dynamic>>> addComment({
    required int userId,
    required int postId,
    required String comment,
    int? parentId,
    int? taggedUserId,
  }) async {
    // Build request data matching API specification:
    // Required parameters:
    // - user_id: int (the user adding the comment)
    // - post_id: int (the post being commented on)
    // - comment: string (the comment text)
    // Optional parameters (only included when provided):
    // - parent_id: int (for replies, the ID of the parent comment)
    // - tagged_user_id: int (when replying to/tagging a specific user)
    final data = <String, dynamic>{
      'user_id': userId,
      'post_id': postId,
      'comment': comment, // Already trimmed in provider
      if (parentId != null) 'parent_id': parentId,
      if (taggedUserId != null) 'tagged_user_id': taggedUserId,
    };

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.addComment,
      data: data,
    );
    return response;
  }

  Future<ApiResponse<Map<String, dynamic>>> followUser({
    required int userId,
    required int followerId,
    int? postId,
  }) async {
    final data = <String, dynamic>{
      'user_id': userId,
      'follower_id': followerId,
      if (postId != null) 'post_id': postId,
    };

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.followUser,
      data: data,
    );
    return response;
  }

  Future<ApiResponse<Map<String, dynamic>>> unfollowUser({
    required int userId,
    required int followerId,
  }) async {
    // TODO: Update with actual unfollow API endpoint
    // For now, assuming it uses the same follow endpoint with unfollow action
    final data = <String, dynamic>{
      'user_id': userId,
      'follower_id': followerId,
      'action': 'unfollow', // Backend might need this
    };

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.followUser, // TODO: Update to unfollow endpoint when available
      data: data,
    );
    return response;
  }
}

