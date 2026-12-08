import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../auth/data_source/auth_local_data_source.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../profile/repository/profile_repository.dart';
import '../models/agency.dart';
import '../models/agency_registration.dart';
import '../providers/agency_details_provider.dart';
import '../repository/agency_repository.dart';

final agencyRegistrationProvider =
    StateNotifierProvider<AgencyRegistrationNotifier, AgencyRegistrationState>((
      ref,
    ) {
      return AgencyRegistrationNotifier(ref);
    });

class AgencyRegistrationState {
  final AgencyRegistration? registration;
  final bool isLoading;
  final String? error;
  final bool isSubmitted;

  AgencyRegistrationState({
    this.registration,
    this.isLoading = false,
    this.error,
    this.isSubmitted = false,
  });

  AgencyRegistrationState copyWith({
    AgencyRegistration? registration,
    bool? isLoading,
    String? error,
    bool? isSubmitted,
  }) {
    return AgencyRegistrationState(
      registration: registration ?? this.registration,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }
}

class AgencyRegistrationNotifier
    extends StateNotifier<AgencyRegistrationState> {
  final Ref ref;
  final AgencyRepository _repository = AgencyRepository();
  final ProfileRepository _profileRepository = ProfileRepository();
  final AuthLocalDataSource _localDataSource = AuthLocalDataSource();

  AgencyRegistrationNotifier(this.ref) : super(AgencyRegistrationState());

  AgencyRegistration _empty({
    String agencyName = '',
    String whatsappContact = '',
    String agencyEmail = '',
    String payMode = 'bank',
  }) {
    return AgencyRegistration(
      agencyName: agencyName,
      whatsappContact: whatsappContact,
      agencyEmail: agencyEmail,
      payMode: payMode,
    );
  }

  void updateAgencyName(String agencyName) {
    final current = state.registration;
    state = state.copyWith(
      registration: current != null
          ? current.copyWith(agencyName: agencyName)
          : _empty(agencyName: agencyName),
      error: null,
    );
  }

  void updateWhatsappContact(String whatsappContact) {
    final current = state.registration;
    state = state.copyWith(
      registration: current != null
          ? current.copyWith(whatsappContact: whatsappContact)
          : _empty(whatsappContact: whatsappContact),
      error: null,
    );
  }

  void updateAgencyEmail(String agencyEmail) {
    final current = state.registration;
    state = state.copyWith(
      registration: current != null
          ? current.copyWith(agencyEmail: agencyEmail)
          : _empty(agencyEmail: agencyEmail),
      error: null,
    );
  }

  void updatePayMode(String payMode) {
    final current = state.registration;
    state = state.copyWith(
      registration: current != null
          ? current.copyWith(payMode: payMode)
          : _empty(payMode: payMode),
      error: null,
    );
  }

  Future<void> submitRegistration(int ownerUserId) async {
    final registration = state.registration;
    if (registration == null) {
      state = state.copyWith(error: 'Please fill in all required fields');
      return;
    }

    final phoneError = registration.phoneValidationError;
    final emailError = registration.emailValidationError;
    if (registration.agencyName.trim().isEmpty) {
      state = state.copyWith(error: 'Please enter agency name');
      return;
    }
    if (phoneError != null) {
      state = state.copyWith(error: phoneError);
      return;
    }
    if (emailError != null) {
      state = state.copyWith(error: emailError);
      return;
    }
    if (!registration.isValid) {
      state = state.copyWith(error: 'Please fill in all required fields');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final registration = state.registration!.copyWith(
        ownerId: ownerUserId.toString(),
      );
      final response = await _repository.registerAgency(registration);

      if (response.isSuccess && response.data != null) {
        // Register API returns { agency_id } — persist immediately (profile may lag).
        final agencyIdFromRegister = _parseAgencyId(response.data ?? {});
        if (agencyIdFromRegister != null && agencyIdFromRegister > 0) {
          await _persistAgencyIdLocally(
            ownerUserId: ownerUserId,
            agencyId: agencyIdFromRegister,
            agencyName: registration.agencyName,
          );
        }
        // Refresh profile + agency before success UI.
        try {
          await _profileRepository.fetchAndSaveProfile(
            ownerUserId,
            ownerUserId,
            forceRefresh: true,
          );
          ref.invalidate(localUserProvider);

          final user = await ref.read(localUserProvider.future);
          final agencyId =
              agencyIdFromRegister ?? user?.agencyId ?? user?.myAgency?.id;
          if (agencyId != null && agencyId > 0) {
            // Ensure local still has agency after profile overwrite.
            await _persistAgencyIdLocally(
              ownerUserId: ownerUserId,
              agencyId: agencyId,
              agencyName: registration.agencyName,
            );
            await ref
                .read(agencyDetailsProvider.notifier)
                .refresh(agencyId: agencyId);
            ref.invalidate(localUserProvider);
            await ref.read(localUserProvider.future);
          }
        } catch (e) {
          print(
            '[AgencyRegistrationNotifier] Error refreshing profile after registration: $e',
          );
        }

        state = state.copyWith(
          isLoading: false,
          isSubmitted: true,
          error: null,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error:
              response.error?.message ??
              'Failed to register agency. Please try again.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to register agency. Please try again.',
      );
    }
  }

  void reset() {
    state = AgencyRegistrationState();
  }

  int? _parseAgencyId(Map<String, dynamic> data) {
    final nested = data['data'];
    final raw =
        data['agency_id'] ??
        (nested is Map ? nested['agency_id'] : null) ??
        data['id'] ??
        (nested is Map ? nested['id'] : null);
    if (raw is int) return raw;
    if (raw is double) return raw.toInt();
    if (raw is String) return int.tryParse(raw);
    return null;
  }

  Future<void> _persistAgencyIdLocally({
    required int ownerUserId,
    required int agencyId,
    String agencyName = '',
  }) async {
    final current =
        await _localDataSource.getCurrentUser() ??
        await _localDataSource.getUserById(ownerUserId);
    if (current == null) return;

    final existing = current.myAgency;
    final Agency agency;
    if (existing != null && existing.id == agencyId) {
      agency = existing;
    } else {
      agency = Agency.minimalStub(agencyId, status: 'pending').copyWith(
        agencyName: agencyName.isNotEmpty
            ? agencyName
            : (existing?.agencyName ?? ''),
        ownerUserId: ownerUserId,
        userId: ownerUserId,
      );
    }

    await _localDataSource.saveUser(
      current.copyWith(agencyId: agencyId, myAgency: agency),
    );
    ref.invalidate(localUserProvider);
  }
}
