import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/family/models/add_family_member_request.dart';
import 'package:grandMastii/features/family/repository/add_family_member_repository.dart';

enum AddFamilyMemberStatus { initial, loading, success, error }

class AddFamilyMemberState {
  final AddFamilyMemberStatus status;
  final String? errorMessage;
  final String? successMessage;
  /// Family id user has joined (only 1 family at a time)
  final int? joinedFamilyId;
  /// Family id for which API is currently in progress
  final int? joiningFamilyId;

  const AddFamilyMemberState({
    this.status = AddFamilyMemberStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.joinedFamilyId,
    this.joiningFamilyId,
  });

  AddFamilyMemberState copyWith({
    AddFamilyMemberStatus? status,
    String? errorMessage,
    String? successMessage,
    int? joinedFamilyId,
    int? joiningFamilyId,
  }) {
    return AddFamilyMemberState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      joinedFamilyId: joinedFamilyId ?? this.joinedFamilyId,
      joiningFamilyId: joiningFamilyId ?? this.joiningFamilyId,
    );
  }
}

class AddFamilyMemberController extends StateNotifier<AddFamilyMemberState> {
  AddFamilyMemberController(this.ref) : super(const AddFamilyMemberState());

  final Ref ref;
  final AddFamilyMemberRepository _repository = AddFamilyMemberRepository();

  /// Add a member to a family (user can only join 1 family)
  Future<bool> addFamilyMember(AddFamilyMemberRequest request) async {
    state = state.copyWith(
      status: AddFamilyMemberStatus.loading,
      joiningFamilyId: request.familyId,
    );

    try {
      final apiResponse = await _repository.addFamilyMember(request);

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final data = apiResponse.data!;
        state = state.copyWith(
          status: AddFamilyMemberStatus.success,
          successMessage: data.message,
          joinedFamilyId: request.familyId,
          joiningFamilyId: null,
        );
        return true;
      } else {
        state = state.copyWith(
          status: AddFamilyMemberStatus.error,
          errorMessage:
              apiResponse.error?.message ?? 'Failed to add family member',
          joiningFamilyId: null,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: AddFamilyMemberStatus.error,
        errorMessage: e.toString(),
        joiningFamilyId: null,
      );
      return false;
    }
  }

  /// Reset state
  void reset() {
    state = const AddFamilyMemberState();
  }
}

final addFamilyMemberRepositoryProvider =
    Provider<AddFamilyMemberRepository>((ref) {
  return AddFamilyMemberRepository();
});

final addFamilyMemberControllerProvider =
    StateNotifierProvider<AddFamilyMemberController, AddFamilyMemberState>(
  (ref) => AddFamilyMemberController(ref),
);
