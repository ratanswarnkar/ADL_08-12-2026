import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../auth/data_source/auth_local_data_source.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../profile/repository/profile_repository.dart';
import 'agency_dashboard_provider.dart';
import 'agency_details_provider.dart';
import 'agency_members_provider.dart';
import '../repository/agency_repository.dart';
import '../utils/agency_ownership.dart';

final quitAgencyProvider =
    StateNotifierProvider<QuitAgencyNotifier, QuitAgencyState>((ref) {
      return QuitAgencyNotifier(ref);
    });

class QuitAgencyState {
  final bool isLoading;
  final bool isSuccess;
  final String? message;
  final String? error;

  const QuitAgencyState({
    this.isLoading = false,
    this.isSuccess = false,
    this.message,
    this.error,
  });

  QuitAgencyState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? message,
    String? error,
  }) {
    return QuitAgencyState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      message: message ?? this.message,
      error: error ?? this.error,
    );
  }
}

class QuitAgencyNotifier extends StateNotifier<QuitAgencyState> {
  final Ref ref;
  final AgencyRepository _repository = AgencyRepository();
  final ProfileRepository _profileRepository = ProfileRepository();
  final AuthLocalDataSource _localDataSource = AuthLocalDataSource();

  QuitAgencyNotifier(this.ref) : super(const QuitAgencyState());

  Future<void> quitAgency({
    required int userId,
    required int agencyId,
  }) async {
    // Hard block: agency owners cannot quit.
    final dashboard = ref.read(agencyDashboardProvider).asData?.value;
    final members = ref.read(agencyMembersProvider);
    final localUser = await _localDataSource.getCurrentUser();
    final isOwner = isAgencyOwner(
      userId: userId,
      dashboard: dashboard,
      membersState: members,
      myAgency: localUser?.myAgency,
    );

    if (isOwner) {
      state = state.copyWith(
        isLoading: false,
        isSuccess: false,
        error: 'Agency owner cannot quit the agency',
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      isSuccess: false,
      message: null,
      error: null,
    );

    try {
      final response = await _repository.quitAgency(
        userId: userId,
        agencyId: agencyId,
      );

      if (response.isSuccess) {
        // Must use clear* flags — copyWith(myAgency: null) does not clear.
        final currentUser = await _localDataSource.getCurrentUser();
        if (currentUser != null) {
          await _localDataSource.saveUser(
            currentUser.copyWith(
              clearAgencyId: true,
              clearMyAgency: true,
            ),
          );
        }

        try {
          await _profileRepository.fetchAndSaveProfile(
            userId,
            userId,
            forceRefresh: true,
          );
          // Ensure local agency is still cleared even if profile payload is stale.
          final refreshed = await _localDataSource.getCurrentUser();
          if (refreshed != null &&
              (refreshed.agencyId != null || refreshed.myAgency != null)) {
            await _localDataSource.saveUser(
              refreshed.copyWith(
                clearAgencyId: true,
                clearMyAgency: true,
              ),
            );
          }
        } catch (_) {
          // Keep success flow even when profile refresh fails.
        }

        ref.invalidate(localUserProvider);
        ref.invalidate(agencyDashboardProvider);
        ref.invalidate(agencyDetailsProvider);
        ref.invalidate(agencyMembersProvider);

        state = state.copyWith(
          isLoading: false,
          isSuccess: true,
          message:
              response.data?['message']?.toString() ??
              'Agency quit successfully',
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.error?.message ?? 'Failed to quit agency',
        );
      }
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Failed to quit agency');
    }
  }

  void reset() {
    state = const QuitAgencyState();
  }
}
