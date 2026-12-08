import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/family_post.dart';
import 'package:grandMastii/features/family/models/create_family_post.dart';
import 'package:grandMastii/features/family/models/family_post_like_toggle.dart';
import 'package:grandMastii/features/family/models/family_post_details.dart';
import 'package:grandMastii/features/family/models/family_post_comment_request.dart';

class FamilyPostsRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<FamilyPostsResponse>> getFamilyPosts(int familyId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.familyPosts(familyId),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed = FamilyPostsResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse family posts: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to load family posts'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  Future<ApiResponse<CreateFamilyPostResponse>> createFamilyPost(
    CreateFamilyPostRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.createFamilyPost,
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed =
              CreateFamilyPostResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse create family post: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to create family post'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  Future<ApiResponse<FamilyPostLikeToggleResponse>> toggleLike({
    required int postId,
    required int userId,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.familyPostLikeToggle,
        data: {
          'post_id': postId,
          'user_id': userId,
        },
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed =
              FamilyPostLikeToggleResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse like toggle: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to toggle like'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  Future<ApiResponse<FamilyPostDetailsResponse>> getPostDetails(
    int postId,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.familyPostDetails(postId),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed =
              FamilyPostDetailsResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse post details: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to load post details'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  Future<ApiResponse<FamilyPostCommentResponse>> addComment(
    FamilyPostCommentRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.familyPostComment,
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed =
              FamilyPostCommentResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse comment response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to add comment'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}

