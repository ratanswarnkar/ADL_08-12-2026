import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/agency_level.dart';
import '../repository/agency_repository.dart';

final agencyLevelProvider = StateNotifierProvider.family<
  AgencyLevelNotifier,
  AsyncValue<AgencyLevelInfo>,
  int
>((ref, agencyId) {
  return AgencyLevelNotifier(agencyId);
});

class AgencyLevelNotifier extends StateNotifier<AsyncValue<AgencyLevelInfo>> {
  final int agencyId;
  final AgencyRepository _repository = AgencyRepository();

  AgencyLevelNotifier(this.agencyId) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    if (agencyId <= 0) {
      state = AsyncValue.error('Invalid agency id', StackTrace.current);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final response = await _repository.fetchAgencyLevel(agencyId);
      if (response.isSuccess && response.data != null) {
        state = AsyncValue.data(response.data!);
      } else {
        state = AsyncValue.error(
          response.error?.message ?? 'Failed to load agency level',
          StackTrace.current,
        );
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() => fetch();
}
