import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../auth/data_source/auth_local_data_source.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../models/agency.dart';
import '../repository/agency_repository.dart';

/// Fetches GET /agency/:id and syncs into local user.myAgency.
final agencyDetailsProvider =
    StateNotifierProvider<AgencyDetailsNotifier, AsyncValue<Agency?>>((ref) {
      return AgencyDetailsNotifier(ref);
    });

class AgencyDetailsNotifier extends StateNotifier<AsyncValue<Agency?>> {
  final Ref ref;
  final AgencyRepository _repository = AgencyRepository();
  final AuthLocalDataSource _localDataSource = AuthLocalDataSource();

  AgencyDetailsNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<Agency?> refresh({int? agencyId}) async {
    state = const AsyncValue.loading();
    try {
      final user = await _localDataSource.getCurrentUser();
      final resolvedId =
          agencyId ?? user?.agencyId ?? user?.myAgency?.id ?? 0;

      if (resolvedId <= 0) {
        print(
          '[AgencyDetailsNotifier] No agency id found — skip details refresh',
        );
        state = const AsyncValue.data(null);
        return null;
      }

      print('[AgencyDetailsNotifier] Fetching agency details id=$resolvedId');
      final response = await _repository.fetchAgencyDetails(resolvedId);
      if (response.isSuccess && response.data != null) {
        final agency = response.data!;
        print(
          '[AgencyDetailsNotifier] Agency details loaded: id=${agency.id}, status=${agency.status}',
        );

        if (agency.isRejected) {
          if (user != null) {
            await _localDataSource.saveUser(
              user.copyWith(clearAgencyId: true, clearMyAgency: true),
            );
            ref.invalidate(localUserProvider);
          }
          state = const AsyncValue.data(null);
          return null;
        }

        if (user != null) {
          final updated = user.copyWith(
            agencyId: resolvedId,
            myAgency: agency,
          );
          await _localDataSource.saveUser(updated);
          ref.invalidate(localUserProvider);
        }

        state = AsyncValue.data(agency);
        return agency;
      }

      final message =
          response.error?.message ?? 'Failed to load agency details';
      print('[AgencyDetailsNotifier] Fetch failed: $message');
      state = AsyncValue.error(message, StackTrace.current);
      return null;
    } catch (error, stackTrace) {
      print('[AgencyDetailsNotifier] Error: $error');
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
