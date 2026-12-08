import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../profile/providers/local_user_provider.dart';
import '../../../profile/repository/profile_repository.dart';
import '../providers/agency_details_provider.dart';
import '../repository/agency_repository.dart';

final joinAgencyProvider =
    StateNotifierProvider<JoinAgencyNotifier, JoinAgencyState>((ref) {
      return JoinAgencyNotifier(ref);
    });

class JoinAgencyState {
  final bool isLoading;
  final bool isSubmitted;
  final String? message;
  final String? error;

  const JoinAgencyState({
    this.isLoading = false,
    this.isSubmitted = false,
    this.message,
    this.error,
  });

  JoinAgencyState copyWith({
    bool? isLoading,
    bool? isSubmitted,
    String? message,
    String? error,
    bool clearError = false,
    bool clearMessage = false,
  }) {
    return JoinAgencyState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      message: clearMessage ? null : (message ?? this.message),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class JoinAgencyNotifier extends StateNotifier<JoinAgencyState> {
  final Ref ref;
  final AgencyRepository _repository = AgencyRepository();
  final ProfileRepository _profileRepository = ProfileRepository();

  JoinAgencyNotifier(this.ref) : super(const JoinAgencyState());

  Future<void> joinAgency({
    required int userId,
    required int agencyId,
    String? type,
  }) async {
    state = state.copyWith(
      isLoading: true,
      isSubmitted: false,
      clearError: true,
      clearMessage: true,
    );

    try {
      final response = await _repository.joinAgency(
        userId: userId,
        agencyId: agencyId,
        type: type,
      );

      final body = response.data;
      final apiSuccess = body is Map<String, dynamic>
          ? body['success'] != false
          : true;
      final apiMessage = body is Map<String, dynamic>
          ? body['message']?.toString()
          : null;

      if (response.isSuccess && apiSuccess) {
        // Ensure local profile gets agency_id, then sync agency details.
        try {
          await _profileRepository.fetchAndSaveProfile(
            userId,
            userId,
            forceRefresh: true,
          );
          ref.invalidate(localUserProvider);
        } catch (_) {
          // Join request successful; profile refresh failure should not fail flow.
        }

        try {
          await ref
              .read(agencyDetailsProvider.notifier)
              .refresh(agencyId: agencyId);
        } catch (_) {
          // Details refresh failure should not fail join success.
        }

        state = state.copyWith(
          isLoading: false,
          isSubmitted: true,
          message: apiMessage ?? 'Join request sent successfully',
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          isSubmitted: false,
          error:
              apiMessage ??
              response.error?.message ??
              'Failed to send join request',
        );
      }
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isSubmitted: false,
        error: 'Failed to send join request',
      );
    }
  }

  void reset() {
    state = const JoinAgencyState();
  }
}
