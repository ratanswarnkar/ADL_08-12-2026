import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import '../../profile/providers/local_user_provider.dart';
import 'pk_gift_vfx_provider.dart';
import 'live_pk_provider.dart' show livePkUserIdsMatch;
import '../models/live_chat_responce.dart';

final liveChatProvider =
    StateNotifierProvider<LiveChatNotifier, List<LiveChatMessage>>((ref) {
      return LiveChatNotifier(ref, ApiClient.instance);
    });

const String _kPkGiftVfxChatType = 'pk_gift_vfx';

class LiveChatNotifier extends StateNotifier<List<LiveChatMessage>> {
  LiveChatNotifier(this._ref, this._apiClient) : super([]);

  final Ref _ref;
  final ApiClient _apiClient;

  void initChat(String liveId) {
    debugPrint("🚀 Socket: initChat starting for room $liveId");
    state = []; // Reset old messages

    _apiClient.socketService.rawSocket?.off(ApiConfig.liveChatSendEvent);

    _apiClient.socketService.rawSocket?.emit(ApiConfig.liveChatJoinEvent, {
      "liveId": liveId,
    });
    debugPrint("📡 Socket: Emitted livechat:join for $liveId");

    _apiClient.onLiveChatReceived((data) {
      debugPrint(
        "📥 SOCKET RAW DATA RECEIVED: $data",
      ); // 🔥 Ye print hona chahiye console mein

      if (data != null) {
        final Map<String, dynamic> chatData = (data['data'] != null)
            ? Map<String, dynamic>.from(data['data'] as Map)
            : Map<String, dynamic>.from(data);

        final msgType = chatData['type']?.toString() ?? 'text';
        if (msgType == _kPkGiftVfxChatType) {
          _handleIncomingPkGiftVfxSync(chatData);
          return;
        }

        try {
          final newMessage = LiveChatMessage.fromJson(chatData);

          state = [...state, newMessage];
          debugPrint(
            "✅ Message added to state. Total Messages: ${state.length}",
          );
        } catch (e) {
          debugPrint("❌ Error parsing chat message: $e");
        }
      }
    });
  }

  // live_chat_provider.dart mein changes:

  void sendMessage({
    required String userId,
    required String liveId,
    required String message,
    String type = 'text', // 🔥 Ye line add karein (default 'text')
    String? userName,
    String? userImage,
  }) {
    debugPrint("📤 Socket: Sending message of type: $type");

    _apiClient.emitLiveChatSend(
      userId: userId,
      liveId: liveId,
      message: message,
      type: type, // 🔥 API Client ko type pass karein
      userName: userName,
      userImage: userImage,
    );
  }

  void disposeChat() {
    debugPrint("🛑 Cleaning up Socket Chat");
    _apiClient.socketService.rawSocket?.off(ApiConfig.liveChatSendEvent);
    state = [];
  }

  /// Opponent (and rest of room) — does not add a visible chat line; same throw as [pk:score] path.
  void _handleIncomingPkGiftVfxSync(Map<String, dynamic> chatData) {
    try {
      final me = _ref.read(localUserProvider).value;
      final uid = chatData['userId']?.toString() ?? chatData['user_id']?.toString() ?? '';
      if (me != null && uid.isNotEmpty && livePkUserIdsMatch(uid, me.id.toString())) {
        return;
      }
      final message = chatData['message']?.toString() ?? '';
      int? g;
      int? giftCatalogId;
      final t = message.trim();
      if (t.startsWith('{')) {
        final o = jsonDecode(t);
        if (o is Map) {
          final m = Map<String, dynamic>.from(o);
          final raw = m['g'] ?? m['gift_value'] ?? m['giftValue'];
          if (raw is int) {
            g = raw;
          } else if (raw is num) {
            g = raw.toInt();
          } else {
            g = int.tryParse(raw?.toString() ?? '');
          }
          final rawI = m['i'] ?? m['gift_id'] ?? m['giftId'] ?? m['catalog_id'];
          if (rawI is int) {
            giftCatalogId = rawI;
          } else if (rawI is num) {
            giftCatalogId = rawI.toInt();
          } else {
            giftCatalogId = int.tryParse(rawI?.toString() ?? '');
          }
        }
      }
      g ??= int.tryParse(t);
      if (g == null || g <= 0) {
        return;
      }
      final sid = int.tryParse(uid);
      _ref.read(pkGiftVfxEventProvider.notifier).fire(
            g,
            sid,
            giftCatalogId: giftCatalogId,
          );
    } catch (e) {
      debugPrint('$_kPkGiftVfxChatType parse: $e');
    }
  }
}
