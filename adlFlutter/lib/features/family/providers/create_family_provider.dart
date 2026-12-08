import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/family/models/create_family_request.dart';
import 'package:grandMastii/features/family/repository/create_family_repository.dart';

enum CreateFamilyStatus { initial, loading, success, error }

class CreateFamilyState {
  final CreateFamilyStatus status;
  final String? errorMessage;
  final String? successMessage;
  final int? familyId;

  const CreateFamilyState({
    this.status = CreateFamilyStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.familyId,
  });

  CreateFamilyState copyWith({
    CreateFamilyStatus? status,
    String? errorMessage,
    String? successMessage,
    int? familyId,
  }) {
    return CreateFamilyState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      familyId: familyId ?? this.familyId,
    );
  }
}

class CreateFamilyController extends StateNotifier<CreateFamilyState> {
  CreateFamilyController(this.ref) : super(const CreateFamilyState());

  final Ref ref;
  final CreateFamilyRepository _repository = CreateFamilyRepository();

  /// Create a new family
  Future<bool> createFamily(CreateFamilyRequest request) async {
    state = state.copyWith(status: CreateFamilyStatus.loading);

    try {
      final apiResponse = await _repository.createFamily(request);

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final data = apiResponse.data!;
        state = state.copyWith(
          status: CreateFamilyStatus.success,
          successMessage: data.message,
          familyId: data.familyId,
        );
        return true;
      } else {
        state = state.copyWith(
          status: CreateFamilyStatus.error,
          errorMessage: apiResponse.error?.message ?? 'Failed to create family',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: CreateFamilyStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Reset state
  void reset() {
    state = const CreateFamilyState();
  }
}

final createFamilyRepositoryProvider = Provider<CreateFamilyRepository>((ref) {
  return CreateFamilyRepository();
});

final createFamilyControllerProvider =
    StateNotifierProvider<CreateFamilyController, CreateFamilyState>(
  (ref) => CreateFamilyController(ref),
);
