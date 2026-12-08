import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:state_notifier/state_notifier.dart';

import '../models/crate_live_user_model.dart';
import '../repository/create_live_rooms_repo.dart';

class LiveStartNotifier extends StateNotifier<AsyncValue<LiveStartResponse?>> {
  final LiveRepository _repository;
  LiveStartNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<LiveStartResponse?> startLive(int userId) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.startLive(userId);
      state = AsyncValue.data(result);
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return null;
    }
  }
}

final liveStartProvider =
    StateNotifierProvider<LiveStartNotifier, AsyncValue<LiveStartResponse?>>((
      ref,
    ) {
      return LiveStartNotifier(ref.read(liveRepositoryProvider));
    });
