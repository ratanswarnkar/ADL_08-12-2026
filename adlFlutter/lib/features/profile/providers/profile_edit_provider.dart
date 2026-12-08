import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' as legacy;
import 'package:state_notifier/state_notifier.dart';

import '../../auth/constants/avatar_presets.dart';
import '../../auth/data_source/auth_local_data_source.dart';
import '../../auth/models/user_data.dart';
import '../../settings/providers/config_provider.dart';
import '../data_source/avatar_history_local_data_source.dart';
import '../models/avatar_history.dart';
import '../providers/local_user_provider.dart';
import '../providers/followers_following_provider.dart';
import '../repository/profile_repository.dart';

class EditNameState {
  const EditNameState({
    required this.value,
    required this.maxLength,
    this.isSaving = false,
    this.errorMessage,
    this.didSave = false,
    this.isDirty = false,
  });

  final String value;
  final int maxLength;
  final bool isSaving;
  final String? errorMessage;
  final bool didSave;
  final bool isDirty;

  bool get isValid {
    final trimmed = value.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxLength;
  }

  bool get canSubmit => isValid && !isSaving && isDirty;

  int get remaining => maxLength - value.length;

  EditNameState copyWith({
    String? value,
    bool? isSaving,
    String? errorMessage,
    bool? didSave,
    bool? isDirty,
  }) {
    return EditNameState(
      value: value ?? this.value,
      maxLength: maxLength,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      didSave: didSave ?? this.didSave,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

class EditAvatarState {
  const EditAvatarState({
    required this.selectedAvatar,
    this.isSaving = false,
    this.errorMessage,
    this.didSave = false,
    this.isDirty = false,
  });

  final String selectedAvatar;
  final bool isSaving;
  final String? errorMessage;
  final bool didSave;
  final bool isDirty;

  bool get canSubmit => selectedAvatar.isNotEmpty && !isSaving && isDirty;

  EditAvatarState copyWith({
    String? selectedAvatar,
    bool? isSaving,
    String? errorMessage,
    bool? didSave,
    bool? isDirty,
  }) {
    return EditAvatarState(
      selectedAvatar: selectedAvatar ?? this.selectedAvatar,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      didSave: didSave ?? this.didSave,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

class SingleChoiceEditState {
  const SingleChoiceEditState({
    this.selectedValue,
    this.isSaving = false,
    this.errorMessage,
    this.isDirty = false,
  });

  final String? selectedValue;
  final bool isSaving;
  final String? errorMessage;
  final bool isDirty;

  bool get canSubmit =>
      (selectedValue != null && selectedValue!.isNotEmpty) &&
      !isSaving &&
      isDirty;

  SingleChoiceEditState copyWith({
    String? selectedValue,
    bool? isSaving,
    String? errorMessage,
    bool? isDirty,
  }) {
    return SingleChoiceEditState(
      selectedValue: selectedValue ?? this.selectedValue,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

class EditNameController extends StateNotifier<EditNameState> {
  EditNameController(
    this.ref, {
    required String initialValue,
    this.maxLength = 30,
  }) : _baselineValue = initialValue.trim(),
       super(
         EditNameState(
           value: initialValue,
           maxLength: maxLength,
           isDirty: false,
         ),
       );

  final Ref ref;
  final int maxLength;
  final ProfileRepository _repository = ProfileRepository();
  String _baselineValue;

  void onChanged(String value) {
    final isDirty = value.trim() != _baselineValue;
    state = state.copyWith(
      value: value,
      errorMessage: null,
      didSave: false,
      isDirty: isDirty,
    );
  }

  Future<UserData?> save() async {
    if (!state.canSubmit) return null;
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final updated = await _repository.updateName(state.value.trim());
      state = state.copyWith(isSaving: false, didSave: true, isDirty: false);
      _baselineValue = state.value.trim();
      ref.invalidate(localUserProvider);
      return updated;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return null;
  }
}

class EditAvatarController extends StateNotifier<EditAvatarState> {
  EditAvatarController(this.ref, {String? initialAvatar})
    : super(
        EditAvatarState(
          selectedAvatar: initialAvatar == null || initialAvatar.isEmpty
              ? kPresetAvatars.first
              : initialAvatar,
        ),
      ) {
    _baselineAvatar = state.selectedAvatar;
  }

  final Ref ref;
  final ProfileRepository _repository = ProfileRepository();
  final AvatarHistoryLocalDataSource _avatarHistoryDataSource = AvatarHistoryLocalDataSource();
  late String _baselineAvatar;

  void selectAvatar(String avatarUrl) {
    state = state.copyWith(
      selectedAvatar: avatarUrl,
      errorMessage: null,
      didSave: false,
      isDirty: avatarUrl != _baselineAvatar,
    );
  }

  Future<UserData?> save() async {
    if (!state.canSubmit) return null;
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      // Get current user for avatar history
      final authDataSource = AuthLocalDataSource();
      final currentUser = await authDataSource.getCurrentUser();

      final updated = await _repository.updateAvatar(state.selectedAvatar);

      // Save to avatar history locally
      if (currentUser != null) {
        final avatarType = kPresetAvatars.contains(state.selectedAvatar)
            ? AvatarType.preset
            : AvatarType.uploaded; // In case it's an uploaded avatar URL

        final avatarHistory = AvatarHistory(
          id: 0,
          userId: currentUser.id,
          avatarUrl: state.selectedAvatar,
          avatarType: avatarType,
          createdAt: DateTime.now(),
          isActive: true,
        );

        await _avatarHistoryDataSource.addAvatarHistory(avatarHistory);
      }

      _baselineAvatar = state.selectedAvatar;
      state = state.copyWith(isSaving: false, didSave: true, isDirty: false);
      ref.invalidate(localUserProvider);
      return updated;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return null;
  }
}

class EditEducationController extends StateNotifier<SingleChoiceEditState> {
  EditEducationController(this.ref, {String? initialValue})
    : _baseline = initialValue?.trim() ?? '',
      super(
        SingleChoiceEditState(
          selectedValue:
              (initialValue != null && initialValue.trim().isNotEmpty)
              ? initialValue.trim()
              : null,
          isDirty: false,
        ),
      );

  final Ref ref;
  final ProfileRepository _repository = ProfileRepository();
  String _baseline;

  void select(String value) {
    final trimmed = value.trim();
    state = state.copyWith(
      selectedValue: trimmed,
      errorMessage: null,
      isDirty: trimmed != _baseline,
    );
  }

  Future<UserData?> save() async {
    if (!state.canSubmit || state.selectedValue == null) return null;
    final educationList = ref.read(educationProvider);
    final match = educationList.firstWhereOrNull(
      (item) => item.name == state.selectedValue,
    );
    if (match == null) {
      state = state.copyWith(errorMessage: 'Education not found');
      return null;
    }
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final updated = await _repository.updateEducation(
        educationId: match.id,
        educationName: match.name,
      );
      _baseline = match.name;
      state = state.copyWith(isSaving: false, isDirty: false);
      ref.invalidate(localUserProvider);
      return updated;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return null;
  }
}

class EditSpokenLanguageController
    extends StateNotifier<SingleChoiceEditState> {
  EditSpokenLanguageController(this.ref, {String? initialValue})
    : _baseline = initialValue?.trim() ?? '',
      super(
        SingleChoiceEditState(
          selectedValue:
              (initialValue != null && initialValue.trim().isNotEmpty)
              ? initialValue.trim()
              : null,
          isDirty: false,
        ),
      );

  final Ref ref;
  final ProfileRepository _repository = ProfileRepository();
  String _baseline;

  void select(String value) {
    final trimmed = value.trim();
    state = state.copyWith(
      selectedValue: trimmed,
      errorMessage: null,
      isDirty: trimmed != _baseline,
    );
  }

  Future<UserData?> save() async {
    if (!state.canSubmit || state.selectedValue == null) return null;
    final languages = ref.read(languagesProvider);
    final match = languages.firstWhereOrNull(
      (item) => item.name == state.selectedValue,
    );
    if (match == null) {
      state = state.copyWith(errorMessage: 'Language not found');
      return null;
    }
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final updated = await _repository.updateSpokenLanguage(
        languageIds: [match.id],
        languageNames: [match.name],
      );
      _baseline = match.name;
      state = state.copyWith(isSaving: false, isDirty: false);
      ref.invalidate(localUserProvider);
      return updated;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return null;
  }
}

final editNameControllerProvider = legacy.StateNotifierProvider.autoDispose
    .family<EditNameController, EditNameState, String>(
      (ref, initialValue) =>
          EditNameController(ref, initialValue: initialValue),
    );

final editAvatarControllerProvider = legacy.StateNotifierProvider.autoDispose
    .family<EditAvatarController, EditAvatarState, String?>(
      (ref, initialAvatar) =>
          EditAvatarController(ref, initialAvatar: initialAvatar),
    );

final editEducationControllerProvider = legacy.StateNotifierProvider.autoDispose
    .family<EditEducationController, SingleChoiceEditState, String?>(
      (ref, initialValue) =>
          EditEducationController(ref, initialValue: initialValue),
    );

final editSpokenLanguageControllerProvider = legacy
    .StateNotifierProvider
    .autoDispose
    .family<EditSpokenLanguageController, SingleChoiceEditState, String?>(
      (ref, initialValue) =>
          EditSpokenLanguageController(ref, initialValue: initialValue),
    );

class EditOccupationController extends StateNotifier<SingleChoiceEditState> {
  EditOccupationController(this.ref, {String? initialValue})
    : _baseline = initialValue?.trim() ?? '',
      super(
        SingleChoiceEditState(
          selectedValue:
              (initialValue != null && initialValue.trim().isNotEmpty)
              ? initialValue.trim()
              : null,
          isDirty: false,
        ),
      );

  final Ref ref;
  final ProfileRepository _repository = ProfileRepository();
  String _baseline;

  void select(String value) {
    final trimmed = value.trim();
    state = state.copyWith(
      selectedValue: trimmed,
      errorMessage: null,
      isDirty: trimmed != _baseline,
    );
  }

  Future<UserData?> save() async {
    if (!state.canSubmit || state.selectedValue == null) return null;
    final occupations = ref.read(occupationsProvider);
    final match = occupations.firstWhereOrNull(
      (item) => item.name == state.selectedValue,
    );
    if (match == null) {
      state = state.copyWith(errorMessage: 'Occupation not found');
      return null;
    }
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final updated = await _repository.updateOccupation(
        occupationId: match.id,
        occupationName: match.name,
      );
      _baseline = match.name;
      state = state.copyWith(isSaving: false, isDirty: false);
      ref.invalidate(localUserProvider);
      return updated;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return null;
  }
}

final editOccupationControllerProvider = legacy
    .StateNotifierProvider
    .autoDispose
    .family<EditOccupationController, SingleChoiceEditState, String?>(
      (ref, initialValue) =>
          EditOccupationController(ref, initialValue: initialValue),
    );

class EditSchoolController extends StateNotifier<SingleChoiceEditState> {
  EditSchoolController(this.ref, {String? initialValue})
    : _baseline = initialValue?.trim() ?? '',
      super(
        SingleChoiceEditState(
          selectedValue:
              (initialValue != null && initialValue.trim().isNotEmpty)
              ? initialValue.trim()
              : null,
          isDirty: false,
        ),
      );

  final Ref ref;
  final ProfileRepository _repository = ProfileRepository();
  String _baseline;

  void select(String value) {
    final trimmed = value.trim();
    state = state.copyWith(
      selectedValue: trimmed,
      errorMessage: null,
      isDirty: trimmed != _baseline,
    );
  }

  Future<UserData?> save() async {
    if (!state.canSubmit || state.selectedValue == null) return null;
    final universities = ref.read(universitiesProvider);
    final match = universities.firstWhereOrNull(
      (item) => item.universityName == state.selectedValue,
    );
    if (match == null) {
      state = state.copyWith(errorMessage: 'School not found');
      return null;
    }
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final updated = await _repository.updateSchool(
        schoolId: match.id,
        schoolName: match.universityName,
      );
      _baseline = match.universityName;
      state = state.copyWith(isSaving: false, isDirty: false);
      ref.invalidate(localUserProvider);
      return updated;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return null;
  }
}

final editSchoolControllerProvider = legacy.StateNotifierProvider.autoDispose
    .family<EditSchoolController, SingleChoiceEditState, String?>(
      (ref, initialValue) =>
          EditSchoolController(ref, initialValue: initialValue),
    );

class EditInterestsState {
  const EditInterestsState({
    required this.selectedInterests,
    this.isSaving = false,
    this.errorMessage,
  });

  final List<int> selectedInterests;
  final bool isSaving;
  final String? errorMessage;

  EditInterestsState copyWith({
    List<int>? selectedInterests,
    bool? isSaving,
    String? errorMessage,
  }) {
    return EditInterestsState(
      selectedInterests: selectedInterests ?? this.selectedInterests,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
    );
  }
}

class EditInterestsController extends StateNotifier<EditInterestsState> {
  EditInterestsController(this.ref)
    : super(const EditInterestsState(selectedInterests: [])) {
    _initialize();
  }

  final Ref ref;
  final ProfileRepository _repository = ProfileRepository();

  Future<void> _initialize() async {
    final localDataSource = AuthLocalDataSource();
    final user = await localDataSource.getCurrentUser();
    List<int> interestIds = [];

    if (user?.interestedIn != null && user!.interestedIn!.isNotEmpty) {
      try {
        final decoded = jsonDecode(user.interestedIn!);
        if (decoded is List) {
          interestIds = List<int>.from(
            decoded
                .map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0)
                .where((e) => e > 0),
          );
        }
      } catch (e) {
        print('[EditInterestsController] Error parsing interests: $e');
      }
    }

    state = state.copyWith(selectedInterests: interestIds);
  }

  void toggleInterest(int interestId) {
    final current = List<int>.from(state.selectedInterests);
    if (current.contains(interestId)) {
      current.remove(interestId);
    } else {
      if (current.length < 10) {
        current.add(interestId);
      } else {
        return; // Max reached
      }
    }
    state = state.copyWith(selectedInterests: List.unmodifiable(current));
  }

  Future<bool> save() async {
    if (state.selectedInterests.isEmpty) return false;

    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      await _repository.updateInterests(state.selectedInterests);
      state = state.copyWith(isSaving: false);
      ref.invalidate(localUserProvider);
      return true;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return false;
  }
}

final editInterestsControllerProvider =
    legacy.StateNotifierProvider.autoDispose<
      EditInterestsController,
      EditInterestsState
    >((ref) => EditInterestsController(ref));

class EditQuestionAnswerState {
  const EditQuestionAnswerState({
    this.selectedQuestionId,
    required this.selectedOptions,
    this.isSaving = false,
    this.errorMessage,
  });

  final int? selectedQuestionId;
  final Map<int, List<int>> selectedOptions; // questionId -> list of optionIds
  final bool isSaving;
  final String? errorMessage;

  List<int> getSelectedOptionsForQuestion(int questionId) {
    return selectedOptions[questionId] ?? [];
  }

  int getSelectedCountForQuestion(int questionId) {
    return getSelectedOptionsForQuestion(questionId).length;
  }

  EditQuestionAnswerState copyWith({
    int? selectedQuestionId,
    Map<int, List<int>>? selectedOptions,
    bool? isSaving,
    String? errorMessage,
  }) {
    return EditQuestionAnswerState(
      selectedQuestionId: selectedQuestionId ?? this.selectedQuestionId,
      selectedOptions: selectedOptions ?? this.selectedOptions,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
    );
  }
}

class EditQuestionAnswerController
    extends StateNotifier<EditQuestionAnswerState> {
  EditQuestionAnswerController(this.ref, {required this.questionId})
    : super(const EditQuestionAnswerState(selectedOptions: {})) {
    _initialize();
  }

  final Ref ref;
  final int questionId;
  final ProfileRepository _repository = ProfileRepository();

  Future<void> _initialize() async {
    try {
      final localDataSource = AuthLocalDataSource();
      final user = await localDataSource.getCurrentUser();
      Map<int, List<int>> questionAnswers = {};

      if (user?.questionAnswers != null && user!.questionAnswers!.isNotEmpty) {
        try {
          final decoded = jsonDecode(user.questionAnswers!);
          if (decoded is List) {
            for (final item in decoded) {
              if (item is Map<String, dynamic>) {
                final qId = item['question_id'] as int?;
                final options = item['selected_options'];
                if (qId != null && options is List) {
                  questionAnswers[qId] = List<int>.from(
                    options
                        .map(
                          (e) => e is int ? e : int.tryParse(e.toString()) ?? 0,
                        )
                        .where((e) => e > 0),
                  );
                }
              }
            }
          }
        } catch (e) {
          print(
            '[EditQuestionAnswerController] Error parsing question answers: $e',
          );
        }
      }

      // Only update state if controller hasn't been disposed
      // StateNotifier throws StateError if accessed after dispose
      try {
        state = state.copyWith(
          selectedQuestionId: questionId,
          selectedOptions: questionAnswers,
        );
      } on StateError catch (e) {
        // Controller was disposed during initialization, ignore
        print(
          '[EditQuestionAnswerController] Controller disposed during state update: $e',
        );
      }
    } catch (e) {
      // Any other error during initialization
      print('[EditQuestionAnswerController] Error during initialization: $e');
    }
  }

  void selectQuestion(int questionId) {
    state = state.copyWith(selectedQuestionId: questionId);
  }

  void toggleOption(int questionId, int optionId) {
    final current = Map<int, List<int>>.from(state.selectedOptions);
    final options = List<int>.from(current[questionId] ?? []);

    if (options.contains(optionId)) {
      options.remove(optionId);
    } else {
      if (options.length < 10) {
        options.add(optionId);
      } else {
        return; // Max reached
      }
    }

    current[questionId] = options;
    state = state.copyWith(selectedOptions: current);
  }

  Future<bool> save() async {
    final questionId = state.selectedQuestionId;
    if (questionId == null) return false;
    final selected = state.selectedOptions[questionId] ?? [];
    if (selected.isEmpty) return false;

    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final answers = selected.map((e) => e.toString()).toList();
      await _repository.updateQuestionAnswers(
        questionId: questionId,
        answers: answers,
      );
      state = state.copyWith(isSaving: false);
      ref.invalidate(localUserProvider);
      return true;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return false;
  }
}

final editQuestionAnswerControllerProvider = legacy
    .StateNotifierProvider
    .autoDispose
    .family<EditQuestionAnswerController, EditQuestionAnswerState, int>(
      (ref, questionId) =>
          EditQuestionAnswerController(ref, questionId: questionId),
    );

class EditBioState {
  const EditBioState({
    required this.value,
    required this.maxLength,
    this.isSaving = false,
    this.errorMessage,
    this.didSave = false,
    this.isDirty = false,
  });

  final String value;
  final int maxLength;
  final bool isSaving;
  final String? errorMessage;
  final bool didSave;
  final bool isDirty;

  bool get isValid => value.length <= maxLength;

  bool get canSubmit => isValid && !isSaving && isDirty;

  int get remaining => maxLength - value.length;

  EditBioState copyWith({
    String? value,
    bool? isSaving,
    String? errorMessage,
    bool? didSave,
    bool? isDirty,
  }) {
    return EditBioState(
      value: value ?? this.value,
      maxLength: maxLength,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      didSave: didSave ?? this.didSave,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

class EditBioController extends StateNotifier<EditBioState> {
  EditBioController(
    this.ref, {
    required String initialValue,
    this.maxLength = 100,
  }) : _baselineValue = initialValue.trim(),
       super(
         EditBioState(
           value: initialValue,
           maxLength: maxLength,
           isDirty: false,
         ),
       );

  final Ref ref;
  final int maxLength;
  final ProfileRepository _repository = ProfileRepository();
  String _baselineValue;

  void onChanged(String value) {
    final isDirty = value.trim() != _baselineValue;
    state = state.copyWith(
      value: value,
      errorMessage: null,
      didSave: false,
      isDirty: isDirty,
    );
  }

  Future<UserData?> save() async {
    if (!state.canSubmit) return null;
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final updated = await _repository.updateBio(state.value.trim());
      state = state.copyWith(isSaving: false, didSave: true, isDirty: false);
      _baselineValue = state.value.trim();
      ref.invalidate(localUserProvider);
      return updated;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return null;
  }
}

class EditDobState {
  const EditDobState({
    required this.value,
    this.isSaving = false,
    this.errorMessage,
    this.didSave = false,
    this.isDirty = false,
  });

  final DateTime value;
  final bool isSaving;
  final String? errorMessage;
  final bool didSave;
  final bool isDirty;

  bool get canSubmit => !isSaving && isDirty;

  EditDobState copyWith({
    DateTime? value,
    bool? isSaving,
    String? errorMessage,
    bool? didSave,
    bool? isDirty,
  }) {
    return EditDobState(
      value: value ?? this.value,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage ?? this.errorMessage,
      didSave: didSave ?? this.didSave,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

class EditDobController extends StateNotifier<EditDobState> {
  EditDobController(this.ref, {required DateTime initialValue})
      : _baselineValue = initialValue,
        super(EditDobState(value: initialValue)) {
    _baselineValue = initialValue;
  }

  final Ref ref;
  late DateTime _baselineValue;

  void updateValue(DateTime newValue) {
    if (newValue == state.value) return;

    state = state.copyWith(
      value: newValue,
      isDirty: newValue != _baselineValue,
    );
  }

  Future<bool> submit() async {
    if (!state.canSubmit) return false;

    state = state.copyWith(isSaving: true, errorMessage: null);

    try {
      final repository = ref.read(profileRepositoryProvider);
      await repository.updateDob(state.value);

      state = state.copyWith(
        isSaving: false,
        didSave: true,
        isDirty: false,
      );

      _baselineValue = state.value;
      ref.invalidate(localUserProvider);
      return true;
    } on ProfileEditException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
    return false;
  }
}

final editDobControllerProvider = legacy.StateNotifierProvider.autoDispose
    .family<EditDobController, EditDobState, DateTime>(
      (ref, initialValue) => EditDobController(ref, initialValue: initialValue),
    );

final editBioControllerProvider = legacy.StateNotifierProvider.autoDispose
    .family<EditBioController, EditBioState, String>(
      (ref, initialValue) => EditBioController(ref, initialValue: initialValue),
    );
