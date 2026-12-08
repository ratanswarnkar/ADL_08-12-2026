import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/profile/models/add_profile_backgrounds_request.dart';
import 'package:grandMastii/features/profile/repository/add_profile_backgrounds_repository.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';

enum AddProfileBackgroundsStatus { initial, loading, success, error }

class AddProfileBackgroundsState {
  final AddProfileBackgroundsStatus status;
  final String? errorMessage;
  final String? successMessage;

  const AddProfileBackgroundsState({
    this.status = AddProfileBackgroundsStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  AddProfileBackgroundsState copyWith({
    AddProfileBackgroundsStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return AddProfileBackgroundsState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class AddProfileBackgroundsController
    extends StateNotifier<AddProfileBackgroundsState> {
  AddProfileBackgroundsController(this.ref)
      : super(const AddProfileBackgroundsState());

  final Ref ref;
  final AddProfileBackgroundsRepository _repository =
      AddProfileBackgroundsRepository();

  /// Add profile background images
  /// [userId] - User ID
  /// [images] - List of image filenames e.g. ["bg1.png", "bg2.png", "bg3.png"]
  Future<bool> addProfileBackgrounds({
    required int userId,
    required List<String> images,
  }) async {
    if (images.isEmpty) {
      state = state.copyWith(
        status: AddProfileBackgroundsStatus.error,
        errorMessage: 'At least one image is required',
      );
      return false;
    }

    state = state.copyWith(status: AddProfileBackgroundsStatus.loading);

    try {
      final request = AddProfileBackgroundsRequest(
        userId: userId,
        images: images,
      );
      final apiResponse = await _repository.addProfileBackgrounds(request);

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final data = apiResponse.data!;
        ref.invalidate(visitedUserProfileResponseProvider(userId));
        state = state.copyWith(
          status: AddProfileBackgroundsStatus.success,
          successMessage: data.message,
        );
        return data.status;
      } else {
        state = state.copyWith(
          status: AddProfileBackgroundsStatus.error,
          errorMessage: apiResponse.error?.message ??
              'Failed to add profile backgrounds',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: AddProfileBackgroundsStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void reset() {
    state = const AddProfileBackgroundsState();
  }
}

final addProfileBackgroundsRepositoryProvider =
    Provider<AddProfileBackgroundsRepository>((ref) {
  return AddProfileBackgroundsRepository();
});

final addProfileBackgroundsControllerProvider =
    StateNotifierProvider<AddProfileBackgroundsController,
        AddProfileBackgroundsState>(
  (ref) => AddProfileBackgroundsController(ref),
);
