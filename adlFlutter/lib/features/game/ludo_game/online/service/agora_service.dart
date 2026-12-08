// import 'package:agora_rtc_engine/agora_rtc_engine.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:permission_handler/permission_handler.dart';
//
//
//
// class AgoraManager {
//   static const String _appId = "<REDACTED_AGORA_APP_ID>";
//
//   RtcEngine? _engine;
//   bool _isInitialized = false;
//   bool _isMuted = false;
//
//   Function(int uid)? onUserJoined;
//   Function(int uid)? onUserLeft;
//   Function(int uid, bool isSpeaking)? onSpeakingUpdate; // NEW
//   Function(String error)? onError;                       // NEW
//
//   bool get isMuted => _isMuted;
//   bool get isInitialized => _isInitialized;
//
//   Future<void> initAgora() async {
//     if (_isInitialized) return;
//
//     final status = await Permission.microphone.request();
//     if (!status.isGranted) {
//       onError?.call('Microphone permission denied');
//       return;
//     }
//
//     _engine = createAgoraRtcEngine();
//     await _engine!.initialize(const RtcEngineContext(
//       appId: _appId,
//       channelProfile: ChannelProfileType.channelProfileCommunication,
//     ));
//
//     _engine!.registerEventHandler(RtcEngineEventHandler(
//       onJoinChannelSuccess: (connection, elapsed) async {
//         print("✅ Agora joined success: ${connection.channelId}");
//         try {
//           await _engine?.setEnableSpeakerphone(true);
//           print("🔊 Speakerphone enabled");
//         } catch (e) {
//           print("⚠️ Speakerphone error: $e");
//         }
//       },
//       onUserJoined: (connection, remoteUid, elapsed) {
//         onUserJoined?.call(remoteUid);
//       },
//       onUserOffline: (connection, remoteUid, reason) {
//         onUserLeft?.call(remoteUid);
//       },
//
//       onAudioVolumeIndication: (connection, speakers, speakerNumber, totalVolume) {
//         for (final speaker in speakers) {
//           final uid = speaker.uid ?? 0;
//           final isSpeaking = (speaker.volume ?? 0) > 30;
//           onSpeakingUpdate?.call(uid, isSpeaking);
//         }
//       },
//       // ── NEW: error handling ────────────────────────────────────
//       onError: (err, msg) {
//         onError?.call('Agora error: $err — $msg');
//         print("❌ Agora error: $err $msg");
//       },
//       onLeaveChannel: (connection, stats) {
//         print("🚪 Agora left channel");
//       },
//     ));
//
//     // ── NEW: speaking detection on karo ───────────────────────────
//     // interval: 200ms, smooth: 3 = stable reading
//     await _engine!.enableAudioVolumeIndication(
//       interval: 200,
//       smooth: 3,
//       reportVad: true,
//     );
//
//     _isInitialized = true;
//   }
//
//   Future<void> joinVoiceChannel(String roomCode, int uid) async {
//     if (!_isInitialized) await initAgora();
//     if (_engine == null) return;
//
//     await _engine!.joinChannel(
//       token: '',
//       channelId: roomCode,  // roomCode = Agora channel name
//       uid: uid,             // seatIndex (0-3) use karo
//       options: const ChannelMediaOptions(
//         clientRoleType: ClientRoleType.clientRoleBroadcaster,
//         publishMicrophoneTrack: true,
//         autoSubscribeAudio: true,
//       ),
//     );
//
//     // await _engine!.setEnableSpeakerphone(true);
//     await _engine!.enableAudio();
//   }
//
//   // ── FIXED: isMuted state track karo ───────────────────────────
//   Future<void> toggleMic() async {
//     _isMuted = !_isMuted;
//     await _engine?.muteLocalAudioStream(_isMuted);
//   }
//
//   // ── App background mein jaye toh auto mute ────────────────────
//   Future<void> setMuted(bool muted) async {
//     _isMuted = muted;
//     await _engine?.muteLocalAudioStream(_isMuted);
//   }
//
//   Future<void> leave() async {
//     if (_engine != null) {
//       await _engine!.leaveChannel();
//       await _engine!.release();
//       _engine = null;
//       _isInitialized = false;
//       _isMuted = false;
//     }
//   }
// }
//
// class PlayerVoiceInfo {
//   final int    uid;
//   final String name;
//   final Color  color;
//   final bool   isMuted;
//
//   const PlayerVoiceInfo({
//     required this.uid,
//     required this.name,
//     required this.color,
//     this.isMuted = false,
//   });
//
//   PlayerVoiceInfo copyWith({
//     String? name,
//     Color?  color,
//     bool?   isMuted,
//   }) => PlayerVoiceInfo(
//     uid:     uid,
//     name:    name    ?? this.name,
//     color:   color   ?? this.color,
//     isMuted: isMuted ?? this.isMuted,
//   );
// }
//
// class VoiceProvider extends ChangeNotifier {
//   final AgoraManager _manager = AgoraManager();
//
//   // ── State ──
//   bool _isJoined = false;
//   bool get isJoined => _isJoined;
//   bool get isMuted  => _manager.isMuted;
//
//   int? _mySeat;
//   int? get mySeat => _mySeat;
//
//   // uid → PlayerVoiceInfo (uid = seatIndex)
//   final Map<int, PlayerVoiceInfo> playersMap = {};
//
//   // uid → speaking
//   final Map<int, bool> speakingMap = {};
//
//   String? _errorMsg;
//   String? get errorMsg => _errorMsg;
//
//   // Seat colors — Ludo colors
//   static const List<Color> seatColors = [
//     Color(0xFF3B82F6), // 0 = blue
//     Color(0xFFEF4444), // 1 = red
//     Color(0xFF22C55E), // 2 = green
//     Color(0xFFF59E0B), // 3 = yellow
//   ];
//
//   VoiceProvider() {
//     _manager.onUserJoined = (uid) {
//
//       if (!playersMap.containsKey(uid)) {
//         playersMap[uid] = PlayerVoiceInfo(
//           uid:   uid,
//           name:  'Player ${uid + 1}',
//           color: seatColors[uid % 4],
//         );
//       }
//       speakingMap[uid] = false;
//       notifyListeners();
//     };
//
//     _manager.onUserLeft = (uid) {
//       playersMap.remove(uid);
//       speakingMap.remove(uid);
//       notifyListeners();
//     };
//
//     _manager.onSpeakingUpdate = (uid, isSpeaking) {
//       if (speakingMap[uid] != isSpeaking) {
//         speakingMap[uid] = isSpeaking;
//         notifyListeners();
//       }
//     };
//
//     _manager.onError = (msg) {
//       _errorMsg = msg;
//       notifyListeners();
//     };
//   }
//
//   Future<void> init() async {
//     await _manager.initAgora();
//   }
//
//   // ── Next available seat (0-3) ──
//   int? nextAvailableSeat() {
//     for (int i = 0; i < 4; i++) {
//       if (!playersMap.containsKey(i)) return i;
//     }
//     return null; // full
//   }
//
//   bool get isRoomFull => playersMap.length >= 4;
//
//   // ── JOIN ──
//   Future<String?> joinVoice({
//     required String roomCode,
//     required String playerName,
//     int? forceSeat, // test mein force karna ho toh
//   }) async {
//     final seat = forceSeat ?? nextAvailableSeat();
//     if (seat == null) return 'Room is full (4/4)';
//
//     await _manager.joinVoiceChannel(roomCode, seat);
//
//     _mySeat = seat;
//     _isJoined = true;
//
//     // Apna info add karo
//     playersMap[seat] = PlayerVoiceInfo(
//       uid:   seat,
//       name:  playerName,
//       color: seatColors[seat],
//     );
//     speakingMap[seat] = false;
//
//     notifyListeners();
//     return null; // null = success
//   }
//
//   // ── LEAVE ──
//   Future<void> leaveVoice() async {
//     if (_mySeat != null) {
//       playersMap.remove(_mySeat);
//       speakingMap.remove(_mySeat);
//     }
//     await _manager.leave();
//     _isJoined = false;
//     _mySeat   = null;
//     notifyListeners();
//   }
//
//   // ── MUTE ──
//   Future<void> toggleMute() async {
//     await _manager.toggleMic();
//     if (_mySeat != null && playersMap.containsKey(_mySeat)) {
//       playersMap[_mySeat!] = playersMap[_mySeat!]!.copyWith(
//         isMuted: _manager.isMuted,
//       );
//     }
//     notifyListeners();
//   }
//
//   bool isSpeaking(int uid) => speakingMap[uid] ?? false;
//   bool isInChannel(int uid) => playersMap.containsKey(uid);
//
//   PlayerVoiceInfo? getPlayer(int uid) => playersMap[uid];
//
//   void onAppBackground() => _manager.setMuted(true);
//   void onAppForeground() => _manager.setMuted(false);
//
//   void clearError() {
//     _errorMsg = null;
//     notifyListeners();
//   }
//
//   @override
//   void dispose() {
//     _manager.leave();
//     super.dispose();
//   }
// }
