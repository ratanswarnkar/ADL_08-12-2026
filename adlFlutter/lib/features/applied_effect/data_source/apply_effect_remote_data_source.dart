import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

/// Remote data source for apply/wear gift effect API.
/// Kept separate so other features are not affected.
class ApplyEffectRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Apply/wear a purchased gift - POST effect-apply
  Future<ApiResponse<Map<String, dynamic>>> applyEffect({
    required int userId,
    required int itemId,
    required String effectType,
  }) async {
    try {
      final type = _apiTypeForEffect(effectType);
      final data = {
        'userId': userId.toString(),
        'item_id': itemId.toString(),
        'type': type,
      };
      print('[ApplyEffect] Wear API - Request body: $data');

      final apiResponse = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.applyEffect,
        data: data,
      );

      if (apiResponse.isSuccess) {
        print('[ApplyEffect] Wear API - Response: ${apiResponse.data}');
      } else {
        print('[ApplyEffect] Wear API - Error: ${apiResponse.error?.message}');
        print('[ApplyEffect] Wear API - Status: ${apiResponse.statusCode}');
      }
      return apiResponse;
    } catch (e) {
      print('[ApplyEffect] Wear API - Exception: $e');
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Apply-frame API uses short type: `entry` for entry effects, else mapped type.
  String _apiTypeForEffect(String effectType) {
    final t = effectType.toLowerCase().trim();
    if (t.contains('entry') || t.contains('entrance')) return 'entry';
    if (t.contains('frame')) return 'frame';
    if (t.contains('bubble')) return 'bubble';
    return t.isEmpty ? 'frame' : t;
  }
}
