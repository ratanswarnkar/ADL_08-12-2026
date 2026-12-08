import '../data_source/user_level_remote_data_source.dart';
import '../models/user_level_response.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class UserLevelRepository {
  final UserLevelRemoteDataSource _remoteDataSource =
      UserLevelRemoteDataSource();

  static final Map<int, UserLevelResponse> _cacheByUserId = {};
  static final Map<int, DateTime> _lastFetchByUserId = {};
  static bool _isFetching = false;
  static int? _fetchingUserId;

  /// Fetch user level data with per-user caching and throttling.
  Future<ApiResponse<UserLevelResponse>> fetchUserLevelData(
    int userId, {
    bool forceRefresh = false,
  }) async {
    print(
      '[UserLevelRepository] fetchUserLevelData() called for user ID: $userId (forceRefresh: $forceRefresh)',
    );

    if (forceRefresh) {
      clearCache(userId: userId);
    }

    if (_isFetching && _fetchingUserId == userId) {
      print(
        '[UserLevelRepository] User level data fetch already in progress for $userId, skipping',
      );
      return ApiResponse.error(
        ApiError.networkError('User level data fetch already in progress'),
      );
    }

    final cachedData = _cacheByUserId[userId];
    final lastFetch = _lastFetchByUserId[userId];
    if (!forceRefresh && cachedData != null && lastFetch != null) {
      final cacheAge = DateTime.now().difference(lastFetch);
      if (cacheAge.inMinutes < 5) {
        print(
          '[UserLevelRepository] Returning cached user level data for user $userId (age: ${cacheAge.inMinutes}m)',
        );
        return ApiResponse.success(cachedData, 200);
      }
    }

    if (!forceRefresh &&
        lastFetch != null &&
        DateTime.now().difference(lastFetch).inSeconds < 30) {
      print(
        '[UserLevelRepository] User level data recently fetched for $userId, skipping',
      );
      return ApiResponse.error(
        ApiError.networkError('User level data recently fetched'),
      );
    }

    _isFetching = true;
    _fetchingUserId = userId;

    try {
      final response = await _remoteDataSource.getUserLevelData(userId);

      if (response.isSuccess && response.data != null) {
        print('[UserLevelRepository] Successfully fetched user level data');
        print(
          '[UserLevelRepository] User Level: ${response.data!.data.userInfo.level}',
        );
        print(
          '[UserLevelRepository] EXP: ${response.data!.data.userInfo.expPoints}/${response.data!.data.userInfo.nextLevelExp}',
        );

        _cacheByUserId[userId] = response.data!;
        _lastFetchByUserId[userId] = DateTime.now();

        return response;
      } else {
        print(
          '[UserLevelRepository] Failed to fetch user level data: ${response.error?.message}',
        );
        return response;
      }
    } catch (e) {
      print('[UserLevelRepository] Error fetching user level data: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to fetch user level data: ${e.toString()}'),
      );
    } finally {
      _isFetching = false;
      _fetchingUserId = null;
    }
  }

  /// Clear cached user level data (all users or one user).
  static void clearCache({int? userId}) {
    _isFetching = false;
    _fetchingUserId = null;
    if (userId != null) {
      _cacheByUserId.remove(userId);
      _lastFetchByUserId.remove(userId);
      print('[UserLevelRepository] Cleared user level cache for user $userId');
    } else {
      _cacheByUserId.clear();
      _lastFetchByUserId.clear();
      print('[UserLevelRepository] Cleared all user level caches');
    }
  }
}
