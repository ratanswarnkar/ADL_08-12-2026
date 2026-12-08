import 'dart:convert';

import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';

import '../data_source/settings_remote_data_source.dart';
import '../models/user_settings.dart';

class SettingsException implements Exception {
  const SettingsException(this.message);
  final String message;

  @override
  String toString() => message;
}

class SettingsRepository {
  final SettingsRemoteDataSource _remoteDataSource = SettingsRemoteDataSource();
  final AuthLocalDataSource _localDataSource = AuthLocalDataSource();

  Future<UserSettings?> getLocalSettings() async {
    final user = await _localDataSource.getCurrentUser();
    if (user?.userSetting == null || user!.userSetting!.isEmpty) {
      return null;
    }

    final map = _decodeSettings(user.userSetting!);
    if (map == null) {
      return null;
    }
    return UserSettings.fromJson(map);
  }

  Future<UserSettings> updateUserSettings({
    bool? matchSwitch,
    bool? preventFollowingRoom,
    String? whoCanChatToMe,
    bool? mysteriousVisitor,
    String? pushNotification,
    bool? inAppNotification,
    String? contentLanguage,
  }) async {
    if (!_hasPayload(
      matchSwitch,
      preventFollowingRoom,
      whoCanChatToMe,
      mysteriousVisitor,
      pushNotification,
      inAppNotification,
      contentLanguage,
    )) {
      throw const SettingsException('No changes to update');
    }

    final currentUser = await _localDataSource.getCurrentUser();
    if (currentUser == null) {
      throw const SettingsException('User not found in local storage');
    }

    final currentSettingsMap = _decodeSettings(currentUser.userSetting);
    if (currentSettingsMap == null) {
      throw const SettingsException('User settings not available');
    }

    final settingId = _extractSettingId(currentSettingsMap);
    if (settingId == null) {
      throw const SettingsException('Invalid settings data');
    }

    final response = await _remoteDataSource.updateUserSettings(
      settingId: settingId,
      matchSwitch: matchSwitch,
      preventFollowingRoom: preventFollowingRoom,
      whoCanChatToMe: whoCanChatToMe,
      mysteriousVisitor: mysteriousVisitor,
      pushNotification: pushNotification,
      inAppNotification: inAppNotification,
      contentLanguage: contentLanguage,
    );

    if (!response.isSuccess) {
      throw SettingsException(
        response.error?.message ?? 'Failed to update user settings',
      );
    }

    final updatedMap = Map<String, dynamic>.from(currentSettingsMap);
    void setValue(String key, dynamic value) {
      if (value != null) {
        updatedMap[key] = value;
      }
    }

    setValue('match_switch', matchSwitch);
    setValue('prevent_following_room', preventFollowingRoom);
    setValue('who_can_chat_to_me', whoCanChatToMe);
    setValue('mysterious_visitor', mysteriousVisitor);
    setValue('push_notification', pushNotification);
    setValue('in_app_notification', inAppNotification);
    setValue('content_language', contentLanguage);
    updatedMap['updated_at'] = DateTime.now().toIso8601String();

    final updatedUser = _mergeUserWithSettings(
      currentUser,
      updatedMap,
      contentLanguage,
    );
    await _localDataSource.saveUser(updatedUser);

    return UserSettings.fromJson(updatedMap);
  }

  Map<String, dynamic>? _decodeSettings(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  int? _extractSettingId(Map<String, dynamic> map) {
    final rawId = map['id'];
    if (rawId == null) return null;
    if (rawId is int) return rawId;
    return int.tryParse(rawId.toString());
  }

  UserData _mergeUserWithSettings(
    UserData current,
    Map<String, dynamic> settingMap,
    String? contentLanguage,
  ) {
    return current.copyWith(
      contentLanguage: contentLanguage ?? current.contentLanguage,
      userSetting: jsonEncode(settingMap),
    );
  }

  bool _hasPayload(
    bool? matchSwitch,
    bool? preventFollowingRoom,
    String? whoCanChatToMe,
    bool? mysteriousVisitor,
    String? pushNotification,
    bool? inAppNotification,
    String? contentLanguage,
  ) {
    return matchSwitch != null ||
        preventFollowingRoom != null ||
        whoCanChatToMe != null ||
        mysteriousVisitor != null ||
        pushNotification != null ||
        inAppNotification != null ||
        contentLanguage != null;
  }
}
