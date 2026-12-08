import 'package:logger/logger.dart';
import '../../../core/api/models/api_response.dart';
import '../data/live_room_dao.dart';
import '../models/live_room.dart';

class LiveRoomRepository {
  final LiveRoomDao _dao = LiveRoomDao();
  final Logger _logger = Logger();

  /// Trigger fetch from socket and return cached rooms
  /// Note: Actual fetching is handled by socket controller, this just returns cached data
  Future<ApiResponse<List<LiveRoom>>> fetchLiveRooms() async {
    _logger.i('[LiveRoomRepository] Fetching cached live rooms');

    try {
      final cachedRooms = await _dao.getLiveRooms(limit: 50);
      return ApiResponse.success(cachedRooms);
    } catch (e) {
      _logger.e('[LiveRoomRepository] Error fetching cached rooms: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to fetch cached rooms: ${e.toString()}'),
      );
    }
  }

  /// Get cached live rooms from local DB
  Future<List<LiveRoom>> getCachedLiveRooms({
    int? limit,
    int? offset,
  }) async {
    return await _dao.getLiveRooms(limit: limit, offset: offset);
  }

  /// Get room by ID
  Future<LiveRoom?> getRoomById(int roomId) async {
    return await _dao.getRoomById(roomId);
  }

  /// Save rooms directly to database (used by socket events)
  Future<void> saveRoomsToDatabase(List<LiveRoom> rooms) async {
    await _dao.saveRooms(rooms);
  }

  /// Update a single room in database
  Future<void> updateRoomInDatabase(LiveRoom room) async {
    await _dao.updateRoom(room);
  }

  /// Mark room as deleted
  Future<void> markRoomAsDeleted(int roomId) async {
    await _dao.markRoomAsDeleted(roomId);
  }

  /// Get room count
  Future<int> getRoomCount() async {
    return await _dao.getRoomCount();
  }

  /// Clear old rooms to save space
  Future<void> clearOldRooms({int keepCount = 50}) async {
    await _dao.clearOldRooms(keepCount: keepCount);
  }

  /// Replace all rooms (useful for full refresh from socket)
  Future<void> replaceAllRooms(List<LiveRoom> rooms) async {
    await _dao.replaceAllRooms(rooms);
  }
}
