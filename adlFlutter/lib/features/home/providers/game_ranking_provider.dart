import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/game_ranking_model.dart';
import '../repository/game_ranking_repository.dart';

// Repository Provider
final lbRepoProvider = Provider((ref) => LeaderboardRepository());

// Filter States (Default: day, ludo)
final lbFilterProvider = StateProvider<String>((ref) => 'day');
final lbTypeProvider = StateProvider<String>((ref) => 'ludo');

// Main Data Provider (Watch filters to auto-refresh)
final leaderboardListProvider = FutureProvider<List<LeaderboardUser>>((
  ref,
) async {
  final repo = ref.watch(lbRepoProvider);
  final filter = ref.watch(lbFilterProvider);
  final type = ref.watch(lbTypeProvider);

  return repo.fetchLeaderboard(filter: filter, type: type);
});
