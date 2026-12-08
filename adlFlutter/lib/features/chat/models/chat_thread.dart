// import 'dart:ui';
//
// class ChatThread {
//   const ChatThread({
//     required this.id,
//     required this.title,
//     required this.message,
//     required this.time,
//     required this.icon,
//     required this.backgroundColor,
//     this.unreadCount = 0,
//     this.isOfficial = false,
//     this.tag,
//     this.trailingImage,
//     this.otherUserId,
//     this.isReadonly = false,
//   });
//
//   final String id;
//   final String title;
//   final String message;
//   final String time;
//   final String icon;
//   final Color backgroundColor;
//   final int unreadCount;
//   final bool isOfficial;
//   final String? tag;
//   final String? trailingImage;
//   final int? otherUserId;
//   /// Notice chats: user can only view messages, not send
//   final bool isReadonly;
// }
import 'dart:ui';

class ChatThread {
  const ChatThread({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.backgroundColor,
    this.unreadCount = 0,
    this.isOfficial = false,
    this.tag,
    this.trailingImage,
    this.otherUserId,
    this.isReadonly = false,
    this.onlineStatus,
    this.isRoomJoin,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final String icon;
  final Color backgroundColor;
  final int unreadCount;
  final bool isOfficial;
  final String? tag;
  final String? trailingImage;
  final int? otherUserId;
  final bool isReadonly;

  // 👇 new fields
  final int? onlineStatus; // 1 => online
  final int? isRoomJoin; // 1 => room me join
}
