import '../../settings/models/user_settings.dart';

class UserSettingsState {
  final UserSettings? settings;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;

  const UserSettingsState({
    this.settings,
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
  });

  factory UserSettingsState.initial() {
    return const UserSettingsState(isLoading: true);
  }

  UserSettingsState copyWith({
    UserSettings? settings,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
    bool setSettings = false,
  }) {
    return UserSettingsState(
      settings: setSettings ? settings : (settings ?? this.settings),
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
