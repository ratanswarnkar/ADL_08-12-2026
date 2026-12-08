import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/core/api/interceptors/cache_interceptor.dart';
import '../data_source/config_local_data_source.dart';
import '../data_source/config_remote_data_source.dart';
import '../models/config_response.dart';

class ConfigRepository {
  final ConfigRemoteDataSource _remoteDataSource = ConfigRemoteDataSource();
  final ConfigLocalDataSource _localDataSource = ConfigLocalDataSource();

  // Prevent multiple simultaneous config fetches
  static bool _fetchInProgress = false;
  static DateTime? _lastFetchTime;

  /// Fetch config from API and save to local database
  Future<ApiResponse<ConfigResponse>> fetchAndSaveConfig() async {
    print('[ConfigRepository] fetchAndSaveConfig() called');
    
    // Check if fetch is already in progress
    if (_fetchInProgress) {
      print('[ConfigRepository] Config fetch already in progress, skipping');
      return ApiResponse.error(
        ApiError.networkError('Config fetch already in progress'),
      );
    }

    // Check if we fetched recently (within last 30 seconds)
    if (_lastFetchTime != null && DateTime.now().difference(_lastFetchTime!).inSeconds < 30) {
      print('[ConfigRepository] Config recently fetched (${DateTime.now().difference(_lastFetchTime!).inSeconds}s ago), skipping');
      return ApiResponse.error(
        ApiError.networkError('Config recently fetched'),
      );
    }

    // Mark fetch as in progress
    _fetchInProgress = true;

    try {
    // Clear any cached config so we get fresh data (cache can serve stale/empty)
    await _clearConfigCache();

    final response = await _remoteDataSource.getConfig();

    if (response.isSuccess && response.data != null) {
      final config = response.requiredData;
      print('[ConfigRepository] Saving: ${config.giftCategories.length} categories, ${config.gifts.length} gifts');
      // Save to local database
      try {
        await _localDataSource.saveConfig(config);
        print('[ConfigRepository] Config saved to local database');
      } catch (e) {
        print('[ConfigRepository] Error saving config to local DB: $e');
        // Continue even if save fails
      }

      return response;
    } else {
      print('[ConfigRepository] Failed to fetch config: ${response.error?.message}');
      return response;
    }
    } finally {
      // Always clean up the fetch flag and update last fetch time
      _fetchInProgress = false;
      _lastFetchTime = DateTime.now();
    }
  }

  /// Get config from local database
  Future<ConfigResponse?> getLocalConfig() async {
    print('[ConfigRepository] getLocalConfig() called');
    return await _localDataSource.getConfig();
  }

  /// Clear local config data
  Future<void> clearConfig() async {
    print('[ConfigRepository] clearConfig() called');
    await _localDataSource.clearConfig();
  }

  /// Force reset fetch throttling flags (for debugging/testing)
  void resetFetchFlags() {
    _fetchInProgress = false;
    _lastFetchTime = null;
  }

  Future<void> _clearConfigCache() async {
    try {
      for (final interceptor in ApiClient.instance.dio.interceptors) {
        if (interceptor is CacheInterceptor) {
          await interceptor.clearCacheForPath(ApiConfig.config);
          await interceptor.clearCacheForPath('/${ApiConfig.config}');
          break;
        }
      }
    } catch (_) {}
  }
}

