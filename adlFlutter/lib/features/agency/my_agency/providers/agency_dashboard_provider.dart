import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/agency_dashboard.dart';
import '../repository/agency_repository.dart';

final agencyDashboardProvider =
    StateNotifierProvider<AgencyDashboardNotifier, AsyncValue<AgencyDashboard>>(
      (ref) {
        return AgencyDashboardNotifier(ref);
      },
    );

class AgencyDashboardNotifier
    extends StateNotifier<AsyncValue<AgencyDashboard>> {
  final Ref ref;
  final AgencyRepository _repository = AgencyRepository();

  AgencyDashboardNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    state = const AsyncValue.loading();
    try {
      final response = await _repository.fetchAgencyDashboard();
      if (response.isSuccess && response.data != null) {
        state = AsyncValue.data(response.data!);
      } else {
        state = AsyncValue.error(
          response.error?.message ?? 'Failed to load agency dashboard',
          StackTrace.current,
        );
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await fetchDashboard();
  }
}
