import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/config_response.dart';

class ConfigRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Find the Map that contains gift config (giftCategorys / giftsubcategory / gifts)
  static Map<String, dynamic> _resolveConfigJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return <String, dynamic>{};
    final r = raw;
    // Prefer object that has gift data
    if (r['giftCategorys'] != null || r['giftsubcategory'] != null || r['gifts'] != null) return r;
    final data = r['data'];
    if (data is Map<String, dynamic>) {
      if (data['giftCategorys'] != null || data['giftsubcategory'] != null || data['gifts'] != null) return data;
      final config = data['config'];
      if (config is Map<String, dynamic>) return config;
    }
    return r;
  }

  /// Fetch app configuration
  Future<ApiResponse<ConfigResponse>> getConfig() async {

    final response = await _apiClient.get<Map<String, dynamic>>(ApiConfig.config);

    if (response.isSuccess && response.data != null) {
      try {
        print('[ConfigRemoteDataSource] Attempting to parse config response...');
        // API may return flat { giftCategorys, gifts, ... } or wrapped { data: { giftCategorys, ... } }
        final raw = response.data!;
        final json = _resolveConfigJson(raw);
        print('[ConfigRemoteDataSource] Using keys: ${json.keys.where((k) => k.contains('gift') || k.contains('Gift')).toList()}');
        final configResponse = ConfigResponse.fromJson(json);
        print('[ConfigRemoteDataSource] Parsed: ${configResponse.giftCategories.length} categories, ${configResponse.gifts.length} gifts');
        return ApiResponse.success(configResponse, response.statusCode);
      } catch (e, stackTrace) {
        print('[ConfigRemoteDataSource] Failed to parse response: $e');
        print('[ConfigRemoteDataSource] Stack trace: $stackTrace');
        print('[ConfigRemoteDataSource] Response data keys: ${response.data!.keys.toList()}');
        return ApiResponse.error(
          ApiError.clientError('Failed to parse response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch config'),
      );
    }
  }
}

