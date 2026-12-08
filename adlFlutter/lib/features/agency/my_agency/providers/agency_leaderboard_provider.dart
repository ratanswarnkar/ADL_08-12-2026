import 'package:flutter_riverpod/legacy.dart';

import '../models/agency_leaderboard_entry.dart';
import '../repository/agency_repository.dart';

class AgencyLeaderboardState {
  final List<AgencyLeaderboardEntry> entries;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int page;
  final String? error;

  const AgencyLeaderboardState({
    this.entries = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.page = 1,
    this.error,
  });

  AgencyLeaderboardState copyWith({
    List<AgencyLeaderboardEntry>? entries,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? page,
    String? error,
    bool clearError = false,
  }) {
    return AgencyLeaderboardState(
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final agencyLeaderboardProvider =
    StateNotifierProvider<AgencyLeaderboardNotifier, AgencyLeaderboardState>((
      ref,
    ) {
      return AgencyLeaderboardNotifier();
    });

class AgencyLeaderboardNotifier
    extends StateNotifier<AgencyLeaderboardState> {
  final AgencyRepository _repository = AgencyRepository();
  static const int _limit = 10;

  AgencyLeaderboardNotifier() : super(const AgencyLeaderboardState()) {
    fetchLeaderboard();
  }

  Future<void> fetchLeaderboard({bool refresh = false}) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      page: 1,
      hasMore: true,
      entries: refresh ? state.entries : const [],
    );

    try {
      final response = await _repository.fetchAgencyLeaderboard(
        page: 1,
        limit: _limit,
      );
      if (response.isSuccess && response.data != null) {
        final pageData = response.data!;
        state = state.copyWith(
          isLoading: false,
          entries: pageData.entries,
          page: pageData.page,
          hasMore: pageData.hasMore,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error:
              response.error?.message ?? 'Failed to load agency leaderboard',
        );
      }
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: error.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || state.isLoading) return;

    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final nextPage = state.page + 1;
      final response = await _repository.fetchAgencyLeaderboard(
        page: nextPage,
        limit: _limit,
      );
      if (response.isSuccess && response.data != null) {
        final pageData = response.data!;
        final merged = [...state.entries, ...pageData.entries];
        // Keep unique by agencyId, prefer first occurrence (better rank).
        final seen = <int>{};
        final unique = <AgencyLeaderboardEntry>[];
        for (final entry in merged) {
          if (seen.add(entry.agencyId)) {
            unique.add(entry);
          }
        }
        unique.sort((a, b) => a.rank.compareTo(b.rank));

        state = state.copyWith(
          isLoadingMore: false,
          entries: unique,
          page: pageData.page,
          hasMore: pageData.hasMore,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoadingMore: false,
          error:
              response.error?.message ?? 'Failed to load more leaderboard',
        );
      }
    } catch (error) {
      state = state.copyWith(
        isLoadingMore: false,
        error: error.toString(),
      );
    }
  }

  Future<void> refresh() async {
    await fetchLeaderboard(refresh: true);
  }

  /// Load pages until [agencyId] is found (or leaderboard ends).
  Future<int?> resolveAgencyRank(int agencyId) async {
    if (agencyId <= 0) return null;

    AgencyLeaderboardEntry? find() {
      for (final entry in state.entries) {
        if (entry.agencyId == agencyId) return entry;
      }
      return null;
    }

    var match = find();
    if (match != null) return match.rank;

    if (state.entries.isEmpty && !state.isLoading) {
      await fetchLeaderboard();
      match = find();
      if (match != null) return match.rank;
    }

    // Page through until found (cap to avoid endless loops).
    var safety = 0;
    while (state.hasMore && safety < 20) {
      safety++;
      final before = state.page;
      await loadMore();
      if (state.page == before && !state.isLoadingMore) break;
      match = find();
      if (match != null) return match.rank;
    }

    return find()?.rank;
  }
}
