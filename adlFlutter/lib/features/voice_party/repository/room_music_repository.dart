import 'dart:developer';

import '../../../core/api/api_config.dart';
import '../../../core/api/api_client.dart';
import '../models/room_music.dart';

class RoomMusicRepository {
  final ApiClient _apiClient;

  RoomMusicRepository(this._apiClient);

  /// Add music to room
  Future<RoomMusic> addMusic({
    required int roomId,
    required String title,
    required String mediaUrl,
    String mediaType = 'audio',
    int? timeDuration,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.roomMusicAdd,
      data: {
        'room_id': roomId,
        'title': title,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'time_duration': timeDuration,
      },
    );
    if (response.isSuccess && response.data != null) {
      log('room-music-add: parsed ok');
      return RoomMusic.fromApiEnvelope(response.data!);
    } else {
      throw Exception(response.error?.message ?? 'Failed to add music');
    }
  }

  /// Delete music from room
  Future<void> deleteMusic(int musicId) async {
    final response = await _apiClient.delete<Map<String, dynamic>>(
      ApiConfig.roomMusicDelete(musicId),
    );
    if (!response.isSuccess) {
      throw Exception(response.error?.message ?? 'Failed to delete music');
    }
    final data = response.data;
    if (data != null && data['status'] != true) {
      throw Exception(data['message'] as String? ?? 'Failed to delete music');
    }
  }

  /// Get music list for room (this will be handled via socket events)
  /// This method exists for completeness but socket events are preferred for real-time updates
  Future<List<RoomMusic>> getRoomMusic(int roomId) async {
    // This would be a REST endpoint if needed, but we're using socket events
    // for real-time updates as per the user's specification
    return [];
  }
}
