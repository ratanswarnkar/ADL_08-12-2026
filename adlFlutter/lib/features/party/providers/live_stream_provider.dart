// import 'package:flutter_riverpod/legacy.dart';
// import 'package:grandMastii/features/party/models/live_users.dart';
// import '../../../core/api/api_client.dart';
//
// final liveStreamProvider =
//     StateNotifierProvider<LiveStreamNotifier, List<LiveStream>>((ref) {
//       return LiveStreamNotifier();
//     });
//
// class LiveStreamNotifier extends StateNotifier<List<LiveStream>> {
//   LiveStreamNotifier() : super([]);
//
//   final _socket = ApiClient.instance;
//
//   void init() {
//     print("Initializing LiveStreamNotifier...");
//
//     _socket.onLiveStreamList((data) {
//       print(
//         "Data received from socket: $data",
//       ); // Check karein kya ye print ho raha hai?
//
//       if (data is List) {
//         try {
//           final list = data.map((e) => LiveStream.fromJson(e)).toList();
//           print("Successfully parsed ${list.length} streams");
//           state = list;
//         } catch (e) {
//           print("Error parsing LiveStream data: $e");
//         }
//       } else {
//         print("Unexpected live stream format: $data");
//       }
//     });
//
//     // 2. Check karein socket connected hai ya nahi emit karne se pehle
//     _socket.emitGetLiveStreams();
//   }
//
//   void updateStreams(List<LiveStream> streams) {
//     state = streams;
//   }
//
//   Future<void> joinLive(String liveId, String userId) async {
//     await _socket.connectSocket();
//     _socket.emitJoinLive(liveId: liveId, userId: userId);
//   }
// }
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/features/party/models/live_users.dart';
import '../../../core/api/api_client.dart';

final liveStreamProvider =
    StateNotifierProvider<LiveStreamNotifier, List<LiveStream>>((ref) {
      return LiveStreamNotifier();
    });

class LiveStreamNotifier extends StateNotifier<List<LiveStream>> {
  LiveStreamNotifier() : super([]);

  final _socket = ApiClient.instance;

  // 🔥 Live Users ki list store karne ke liye
  List<Map<String, dynamic>> _currentLiveUsers = [];
  List<Map<String, dynamic>> get currentLiveUsers => _currentLiveUsers;

  void init() {
    print("Initializing LiveStreamNotifier...");

    // 1. Listen for Live Streams List (Home Screen ke liye)
    _socket.onLiveStreamList((data) {
      print("Data received from socket (Streams): $data");

      if (data is List) {
        try {
          final list = data.map((e) => LiveStream.fromJson(e)).toList();
          print("Successfully parsed ${list.length} streams");
          state = list;
        } catch (e) {
          print("Error parsing LiveStream data: $e");
        }
      } else {
        print("Unexpected live stream format: $data");
      }
    });

    // 2. 🔥 Listen for Live Users (Inside a Room)
    _socket.onLiveUsers((data) {
      print("📥 Socket: live_users received: $data");
      if (data is List) {
        _currentLiveUsers = List<Map<String, dynamic>>.from(data);

        state = [...state];
      }
    });

    // Request initial data
    _socket.emitGetLiveStreams();
  }

  /// 🔥 Function to request users of a specific live room
  void fetchLiveUsers(String liveId) {
    print("📤 Emitting get_live_users for: $liveId");
    _socket.emitGetLiveUsers(liveId);
  }

  void updateStreams(List<LiveStream> streams) {
    state = streams;
  }

  Future<void> joinLive(String liveId, String userId) async {
    print("Joining Live: $liveId for User: $userId");
    await _socket.connectSocket();
    _socket.emitJoinLive(liveId: liveId, userId: userId);

    // Join karte hi users ki list bhi mang lo
    fetchLiveUsers(liveId);
  }

  void leaveLiveRoom() {
    _currentLiveUsers = [];
    _socket.offLiveUsers();
  }
}
