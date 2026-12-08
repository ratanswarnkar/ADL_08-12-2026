import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:grandMastii/core/database/database_manager.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/conversation.dart';
import 'package:grandMastii/features/chat/models/message_type.dart';
import 'package:grandMastii/features/chat/models/message_delivery_state.dart';

/// Local data source for chat messages and conversations
/// Uses SQLite for offline support and fast local access
class ChatLocalDataSource {
  final DatabaseManager _dbManager = DatabaseManager();

  /// Get database instance
  Future<Database> get _db => _dbManager.database;

  /// Save a message to local database
  Future<void> saveMessage(ChatMessage message) async {
    final db = await _db;

    // Check if sequence_number column exists
    final tableInfo = await db.rawQuery("PRAGMA table_info(messages)");
    final hasSequenceColumn = tableInfo.any(
      (column) => column['name'] == 'sequence_number',
    );

    final data = {
      'id': message.id,
      'conversation_id': message.conversationId,
      'sender_id': message.senderId,
      'recipient_id': message.recipientId,
      'type': message.type.value,
      'content': message.content,
      'delivery_state': message.deliveryState.value,
      'timestamp': message.timestamp.toIso8601String(),
      'delivered_at': message.deliveredAt?.toIso8601String(),
      'read_at': message.readAt?.toIso8601String(),
      'is_read': message.isRead ? 1 : 0,
      'reaction_count': message.reactionCount,
      'sender_avatar_url': message.senderAvatarUrl,
      'sender_name': message.senderName,
      'media_url': message.mediaUrl,
      'thumbnail_url': message.thumbnailUrl,
      'file_name': message.fileName,
      'file_size': message.fileSize,
      'mime_type': message.mimeType,
      'reply_to_message_id': message.replyToMessageId,
      'metadata': message.metadata != null ? message.metadata.toString() : null,
      'retry_count': message.retryCount ?? 0,
      'error_message': message.errorMessage,
      'sequence_number': message.sequenceNumber,
    };

    // Only include sequence_number if the column exists
    // if (hasSequenceColumn) {
    //   data['sequence_number'] = message.sequenceNumber;
    // }

    await db.insert(
      'messages',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get messages for a conversation
  Future<List<ChatMessage>> getMessages(
    String conversationId, {
    int limit = 50,
    String? beforeMessageId,
  }) async {
    final db = await _db;

    // Check if sequence_number column exists
    final tableInfo = await db.rawQuery("PRAGMA table_info(messages)");
    final hasSequenceColumn = tableInfo.any(
      (column) => column['name'] == 'sequence_number',
    );
    print(
      '[ChatLocalDataSource] sequence_number column exists: $hasSequenceColumn',
    );

    String query = '''
      SELECT * FROM messages
      WHERE conversation_id = ?
    ''';

    List<dynamic> params = [conversationId];

    if (beforeMessageId != null) {
      query += ' AND id < ?';
      params.add(beforeMessageId);
    }

    // Use sequence_number for ordering if available, otherwise use timestamp
    if (hasSequenceColumn) {
      query +=
          ' ORDER BY CASE WHEN sequence_number IS NOT NULL THEN sequence_number ELSE -999999 END DESC, timestamp DESC LIMIT ?';
    } else {
      query += ' ORDER BY timestamp DESC LIMIT ?';
    }
    params.add(limit);

    final List<Map<String, dynamic>> maps = await db.rawQuery(query, params);

    return maps.map((map) => _messageFromMap(map)).toList().reversed.toList();
  }

  /// Update message delivery state
  Future<void> updateMessageDeliveryState(
    String messageId,
    String state, {
    DateTime? deliveredAt,
    DateTime? readAt,
  }) async {
    final db = await _db;

    final Map<String, dynamic> updates = {'delivery_state': state};

    if (deliveredAt != null) {
      updates['delivered_at'] = deliveredAt.toIso8601String();
    }

    if (readAt != null) {
      updates['read_at'] = readAt.toIso8601String();
      updates['is_read'] = 1;
    }

    await db.update(
      'messages',
      updates,
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(
    String conversationId,
    List<String> messageIds,
  ) async {
    if (messageIds.isEmpty) return;

    final db = await _db;
    final placeholders = messageIds.map((_) => '?').join(',');

    await db.rawUpdate(
      '''
      UPDATE messages 
      SET delivery_state = 'read', 
          read_at = ?,
          is_read = 1
      WHERE id IN ($placeholders) AND conversation_id = ?
      ''',
      [DateTime.now().toIso8601String(), ...messageIds, conversationId],
    );
  }

  /// Save conversation
  Future<void> saveConversation(Conversation conversation) async {
    final db = await _db;

    // Build metadata including other_participant data
    Map<String, dynamic> metadata = Map<String, dynamic>.from(
      conversation.metadata ?? {},
    );
    if (conversation.otherParticipantId != null) {
      metadata['other_participant'] = {
        'id': conversation.otherParticipantId,
        'name': conversation.otherParticipantName,
        'email': conversation.otherParticipantEmail,
        'avatar': conversation.otherParticipantAvatar,
        'status': conversation.otherParticipantStatus,
      };
    }

    // Store conversation_type, conversation_name, is_readonly in metadata for notice chats
    if (conversation.conversationType != null ||
        conversation.conversationName != null ||
        conversation.isReadonly) {
      metadata['conversation_type'] = conversation.conversationType;
      metadata['conversation_name'] = conversation.conversationName;
      metadata['is_readonly'] = conversation.isReadonly ? 1 : 0;
    }

    await db.insert('conversations', {
      'id': conversation.id,
      'participant1_id': conversation.participant1Id,
      'participant2_id': conversation.participant2Id ?? 0,
      'last_message_id': conversation.lastMessageId,
      'last_message_text': conversation.lastMessageText,
      'last_message_at': conversation.lastMessageAt?.toIso8601String(),
      'unread_count': conversation.unreadCount,
      'is_archived': conversation.isArchived ? 1 : 0,
      'created_at': conversation.createdAt.toIso8601String(),
      'updated_at': conversation.updatedAt.toIso8601String(),
      'metadata': metadata.isNotEmpty ? jsonEncode(metadata) : null,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Get all conversations
  Future<List<Conversation>> getConversations() async {
    final db = await _db;
    final List<Map<String, dynamic>> maps = await db.query(
      'conversations',
      orderBy: 'last_message_at DESC',
    );

    return maps.map((map) => _conversationFromMap(map)).toList();
  }

  /// Get conversation by ID
  Future<Conversation?> getConversation(String conversationId) async {
    final db = await _db;
    final List<Map<String, dynamic>> maps = await db.query(
      'conversations',
      where: 'id = ?',
      whereArgs: [conversationId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return _conversationFromMap(maps.first);
  }

  /// Update conversation metadata
  Future<void> updateConversationMetadata(
    String conversationId,
    Map<String, dynamic> updates,
  ) async {
    final db = await _db;

    final Map<String, dynamic> dbUpdates = {};
    if (updates['last_message_id'] != null) {
      dbUpdates['last_message_id'] = updates['last_message_id'];
    }
    if (updates['last_message_text'] != null) {
      dbUpdates['last_message_text'] = updates['last_message_text'];
    }
    if (updates['last_message_at'] != null) {
      dbUpdates['last_message_at'] = (updates['last_message_at'] as DateTime)
          .toIso8601String();
    }
    if (updates['unread_count'] != null) {
      dbUpdates['unread_count'] = updates['unread_count'];
    }

    dbUpdates['updated_at'] = DateTime.now().toIso8601String();

    await db.update(
      'conversations',
      dbUpdates,
      where: 'id = ?',
      whereArgs: [conversationId],
    );
  }

  /// Get unread count for conversation
  Future<int> getUnreadCount(String conversationId, int userId) async {
    final db = await _db;
    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as count FROM messages 
      WHERE conversation_id = ? 
      AND recipient_id = ? 
      AND delivery_state != 'read'
      ''',
      [conversationId, userId],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Delete conversation
  Future<void> deleteConversation(String conversationId) async {
    final db = await _db;
    await db.delete(
      'conversations',
      where: 'id = ?',
      whereArgs: [conversationId],
    );
  }

  /// Delete a specific message by ID
  Future<void> deleteMessage(String messageId) async {
    final db = await _db;
    await db.delete('messages', where: 'id = ?', whereArgs: [messageId]);
  }

  /// Delete all messages for conversation
  Future<void> deleteMessages(String conversationId) async {
    final db = await _db;
    await db.delete(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
    );
  }

  /// Helper: Convert map to ChatMessage
  ChatMessage _messageFromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      conversationId: map['conversation_id'] as String,
      senderId: map['sender_id'] as int,
      recipientId: map['recipient_id'] as int,
      type: MessageTypeExtension.fromString(map['type'] as String? ?? 'text'),
      content: map['content'] as String,
      deliveryState: MessageDeliveryStateExtension.fromString(
        map['delivery_state'] as String? ?? 'sending',
      ),
      timestamp: DateTime.parse(map['timestamp'] as String).toUtc(),
      deliveredAt: map['delivered_at'] != null
          ? DateTime.parse(map['delivered_at'] as String).toUtc()
          : null,
      readAt: map['read_at'] != null
          ? DateTime.parse(map['read_at'] as String).toUtc()
          : null,
      isRead: (map['is_read'] as int? ?? 0) == 1,
      reactionCount: map['reaction_count'] as int? ?? 0,
      senderAvatarUrl: map['sender_avatar_url'] as String?,
      senderName: map['sender_name'] as String?,
      mediaUrl: map['media_url'] as String?,
      thumbnailUrl: map['thumbnail_url'] as String?,
      fileName: map['file_name'] as String?,
      fileSize: map['file_size'] as int?,
      mimeType: map['mime_type'] as String?,
      replyToMessageId: map['reply_to_message_id'] as String?,
      metadata: map['metadata'] != null
          ? _parseMetadata(map['metadata'])
          : null,
      retryCount: map['retry_count'] as int? ?? 0,
      errorMessage: map['error_message'] as String?,
      sequenceNumber: map['sequence_number'] as int?,
    );
  }

  /// Helper: Convert map to Conversation
  Conversation _conversationFromMap(Map<String, dynamic> map) {
    // Parse metadata to extract other_participant and notice chat fields
    Map<String, dynamic>? metadata;
    Map<String, dynamic>? otherParticipant;
    String? conversationName;
    String? conversationType;
    bool isReadonly = false;

    if (map['metadata'] != null) {
      try {
        final metadataStr = map['metadata'] as String;
        if (metadataStr.isNotEmpty) {
          metadata = jsonDecode(metadataStr) as Map<String, dynamic>;

          // Extract other_participant data with type checking (same as Conversation.fromJson)
          if (metadata['other_participant'] != null) {
            otherParticipant =
                metadata['other_participant'] is Map<String, dynamic>
                ? metadata['other_participant'] as Map<String, dynamic>
                : null;
          }
          conversationName = metadata['conversation_name'] as String?;
          conversationType = metadata['conversation_type'] as String?;
          isReadonly =
              (metadata['is_readonly'] as int? ?? 0) == 1 ||
              conversationType == 'global_notice';
        }
      } catch (e) {
        // Ignore parsing errors, metadata will be null
      }
    }

    // participant2_id: 0 means null for notice chats (we store 0 when saving)
    final p2Raw = map['participant2_id'];
    final p2Int = p2Raw != null ? (p2Raw as num).toInt() : 0;
    final participant2Id = p2Int == 0 ? null : p2Int;

    return Conversation(
      id: map['id'] as String,
      participant1Id: map['participant1_id'] as int,
      participant2Id: participant2Id,
      lastMessageId: map['last_message_id'] as String?,
      lastMessageText: map['last_message_text'] as String?,
      lastMessageAt: map['last_message_at'] != null
          ? DateTime.parse(map['last_message_at'] as String).toUtc()
          : null,
      unreadCount: map['unread_count'] as int? ?? 0,
      isArchived: (map['is_archived'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at'] as String).toUtc(),
      metadata: metadata,
      otherParticipantId: otherParticipant?['id'] as int?,
      otherParticipantName: otherParticipant?['name'] as String?,
      otherParticipantEmail: otherParticipant?['email'] as String?,
      otherParticipantAvatar: otherParticipant?['avatar'] as String?,
      otherParticipantStatus: _parseInt(otherParticipant?['status']),

      conversationName: conversationName,
      conversationType: conversationType,
      isReadonly: isReadonly,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  /// Helper: Parse metadata from database (stored as string)
  Map<String, dynamic>? _parseMetadata(dynamic metadataValue) {
    if (metadataValue == null) return null;

    try {
      if (metadataValue is String && metadataValue.isNotEmpty) {
        // Parse JSON string
        return jsonDecode(metadataValue) as Map<String, dynamic>;
      } else if (metadataValue is Map<String, dynamic>) {
        // Already a map
        return Map<String, dynamic>.from(metadataValue);
      }
    } catch (e) {
      // Ignore parsing errors
    }
    return null;
  }
}
