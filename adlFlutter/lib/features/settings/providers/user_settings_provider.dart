import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import '../../auth/models/user_data.dart';
import '../../profile/providers/local_user_provider.dart';
import '../models/user_settings.dart';
import '../repository/settings_repository.dart';
import 'user_settings_state.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

class UserSettingsController extends StateNotifier<UserSettingsState> {
  UserSettingsController({
    required SettingsRepository repository,
    required void Function() invalidateLocalUser,
  })  : _repository = repository,
        _invalidateLocalUser = invalidateLocalUser,
        super(UserSettingsState.initial());

  final SettingsRepository _repository;
  final void Function() _invalidateLocalUser;

  void syncFromUser(UserData? user) {
    final settings = _parseUserSettings(user);
    state = state.copyWith(
      settings: settings,
      setSettings: true,
      isLoading: false,
      clearError: true,
    );
  }

  void setError(Object error) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: error.toString(),
    );
  }

  void setLoading() {
    state = state.copyWith(isLoading: true);
  }

  Future<bool> updateSettings({
    bool? matchSwitch,
    bool? preventFollowingRoom,
    String? whoCanChatToMe,
    bool? mysteriousVisitor,
    String? pushNotification,
    bool? inAppNotification,
    String? contentLanguage,
  }) async {
    if (state.isSaving) return false;

    state = state.copyWith(isSaving: true, clearError: true);

    try {
      final updated = await _repository.updateUserSettings(
        matchSwitch: matchSwitch,
        preventFollowingRoom: preventFollowingRoom,
        whoCanChatToMe: whoCanChatToMe,
        mysteriousVisitor: mysteriousVisitor,
        pushNotification: pushNotification,
        inAppNotification: inAppNotification,
        contentLanguage: contentLanguage,
      );

      state = state.copyWith(
        settings: updated,
        isSaving: false,
        setSettings: true,
        clearError: true,
      );
      _invalidateLocalUser();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }

  UserSettings? _parseUserSettings(UserData? user) {
    if (user?.userSetting == null || user!.userSetting!.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(user.userSetting!);
      if (decoded is Map<String, dynamic>) {
        return UserSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      return null;
    }
    return null;
  }

}

final userSettingsControllerProvider =
    StateNotifierProvider<UserSettingsController, UserSettingsState>(
  (ref) {
    final controller = UserSettingsController(
      repository: ref.watch(settingsRepositoryProvider),
      invalidateLocalUser: () => ref.invalidate(localUserProvider),
    );

    void queue(VoidCallback action) {
      if (!controller.mounted) return;
      scheduleMicrotask(() {
        if (controller.mounted) {
          action();
        }
      });
    }

    ref.listen<AsyncValue<UserData?>>(localUserProvider, (_, next) {
      next.when(
        data: (user) => queue(() => controller.syncFromUser(user)),
        error: (error, __) => queue(() => controller.setError(error)),
        loading: () => queue(controller.setLoading),
      );
    }, fireImmediately: true);

    return controller;
  },
);

final currentUserSettingsProvider = Provider<UserSettings?>((ref) {
  final state = ref.watch(userSettingsControllerProvider);
  return state.settings;
});
