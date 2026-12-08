/// Represents a conversation/chat between two users
/// Also supports notice chats (global_notice) which are read-only
class Conversation {
  final String id;
  final int participant1Id;
  final int? participant2Id; // null for notice chats
  final String? lastMessageId;
  final String? lastMessageText;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  // Other participant info (from API)
  final int? otherParticipantId;
  final String? otherParticipantName;
  final String? otherParticipantEmail;
  final String? otherParticipantAvatar;
  final int? otherParticipantStatus;

  // Notice chat fields (from API - conversation_type: global_notice)
  final String? conversationName; // Use when other_participant is null
  final String? conversationType; // e.g. 'global_notice'
  final bool isReadonly; // Notice chats: user can only view, not send

  Conversation({
    required this.id,
    required this.participant1Id,
    this.participant2Id,
    this.lastMessageId,
    this.lastMessageText,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
    this.otherParticipantId,
    this.otherParticipantName,
    this.otherParticipantEmail,
    this.otherParticipantAvatar,
    this.otherParticipantStatus,
    this.conversationName,
    this.conversationType,
    this.isReadonly = false,
  });

  /// Display name: for global_notice use conversation_name, for normal chats use other_participant name
  String get displayName {
    if (conversationType == 'global_notice' &&
        conversationName != null &&
        conversationName!.trim().isNotEmpty) {
      return conversationName!;
    }
    return otherParticipantName ?? conversationName ?? 'Notice';
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    // Extract other_participant data if present
    Map<String, dynamic>? otherParticipant;
    if (json['other_participant'] != null) {
      otherParticipant = json['other_participant'] is Map<String, dynamic>
          ? json['other_participant'] as Map<String, dynamic>
          : null;
    }
    
    // participant2_id can be null for notice chats
    final participant2IdRaw = json['participant2_id'];
    final participant2Id = participant2IdRaw != null ? (participant2IdRaw as num).toInt() : null;

    // Notice chat fields
    final convType = json['conversation_type'] as String?;
    final isReadonly = (json['is_readonly'] as int? ?? 0) == 1 ||
        convType == 'global_notice';

    return Conversation(
      id: json['id'] as String,
      participant1Id: (json['participant1_id'] as num).toInt(),
      participant2Id: participant2Id,
      lastMessageId: json['last_message_id']?.toString(),
      lastMessageText: json['last_message_text'] as String? ?? json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String).toUtc()
          : null,
      unreadCount: json['unread_count'] as int? ?? 0,
      isArchived: json['is_archived'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toUtc(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      otherParticipantId: otherParticipant?['id'] as int?,
      otherParticipantName: otherParticipant?['name'] as String?,
      otherParticipantEmail: otherParticipant?['email'] as String?,
      otherParticipantAvatar: otherParticipant?['avatar'] as String?,
      otherParticipantStatus: otherParticipant?['status'] as int?,
      conversationName: json['conversation_name'] as String?,
      conversationType: convType,
      isReadonly: isReadonly,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participant1_id': participant1Id,
      'participant2_id': participant2Id ?? 0,
      if (lastMessageId != null) 'last_message_id': lastMessageId,
      if (lastMessageText != null) 'last_message_text': lastMessageText,
      if (lastMessageAt != null)
        'last_message_at': lastMessageAt!.toIso8601String(),
      'unread_count': unreadCount,
      'is_archived': isArchived,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (metadata != null) 'metadata': metadata,
      if (otherParticipantId != null)
        'other_participant': {
          'id': otherParticipantId,
          'name': otherParticipantName,
          'email': otherParticipantEmail,
          'avatar': otherParticipantAvatar,
          'status': otherParticipantStatus,
        },
    };
  }

  Conversation copyWith({
    String? id,
    int? participant1Id,
    int? participant2Id,
    String? lastMessageId,
    String? lastMessageText,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
    int? otherParticipantId,
    String? otherParticipantName,
    String? otherParticipantEmail,
    String? otherParticipantAvatar,
    int? otherParticipantStatus,
    String? conversationName,
    String? conversationType,
    bool? isReadonly,
  }) {
    return Conversation(
      id: id ?? this.id,
      participant1Id: participant1Id ?? this.participant1Id,
      participant2Id: participant2Id ?? this.participant2Id,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastMessageText: lastMessageText ?? this.lastMessageText,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
      otherParticipantId: otherParticipantId ?? this.otherParticipantId,
      otherParticipantName: otherParticipantName ?? this.otherParticipantName,
      otherParticipantEmail: otherParticipantEmail ?? this.otherParticipantEmail,
      otherParticipantAvatar: otherParticipantAvatar ?? this.otherParticipantAvatar,
      otherParticipantStatus: otherParticipantStatus ?? this.otherParticipantStatus,
      conversationName: conversationName ?? this.conversationName,
      conversationType: conversationType ?? this.conversationType,
      isReadonly: isReadonly ?? this.isReadonly,
    );
  }

  /// Get the other participant's ID given current user ID (null for notice chats)
  int? getOtherParticipantId(int currentUserId) {
    if (participant2Id == null) return null;
    return currentUserId == participant1Id ? participant2Id : participant1Id;
  }
}
