import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';

import '../models/calling_requst.dart';

final callingRequestProvider =
    StateNotifierProvider<CallingRequestNotifier, List<CallingRequest>>((ref) {
      return CallingRequestNotifier(ref);
    });

/// Audience: `'audio'` or `'video'` while request is pending; cleared after accept/cancel.
final liveJoinPendingTypeProvider = StateProvider<String?>((ref) => null);

/// Host only: [userId] of the user you approved for **audio** co-host. PIP shows only
/// when this matches the remote (cleared on video accept, leave, or disconnect).
final liveHostAcceptedAudioCohostIdProvider = StateProvider<String?>((ref) => null);

class CallingRequestNotifier extends StateNotifier<List<CallingRequest>> {
  final Ref ref;
  bool _listenerAttached = false;

  CallingRequestNotifier(this.ref) : super([]) {
    attachSocketListener();
  }

  void attachSocketListener() {
    if (_listenerAttached) return;
    final socket = ApiClient.instance.socketService.rawSocket;
    if (socket == null) return;

    socket.off(ApiConfig.liveJoinRequestEvent);
    socket.on(ApiConfig.liveJoinRequestEvent, (data) {
      if (data == null) return;

      final userId =
          data['userId']?.toString() ??
          data['targetUserId']?.toString() ??
          data['audienceUserId']?.toString();
      if (userId != null && userId.isNotEmpty) {
        final newReq = CallingRequest(
          userId: userId,
          userName: data['userName'] ?? data['name'] ?? 'User',
          userImage: data['userImage'] ?? data['avatar'] ?? '',
          type: data['type'] ?? 'audio',
          requestTime: DateTime.now(),
        );

        // Add to list if not already present
        state = [...state.where((r) => r.userId != newReq.userId), newReq];
      }
    });
    _listenerAttached = true;
  }

  void removeRequest(String userId) {
    state = state.where((r) => r.userId != userId).toList();
  }
}
