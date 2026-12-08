import 'package:flutter/foundation.dart';

enum RegisterStep { gender, dob, avatar, nickname, contentLanguage }

enum GenderSelection { female, male }

@immutable
class RegisterState {
  const RegisterState({
    this.step = RegisterStep.gender,
    this.selectedGender,
    this.pendingGender,
    this.selectedDob,
    this.selectedAvatar,
    this.selectedInterests = const [],
    this.nickname,
    this.selectedLanguage,
    this.isSubmitting = false,
  });

  final RegisterStep step;
  final GenderSelection? selectedGender;
  final GenderSelection? pendingGender;
  final DateTime? selectedDob;
  final String? selectedAvatar;
  final List<int> selectedInterests;
  final String? nickname;
  final String? selectedLanguage;
  final bool isSubmitting;

  RegisterState copyWith({
    RegisterStep? step,
    GenderSelection? selectedGender,
    Object? pendingGender = _unsetGender,
    DateTime? selectedDob,
    String? selectedAvatar,
    List<int>? selectedInterests,
    String? nickname,
    String? selectedLanguage,
    bool? isSubmitting,
  }) {
    return RegisterState(
      step: step ?? this.step,
      selectedGender: selectedGender ?? this.selectedGender,
      pendingGender: identical(pendingGender, _unsetGender)
          ? this.pendingGender
          : pendingGender as GenderSelection?,
      selectedDob: selectedDob ?? this.selectedDob,
      selectedAvatar: selectedAvatar ?? this.selectedAvatar,
      selectedInterests: selectedInterests ?? this.selectedInterests,
      nickname: nickname ?? this.nickname,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  bool get canGoBack => step != RegisterStep.gender;

  bool get hasCompletedGender => selectedGender != null;

  bool get hasDob => selectedDob != null;

  bool get hasAvatar => selectedAvatar != null;

  bool get hasNickname => nickname != null && nickname!.trim().isNotEmpty;

  bool get hasLanguage => selectedLanguage != null;

  @override
  int get hashCode => Object.hash(
        step,
        selectedGender,
        pendingGender,
        selectedDob,
        selectedAvatar,
        Object.hashAll(selectedInterests),
        nickname,
        selectedLanguage,
        isSubmitting,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterState &&
        other.step == step &&
        other.selectedGender == selectedGender &&
        other.pendingGender == pendingGender &&
        other.selectedDob == selectedDob &&
        other.selectedAvatar == selectedAvatar &&
        listEquals(other.selectedInterests, selectedInterests) &&
        other.nickname == nickname &&
        other.selectedLanguage == selectedLanguage &&
        other.isSubmitting == isSubmitting;
  }
}

const _unsetGender = Object();

