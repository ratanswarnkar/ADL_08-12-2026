import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/family/models/update_family_announcement_request.dart';
import 'package:grandMastii/features/family/models/update_family_request.dart';
import 'package:grandMastii/features/family/repository/update_family_repository.dart';

enum UpdateFamilyStatus { initial, loading, success, error }

class UpdateFamilyState {
  final UpdateFamilyStatus status;
  final String? errorMessage;
  final String? successMessage;

  const UpdateFamilyState({
    this.status = UpdateFamilyStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  UpdateFamilyState copyWith({
    UpdateFamilyStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return UpdateFamilyState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class UpdateFamilyController extends StateNotifier<UpdateFamilyState> {
  UpdateFamilyController(this.ref) : super(const UpdateFamilyState());

  final Ref ref;
  final UpdateFamilyRepository _repository = UpdateFamilyRepository();

  Future<bool> updateFamily(UpdateFamilyRequest request) async {
    state = state.copyWith(status: UpdateFamilyStatus.loading);

    try {
      final apiResponse = await _repository.updateFamily(request);
      if (apiResponse.isSuccess && apiResponse.data != null) {
        final data = apiResponse.data!;
        state = state.copyWith(
          status: UpdateFamilyStatus.success,
          successMessage: data.message,
        );
        return true;
      }

      state = state.copyWith(
        status: UpdateFamilyStatus.error,
        errorMessage: apiResponse.error?.message ?? 'Failed to update family',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: UpdateFamilyStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateFamilyAnnouncement(
    UpdateFamilyAnnouncementRequest request,
  ) async {
    state = state.copyWith(status: UpdateFamilyStatus.loading);

    try {
      final apiResponse =
          await _repository.updateFamilyAnnouncement(request);
      if (apiResponse.isSuccess && apiResponse.data != null) {
        final data = apiResponse.data!;
        state = state.copyWith(
          status: UpdateFamilyStatus.success,
          successMessage: data.message,
        );
        return true;
      }

      state = state.copyWith(
        status: UpdateFamilyStatus.error,
        errorMessage:
            apiResponse.error?.message ?? 'Failed to update family announcement',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: UpdateFamilyStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void reset() {
    state = const UpdateFamilyState();
  }
}

final updateFamilyRepositoryProvider = Provider<UpdateFamilyRepository>((ref) {
  return UpdateFamilyRepository();
});

final updateFamilyControllerProvider =
    StateNotifierProvider<UpdateFamilyController, UpdateFamilyState>(
  (ref) => UpdateFamilyController(ref),
);

