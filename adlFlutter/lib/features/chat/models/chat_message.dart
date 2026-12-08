import 'message_delivery_state.dart';
import 'message_type.dart';

/// Enhanced chat message model with delivery tracking and media support
class ChatMessage {
  final String id;
  final String conversationId;
  final int senderId;
  final int recipientId;
  final MessageType type;
  final String content; // Text content or media URL
  final MessageDeliveryState deliveryState;
  final DateTime timestamp;
  final DateTime? deliveredAt;
  final DateTime? readAt;
  final bool isRead;
  final int reactionCount;
  final String? senderAvatarUrl;
  final String? senderName;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final String? fileName;
  final int? fileSize;
  final String? mimeType;
  final String? replyToMessageId;
  final Map<String, dynamic>? metadata;
  final int? retryCount;
  final String? errorMessage;

  /// 🆕 Sequence number for reliable pagination and gap detection
  /// This is per-conversation sequential numbering (1, 2, 3...)
  final int? sequenceNumber;
  
  /// 🆕 Database ID for reference (internal use)
  final int? dbId;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.recipientId,
    required this.type,
    required this.content,
    this.deliveryState = MessageDeliveryState.sending,
    required this.timestamp,
    this.deliveredAt,
    this.readAt,
    this.isRead = false,
    this.reactionCount = 0,
    this.senderAvatarUrl,
    this.senderName,
    this.mediaUrl,
    this.thumbnailUrl,
    this.fileName,
    this.fileSize,
    this.mimeType,
    this.replyToMessageId,
    this.metadata,
    this.retryCount = 0,
    this.errorMessage,
    this.sequenceNumber,
    this.dbId,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      conversationId: json['conversation_id']?.toString() ?? '',
      senderId: json['sender_id'] as int? ?? json['user_id'] as int? ?? 0,
      recipientId: json['recipient_id'] as int? ?? 0,
      type: MessageTypeExtension.fromString(
        json['type'] as String? ?? json['message_type'] as String? ?? 'text',
      ),
      content: json['content'] as String? ?? json['message'] as String? ?? '',
      deliveryState: MessageDeliveryStateExtension.fromString(
        json['delivery_state'] as String? ?? 'sending',
      ),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String).toUtc()
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String).toUtc()
              : DateTime.now().toUtc(),
      deliveredAt: json['delivered_at'] != null
          ? DateTime.parse(json['delivered_at'] as String).toUtc()
          : null,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String).toUtc()
          : null,
      isRead: json['is_read'] is bool
          ? json['is_read'] as bool
          : (json['is_read'] is int ? json['is_read'] == 1 : false),
      reactionCount: json['reaction_count'] as int? ?? 0,
      senderAvatarUrl: json['sender_avatar_url'] as String?,
      senderName: json['sender_name'] as String?,
      mediaUrl: json['media_url'] as String? ?? json['media'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      fileName: json['file_name'] as String?,
      fileSize: json['file_size'] as int?,
      mimeType: json['mime_type'] as String?,
      replyToMessageId: json['reply_to_message_id']?.toString(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      retryCount: json['retry_count'] as int? ?? 0,
      errorMessage: json['error_message'] as String?,
      sequenceNumber: json['sequence_number'] as int?,
      dbId: json['db_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'recipient_id': recipientId,
      'type': type.value,
      'content': content,
      'delivery_state': deliveryState.value,
      'timestamp': timestamp.toIso8601String(),
      if (deliveredAt != null) 'delivered_at': deliveredAt!.toIso8601String(),
      if (readAt != null) 'read_at': readAt!.toIso8601String(),
      'is_read': isRead,
      'reaction_count': reactionCount,
      if (senderAvatarUrl != null) 'sender_avatar_url': senderAvatarUrl,
      if (senderName != null) 'sender_name': senderName,
      if (mediaUrl != null) 'media_url': mediaUrl,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (fileName != null) 'file_name': fileName,
      if (fileSize != null) 'file_size': fileSize,
      if (mimeType != null) 'mime_type': mimeType,
      if (replyToMessageId != null) 'reply_to_message_id': replyToMessageId,
      if (metadata != null) 'metadata': metadata,
      if (retryCount != null && retryCount! > 0) 'retry_count': retryCount,
      if (errorMessage != null) 'error_message': errorMessage,
      if (sequenceNumber != null) 'sequence_number': sequenceNumber,
      if (dbId != null) 'db_id': dbId,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    int? senderId,
    int? recipientId,
    MessageType? type,
    String? content,
    MessageDeliveryState? deliveryState,
    DateTime? timestamp,
    DateTime? deliveredAt,
    DateTime? readAt,
    bool? isRead,
    int? reactionCount,
    String? senderAvatarUrl,
    String? senderName,
    String? mediaUrl,
    String? thumbnailUrl,
    String? fileName,
    int? fileSize,
    String? mimeType,
    String? replyToMessageId,
    Map<String, dynamic>? metadata,
    int? retryCount,
    String? errorMessage,
    int? sequenceNumber,
    int? dbId,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      type: type ?? this.type,
      content: content ?? this.content,
      deliveryState: deliveryState ?? this.deliveryState,
      timestamp: timestamp ?? this.timestamp,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
      isRead: isRead ?? this.isRead,
      reactionCount: reactionCount ?? this.reactionCount,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      senderName: senderName ?? this.senderName,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      metadata: metadata ?? this.metadata,
      retryCount: retryCount ?? this.retryCount,
      errorMessage: errorMessage ?? this.errorMessage,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      dbId: dbId ?? this.dbId,
    );
  }

  /// Check if message is from current user
  bool isFromMe(int currentUserId) {
    return senderId == currentUserId;
  }

  /// Legacy compatibility - get text content
  String get text => content;
}

