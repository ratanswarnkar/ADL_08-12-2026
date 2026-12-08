import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class SettingsRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Update user settings
  Future<ApiResponse<Map<String, dynamic>>> updateUserSettings({
    required int settingId,
    bool? matchSwitch,
    bool? preventFollowingRoom,
    String? whoCanChatToMe,
    bool? mysteriousVisitor,
    String? pushNotification,
    bool? inAppNotification,
    String? contentLanguage,
  }) async {
    try {
      final data = <String, dynamic>{};
      
      if (matchSwitch != null) {
        data['match_switch'] = matchSwitch;
      }
      if (preventFollowingRoom != null) {
        data['prevent_following_room'] = preventFollowingRoom;
      }
      if (whoCanChatToMe != null) {
        data['who_can_chat_to_me'] = whoCanChatToMe;
      }
      if (mysteriousVisitor != null) {
        data['mysterious_visitor'] = mysteriousVisitor;
      }
      if (pushNotification != null) {
        data['push_notification'] = pushNotification;
      }
      if (inAppNotification != null) {
        data['in_app_notification'] = inAppNotification;
      }
      if (contentLanguage != null) {
        data['content_language'] = contentLanguage;
      }

      final response = await _apiClient.put<Map<String, dynamic>>(
        ApiConfig.updateUserSetting(settingId),
        data: data,
      );

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}

