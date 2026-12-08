import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/party/models/search_responce.dart';

import '../models/create_room_request.dart';
import '../models/user_rooms_response.dart';

class PartyRemoteDataSource {
  final ApiClient _apiClient = ApiClient();

  Future<ApiResponse<Map<String, dynamic>>> createRoom(
      CreateRoomRequest request,
      ) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.createRoom,
      data: request.toJson(),
    );
  }

  /// Activate room using the same create-room endpoint with host_id and room_id
  Future<ApiResponse<Map<String, dynamic>>> activateRoom({
    required int hostId,
    required int roomId,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    // Use the same create-room endpoint with activation parameters
    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.createRoom,
      data: {'host_id': hostId, 'room_id': roomId},
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> getRandomRoom() async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.get<Map<String, dynamic>>(ApiConfig.getRandomRoom);
  }

  Future<ApiResponse<Map<String, dynamic>>> followRoom({
    required int roomId,
    required int userId,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.createFollow,
      data: {'room_id': roomId, 'user_id': userId},
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> unfollowRoom({
    required int roomId,
    required int userId,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    // TODO: Update with actual unfollow room API endpoint
    // For now, assuming it uses the same follow endpoint with unfollow action
    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig
          .createFollow, // TODO: Update to unfollow endpoint when available
      data: {
        'room_id': roomId,
        'user_id': userId,
        'action': 'unfollow', // Backend might need this
      },
    );
  }

  Future<ApiResponse<UserRoomsResponse>> getUserRooms({
    required int userId,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient
        .get<Map<String, dynamic>>(ApiConfig.getUserRooms(userId))
        .then((response) {
      if (response.isSuccess && response.data != null) {
        try {
          final userRoomsResponse = UserRoomsResponse.fromJson(
            response.data!,
          );
          return ApiResponse.success(userRoomsResponse);
        } catch (e) {
          return ApiResponse.error(
            ApiError.networkError(
              'Failed to parse user rooms response: $e',
            ),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Unknown error'),
        );
      }
    });
  }

  Future<ApiResponse<Map<String, dynamic>>> updateRoom({
    required int roomId,
    required int userId,
    String? title,
    int? themeId,
    String? topicId,
    int? roomTypeId,
    String? roomImg,
    String? roomBio,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final data = <String, dynamic>{'user_id': userId, 'room_id': roomId};

    // Always include these fields to prevent them from being set to null on backend
    if (title != null) data['title'] = title;
    if (themeId != null) data['theme_id'] = themeId;
    if (topicId != null) data['topic_id'] = topicId;
    if (roomTypeId != null) data['room_type_id'] = roomTypeId;
    if (roomImg != null)
      data['room_img'] = roomImg; // Include even if empty string
    if (roomBio != null) {
      data['room_bio'] = roomBio;
      data['room_description'] = roomBio; // Backend SQL uses room_description column
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.createRoom,
      data: data,
    );
  }

  Future<ApiResponse<SearchResponse>> searchRoom({
    required String roomCode,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient
        .post<Map<String, dynamic>>(
      ApiConfig.searchRoom,
      data: {'search': roomCode},
    )
        .then((response) {
      if (response.isSuccess && response.data != null) {
        try {
          final searchResponse = SearchResponse.fromJson(response.data!);
          return ApiResponse.success(searchResponse);
        } catch (e) {
          return ApiResponse.error(
            ApiError.networkError('Failed to parse search response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Unknown error'),
        );
      }
    });
  }

  Future<ApiResponse<SearchResponse>> getRoomByCode({
    required String roomCode,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient
        .post<Map<String, dynamic>>(
      ApiConfig.searchRoom,
      data: {'search': roomCode},
    )
        .then((response) {
      if (response.isSuccess && response.data != null) {
        try {
          final searchResponse = SearchResponse.fromJson(response.data!);
          return ApiResponse.success(searchResponse);
        } catch (e) {
          return ApiResponse.error(
            ApiError.networkError('Failed to parse room search response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Unknown error'),
        );
      }
    });
  }
}