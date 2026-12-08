import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/user_profile_response.dart';
import '../models/profile_update_request.dart';
import '../models/followers_following_response.dart';

class ProfileRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Get user profile by user ID
  Future<ApiResponse<UserProfileResponse>> getProfile(int id, int currentUserId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.currentUserData(id, currentUserId),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final profileResponse = UserProfileResponse.fromJson(response.data!);
          return ApiResponse.success(profileResponse, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Failed to fetch profile'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> updateProfile(
    ProfileUpdateRequest request,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      ApiConfig.updateCurrentUserData(request.userId),
      data: request.toJson(),
    );
    return response;
  }


  /// Get followers and following lists for a user
  /// Implements robust error handling and validation for reliable data fetching
  Future<ApiResponse<FollowersFollowingResponse>> getFollowersFollowing(int userId) async {
    try {
      // Validate user ID
      if (userId <= 0) {
        return ApiResponse.error(
          ApiError.clientError('Invalid user ID: $userId'),
        );
      }

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.getFollowersFollowing(userId),
      );

      if (response.isSuccess && response.data != null) {
        try {
          // Validate response structure
          final data = response.data!;
          if (!data.containsKey('status') || !data.containsKey('followers') || !data.containsKey('followings')) {
            return ApiResponse.error(
              ApiError.clientError('Invalid response structure: missing required fields'),
            );
          }

          final followersFollowingResponse = FollowersFollowingResponse.fromJson(data);

          // Additional validation for nested data
          _validateFollowersFollowingResponse(followersFollowingResponse);

          return ApiResponse.success(followersFollowingResponse, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse followers/following response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Failed to fetch followers/following data'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error fetching followers/following: ${e.toString()}'),
      );
    }
  }

  /// Validate the followers/following response data integrity
  void _validateFollowersFollowingResponse(FollowersFollowingResponse response) {
    // Validate followers list
    for (final follower in response.followers) {
      if (follower.id <= 0) {
        throw FormatException('Invalid follower ID: ${follower.id}');
      }
      if (follower.name.isEmpty || follower.username.isEmpty) {
        throw FormatException('Follower missing required fields: ${follower.name}, ${follower.username}');
      }
    }

    // Validate followings list
    for (final following in response.followings) {
      if (following.id <= 0) {
        throw FormatException('Invalid following ID: ${following.id}');
      }
      if (following.name.isEmpty || following.username.isEmpty) {
        throw FormatException('Following missing required fields: ${following.name}, ${following.username}');
      }
    }

    // Validate friends list
    for (final friend in response.friends) {
      if (friend.id <= 0) {
        throw FormatException('Invalid friend ID: ${friend.id}');
      }
      if (friend.name.isEmpty || friend.username.isEmpty) {
        throw FormatException('Friend missing required fields: ${friend.name}, ${friend.username}');
      }
    }
  }

  /// Track visitor when user visits another profile
  Future<void> trackVisitor({
    required int profileUserId,
    required int visitorUserId,
  }) async {
    await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.visitorAdd,
      data:{
        'user_id': profileUserId.toString(),
        'visitor_id': visitorUserId.toString(),
      },
    );
  }
}
