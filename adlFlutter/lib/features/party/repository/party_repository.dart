
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/core/api/services/subscription_manager.dart';
import 'package:grandMastii/features/party/models/search_responce.dart';

import '../data_source/party_remote_data_source.dart';
import '../models/create_room_request.dart';
import '../models/user_rooms_response.dart';

class PartyRepository {
  PartyRepository({PartyRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? PartyRemoteDataSource();

  final PartyRemoteDataSource _remoteDataSource;

  Future<ApiResponse<Map<String, dynamic>>> createRoom(
      CreateRoomRequest request,
      ) {
    return _remoteDataSource.createRoom(request);
  }

  Future<ApiResponse<Map<String, dynamic>>> activateRoom({
    required int hostId,
    required int roomId,
  }) {
    return _remoteDataSource.activateRoom(
      hostId: hostId,
      roomId: roomId,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> getRandomRoom() {
    return _remoteDataSource.getRandomRoom();
  }

  Future<ApiResponse<Map<String, dynamic>>> followRoom({
    required int roomId,
    required int userId,
  }) async {
    final response = await _remoteDataSource.followRoom(roomId: roomId, userId: userId);

    // Subscribe to room topic on successful follow using SubscriptionManager
    if (response.isSuccess) {
      try {
        await SubscriptionManager.instance.subscribeToRoomTopic(roomId);
      } catch (e) {
        // Log error but don't fail the follow operation
        print('[PartyRepository] Failed to subscribe to room topic: $e');
      }
    }

    return response;
  }


  Future<ApiResponse<Map<String, dynamic>>> unfollowRoom({
    required int roomId,
    required int userId,
  }) async {
    final response = await _remoteDataSource.unfollowRoom(roomId: roomId, userId: userId);

    // Unsubscribe from room topic on successful unfollow using SubscriptionManager
    if (response.isSuccess) {
      try {
        await SubscriptionManager.instance.unsubscribeFromRoomTopic(roomId);
      } catch (e) {
        // Log error but don't fail the unfollow operation
        print('[PartyRepository] Failed to unsubscribe from room topic: $e');
      }
    }

    return response;
  }

  Future<ApiResponse<UserRoomsResponse>> getUserRooms({
    required int userId,
  }) {
    return _remoteDataSource.getUserRooms(userId: userId);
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
  }) {
    return _remoteDataSource.updateRoom(
      roomId: roomId,
      userId: userId,
      title: title,
      themeId: themeId,
      topicId: topicId,
      roomTypeId: roomTypeId,
      roomImg: roomImg,
      roomBio: roomBio,
    );
  }

  Future<ApiResponse<SearchResponse>> searchRoom({
    required String roomCode,
  }) {
    return _remoteDataSource.searchRoom(roomCode: roomCode);
  }
}