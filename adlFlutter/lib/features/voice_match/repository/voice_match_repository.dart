import 'package:logger/logger.dart';
import '../../../core/api/models/api_response.dart';
import '../data/voice_match_dao.dart';
import '../data/voice_match_remote_data_source.dart';
import '../models/voice_match_user.dart';

class VoiceMatchRepository {
  final VoiceMatchDao _dao = VoiceMatchDao();
  final VoiceMatchRemoteDataSource _remoteDataSource = VoiceMatchRemoteDataSource();
  final Logger _logger = Logger();

  /// Fetch match list from API and cache locally
  Future<ApiResponse<List<VoiceMatchUser>>> fetchMatchList(int userId) async {
    _logger.i('[VoiceMatchRepository] Fetching match list for user: $userId');

    try {
      final response = await _remoteDataSource.getMatchList(userId);

      if (response.isSuccess && response.data != null) {
        // Clean up old data first
        await cleanupOldData();

        // Cache the users locally
        await _dao.replaceAllUsers(response.data!);
        _logger.i('[VoiceMatchRepository] Cached ${response.data!.length} users locally');
      }

      return response;
    } catch (e) {
      _logger.e('[VoiceMatchRepository] Error fetching match list: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to fetch match list: ${e.toString()}'),
      );
    }
  }

  /// Get cached match users from local database
  Future<List<VoiceMatchUser>> getCachedMatchUsers({
    int? limit,
    int? offset,
  }) async {
    return await _dao.getCachedUsers(limit: limit, offset: offset);
  }

  /// Get user by ID from cache
  Future<VoiceMatchUser?> getUserById(int userId) async {
    return await _dao.getUserById(userId);
  }

  /// Mark user as swiped (removed from match list)
  Future<void> markUserAsSwiped(int userId) async {
    await _dao.markUserAsDeleted(userId);
    _logger.i('[VoiceMatchRepository] Marked user $userId as swiped');
  }

  /// Clear old cached users to save space
  Future<void> clearOldUsers({int keepCount = 100}) async {
    await _dao.clearOldUsers(keepCount: keepCount);
    _logger.i('[VoiceMatchRepository] Cleared old cached users, keeping $keepCount');
  }

  /// Clean up old data when fetching new data
  Future<void> cleanupOldData() async {
    // Keep only recent users to prevent accumulation
    await clearOldUsers(keepCount: 200);
  }

  /// Store voice match action (like/dislike)
  Future<ApiResponse<Map<String, dynamic>>> storeVoiceMatch({
    required int userId,
    required int matchUserId,
    required int status,
  }) async {
    _logger.i('[VoiceMatchRepository] Storing voice match: user $userId -> match user $matchUserId, status: $status');

    try {
      final response = await _remoteDataSource.storeVoiceMatch(
        userId: userId,
        matchUserId: matchUserId,
        status: status,
      );

      if (response.isSuccess) {
        _logger.i('[VoiceMatchRepository] Voice match stored successfully');
      } else {
        _logger.e('[VoiceMatchRepository] Failed to store voice match: ${response.error?.message}');
      }

      return response;
    } catch (e) {
      _logger.e('[VoiceMatchRepository] Error storing voice match: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to store voice match: ${e.toString()}'),
      );
    }
  }

  /// Get cached user count
  Future<int> getCachedUserCount() async {
    return await _dao.getUserCount();
  }
}
