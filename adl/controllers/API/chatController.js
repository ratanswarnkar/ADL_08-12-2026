// controllers/chatController.js
import { ChatModel } from "../../models/messageModel.js";
import cache from "../../services/cache.js";

export const chatController = {
  // JOIN CONVERSATION (ENHANCED - Redis-free)
  async joinConversation(socket, data) {
    const { conversationId, userId } = data;

    if (!conversationId || !userId) {
      throw new Error("conversationId and userId are required");
    }
     const isAuthorized = await ChatModel.isUserInConversation(conversationId, userId);
    if (!isAuthorized) {
      throw new Error("User not authorized to join this conversation");
    }
    if (conversationId && typeof conversationId === 'string') {
      const parts = conversationId.split('_');
      if (parts.length >= 3 && parts[0] === 'conv') {
        const participant1 = parseInt(parts[1]);
        const participant2 = parseInt(parts[2]);
        if (participant1 && participant2) {
          await ChatModel.createConversationIfNotExists(conversationId, participant1, participant2);
        }
      }
    }

    // Join socket room
    socket.join(conversationId);
    console.log(`🏠 User ${userId} joined socket room: ${conversationId}`);

    // Store user's active conversations in cache (in-memory or Redis)
    await cache.sadd(`user:${userId}:conversations`, conversationId);

    // Store presence in cache (5 minute TTL)
    await cache.set(`user:${userId}:presence`, {
      status: "online",
      timestamp: new Date().toISOString()
    }, 300);

    console.log(`✅ User ${userId} joined conversation ${conversationId}`);

    // Send previous messages
    try {
      const messages = await ChatModel.getMessages(conversationId, { limit: 50 });
      socket.emit(`previous_messages_${conversationId}`, {
        success: true,
        messages: messages,
        conversationId: conversationId
      });
    } catch (err) {
      console.error("❌ Fetch previous messages error:", err);
      socket.emit(`previous_messages_${conversationId}`, {
        success: false,
        error: err.message
      });
    }

    // Send conversation metadata
    try {
      const conversation = await ChatModel.getConversation(conversationId);

      // Get unread count from database (cache it for faster access)
      const unreadCount = await ChatModel.getUnreadCount(conversationId, userId);

      // Cache unread count for 1 minute
      await cache.set(`conversation:${conversationId}:unread:${userId}`, unreadCount, 60);

      socket.emit(`conversation_metadata_${conversationId}`, {
        success: true,
        data: {
          ...conversation,
          unreadCount: unreadCount
        }
      });
    } catch (err) {
      console.error("❌ Fetch conversation metadata error:", err);
    }

    // Notify other participants about user joining
    socket.to(conversationId).emit(`user_joined_${conversationId}`, {
      userId: userId,
      timestamp: new Date().toISOString()
    });

    return {
      conversationId: conversationId,
      joined: true,
      timestamp: new Date().toISOString()
    };
  },

  // LEAVE CONVERSATION
  async leaveConversation(socket, data) {
    const { conversationId, userId } = data;

    if (!conversationId || !userId) return;

    socket.leave(conversationId);
    await cache.srem(`user:${userId}:conversations`, conversationId);

    console.log(`👋 User ${userId} left conversation ${conversationId}`);

    // Notify other participants
    socket.to(conversationId).emit(`user_left_${conversationId}`, {
      userId: userId,
      timestamp: new Date().toISOString()
    });

    return {
      conversationId: conversationId,
      left: true,
      timestamp: new Date().toISOString()
    };
  },

  // SEND MESSAGE (ENHANCED - Redis-free)
  async sendMessage(io, socket, data) {
    try {
      console.log(`📥 Received socket event: send_message`);
      console.log(`📥 Event data:`, JSON.stringify(data, null, 2));

      const {
        conversationId,
        sender_id,
        receiver_id,
        message,
        media,
        message_type,
        replyToMessageId = null,
        metadata = null,
        messageId = null // Client-generated ID for deduplication
      } = data;

      if (!conversationId || !sender_id) {
        throw new Error("conversationId and sender_id are required");
      }

      // Ensure sender is joined to the conversation room
      if (!socket.rooms.has(conversationId)) {
        console.log(`🔗 Sender ${sender_id} not in room ${conversationId}, joining...`);
        socket.join(conversationId);
        await cache.sadd(`user:${sender_id}:conversations`, conversationId);
        console.log(`✅ Sender ${sender_id} successfully joined room ${conversationId}`);
      } else {
        console.log(`👍 Sender ${sender_id} already in room ${conversationId}`);
      }

      // Verify user is part of conversation
      const isAuthorized = await ChatModel.isUserInConversation(conversationId, sender_id);
      if (!isAuthorized) {
        throw new Error("User not authorized to send message in this conversation");
      }

      // Create conversation record if it doesn't exist
      let actualReceiverId = receiver_id;

      // If receiver_id is 0 or invalid, try to extract from conversation ID
      if (!receiver_id || receiver_id === 0) {
        if (conversationId && typeof conversationId === 'string') {
          const parts = conversationId.split('_');
          if (parts.length >= 3 && parts[0] === 'conv') {
            const participant1 = parseInt(parts[1]);
            const participant2 = parseInt(parts[2]);
            actualReceiverId = (participant1 === sender_id) ? participant2 : participant1;
            console.log(`🔄 Extracted receiver_id ${actualReceiverId} from conversation ID ${conversationId}`);
          }
        }
      }

      if (actualReceiverId && actualReceiverId !== 0) {
        await ChatModel.createConversationIfNotExists(conversationId, sender_id, actualReceiverId);
      }

      // Check for duplicate message (using client messageId)
      if (messageId) {
        const existingMessage = await cache.get(`message:${messageId}`);
        if (existingMessage) {
           return existingMessage;
        }
      }

      // Insert message
      const insertedMessage = await ChatModel.insertMessage({
        sender_id,
        receiver_id: actualReceiverId || receiver_id,
        message: message || "",
        media: media || null,
        conversationId,
        message_type,
        replyToMessageId,
        metadata
      });
      // Store message ID for deduplication (24 hour TTL)
      if (messageId) {
        await cache.set(`message:${insertedMessage.id}`, insertedMessage, 86400);
      }

      // Increment unread count in cache FIRST (fallback to DB if cache miss)
      const finalReceiverId = actualReceiverId || receiver_id;
      const cacheKey = `conversation:${conversationId}:unread:${finalReceiverId}`;
      let currentUnreadCount;

      const cachedUnread = await cache.get(cacheKey);
      if (cachedUnread !== null) {
        await cache.incr(cacheKey);
        currentUnreadCount = cachedUnread + 1;
      } else {
        // Cache miss - get from DB and cache it
        const unreadCount = await ChatModel.getUnreadCount(conversationId, finalReceiverId);
        currentUnreadCount = unreadCount + 1;
        await cache.set(cacheKey, currentUnreadCount, 60);
      }

      // Update conversation metadata (only update_at since we don't store last_message in conversations table)
      await ChatModel.updateConversationMetadata(conversationId, {
        last_message_id: insertedMessage.id,
        last_message_text: message || (media ? "[Media]" : ""),
        last_message_at: insertedMessage.created_at
      });

      // Emit conversation update to both participants
      // Get conversation with participant details for proper formatting
      const conversationWithUsers = await ChatModel.getConversationWithUsers(conversationId);

      if (conversationWithUsers) {
        // Format for each participant (different unread counts and other participant details)
        const formatConversationForUser = (conversationData, currentUserId) => {
          const isCurrentUserParticipant1 = conversationData.participant1_id == currentUserId;
          const otherParticipant = isCurrentUserParticipant1 ? {
            id: conversationData.participant2_user_id,
            name: conversationData.participant2_name,
            email: conversationData.participant2_email,
            avatar: conversationData.participant2_avatar,
            status: conversationData.participant2_status
          } : {
            id: conversationData.participant1_user_id,
            name: conversationData.participant1_name,
            email: conversationData.participant1_email,
            avatar: conversationData.participant1_avatar,
            status: conversationData.participant1_status
          };

          // Use current unread count for receiver, 0 for sender (since they sent the message)
          const unreadCount = (currentUserId === finalReceiverId) ? currentUnreadCount : 0;

          return {
            id: conversationData.id,
            participant1_id: conversationData.participant1_id,
            participant2_id: conversationData.participant2_id,
            last_message: message || (media ? "[Media]" : ""), // Use the actual message we just sent
            last_message_at: insertedMessage.created_at, // Use the actual timestamp
            unread_count: unreadCount,
            is_archived: conversationData.is_archived || false,
            created_at: conversationData.created_at,
            updated_at: conversationData.updated_at,
            other_participant: otherParticipant
          };
        };

        // Emit to sender's conversation room
        const senderConversation = formatConversationForUser(conversationWithUsers, sender_id);
        io.to(`conversations_${sender_id}`).emit('conversation_updated', {
          success: true,
          conversation: senderConversation,
          trigger: 'new_message'
        });

        // Emit to receiver's conversation room
        const receiverConversation = formatConversationForUser(conversationWithUsers, finalReceiverId);
        io.to(`conversations_${finalReceiverId}`).emit('conversation_updated', {
          success: true,
          conversation: receiverConversation,
          trigger: 'new_message'
        });

        console.log(`📡 Emitted conversation update with user details to users: ${sender_id} and ${finalReceiverId}`);
      }

      // Prepare message payload
      const messagePayload = {
        id: insertedMessage.id,
        conversation_id: conversationId,
        sender_id: sender_id,
        receiver_id: finalReceiverId,
        message: message,
        media: media,
        message_type: message_type,
        reply_to_message_id: replyToMessageId,
        delivery_state: 'sent',
        created_at: insertedMessage.created_at,
        metadata: metadata
      };
 
      // Get all sockets in the room for debugging
      const roomSockets = io.sockets.adapter.rooms.get(conversationId);
      const participantCount = roomSockets ? roomSockets.size : 0;
 
      if (participantCount === 0) {
        console.warn(`⚠️ WARNING: No participants in room ${conversationId}! Message will not be received by anyone.`);
        console.warn(`💡 SUGGESTION: Ensure client calls join_conversation before send_message`);
      } else {
        // List all socket IDs in the room
        console.log(`🔍 Sockets in room ${conversationId}:`, Array.from(roomSockets));
      }

      // Log the exact payload being sent
      const emitPayload = {
        success: true,
        msg:"receive message successfully",
        message: {
          id: messagePayload.id,
          conversation_id: messagePayload.conversation_id,
          sender_id: messagePayload.sender_id,
          receiver_id: messagePayload.receiver_id,
          message: messagePayload.message,
          media: messagePayload.media,
          message_type: messagePayload.message_type,
          delivery_state: messagePayload.delivery_state,
          created_at: messagePayload.created_at
        }
      };
      console.log(emitPayload);

       const emitResult = io.to(conversationId).emit(`receive_message_${conversationId}`, emitPayload);
   
      const senderSockets = [];
      io.sockets.sockets.forEach((socket) => {
        if (socket.userId == sender_id) {
          senderSockets.push(socket.id);
         }
      });
 
      // Check if receiver is online (from cache)
      const receiverPresence = await cache.get(`user:${finalReceiverId}:presence`);
      const isReceiverOnline = receiverPresence && receiverPresence.status === "online";
 
      if (isReceiverOnline) {
         setTimeout(async () => {
          await ChatModel.updateMessageDeliveryState(insertedMessage.id, 'delivered', new Date());

          // Notify sender about delivery
          io.to(conversationId).emit(`message_delivered_${conversationId}`, {
            message_id: insertedMessage.id,
            delivered_at: new Date().toISOString()
          });
        }, 100);
      } else {
       }

      // Clear typing indicator
      socket.to(conversationId).emit(`stop_typing_${conversationId}`, {
        userId: sender_id
      });
 
      return messagePayload;
    } catch (err) {
      console.error("❌ Error in send_message:", err);
      throw err;
    }
  },

  // MESSAGE DELIVERY ACKNOWLEDGMENT
  async messageDelivered(io, socket, data) {
    const { conversationId, messageId, userId } = data;

    if (!conversationId || !messageId || !userId) {
      throw new Error("conversationId, messageId, and userId are required");
    }

    // Update message state
    await ChatModel.updateMessageDeliveryState(messageId, 'delivered', new Date());

    // Notify sender
    socket.to(conversationId).emit(`message_delivered_${conversationId}`, {
      message_id: messageId,
      delivered_at: new Date().toISOString()
    });

    return {
      message_id: messageId,
      delivered: true
    };
  },

  // MARK MESSAGES AS READ
  async markMessagesRead(io, socket, data) {
    const { conversationId, messageIds, userId } = data;

    if (!conversationId || !messageIds || !Array.isArray(messageIds) || !userId) {
      throw new Error("conversationId, messageIds array, and userId are required");
    }

    // Mark messages as read in database
    await ChatModel.markMessagesAsRead(conversationId, userId, messageIds);

    // Reset unread count in cache
    const cacheKey = `conversation:${conversationId}:unread:${userId}`;
    await cache.set(cacheKey, 0, 60);

    // Update conversation metadata
    await ChatModel.updateConversationMetadata(conversationId, {
      last_message_at: new Date()
    });

    // Get conversation with user details for proper formatting
    const conversationWithUsers = await ChatModel.getConversationWithUsers(conversationId);
    if (conversationWithUsers) {
      // Format conversation for the user who marked messages as read
      const isCurrentUserParticipant1 = conversationWithUsers.participant1_id == userId;
      const otherParticipant = isCurrentUserParticipant1 ? {
        id: conversationWithUsers.participant2_user_id,
        name: conversationWithUsers.participant2_name,
        email: conversationWithUsers.participant2_email,
        avatar: conversationWithUsers.participant2_avatar,
        status: conversationWithUsers.participant2_status
      } : {
        id: conversationWithUsers.participant1_user_id,
        name: conversationWithUsers.participant1_name,
        email: conversationWithUsers.participant1_email,
        avatar: conversationWithUsers.participant1_avatar,
        status: conversationWithUsers.participant1_status
      };

      const conversationUpdate = {
        id: conversationWithUsers.id,
        participant1_id: conversationWithUsers.participant1_id,
        participant2_id: conversationWithUsers.participant2_id,
        last_message: conversationWithUsers.last_message,
        last_message_at: conversationWithUsers.last_message_at,
        unread_count: 0, // Messages marked as read, so unread count is 0 for this user
        is_archived: conversationWithUsers.is_archived || false,
        created_at: conversationWithUsers.created_at,
        updated_at: conversationWithUsers.updated_at,
        other_participant: otherParticipant
      };

      // Emit to the user who marked messages as read
      io.to(`conversations_${userId}`).emit('conversation_updated', {
        success: true,
        conversation: conversationUpdate,
        trigger: 'messages_read'
      });

      console.log(`📡 Emitted conversation update with user details for read messages to user: ${userId}`);
    }

    // Notify sender about read receipts
    socket.to(conversationId).emit(`messages_read_${conversationId}`, {
      message_ids: messageIds,
      read_by: userId,
      read_at: new Date().toISOString()
    });

    console.log(`✅ Messages marked as read: ${messageIds.length} messages by user ${userId}`);

    return {
      message_ids: messageIds,
      read: true
    };
  },

  // TYPING INDICATOR
  typing(io, socket, data) {
    const { conversationId, userId } = data || {};

    if (!conversationId || !userId) {
      return { error: "conversationId and userId are required" };
    }

    // Send to everyone else in the room
    socket.to(conversationId).emit(`typing_${conversationId}`, {
      userId: userId,
      timestamp: new Date().toISOString()
    });

    // Auto-stop typing after 3 seconds
    setTimeout(() => {
      socket.to(conversationId).emit(`stop_typing_${conversationId}`, {
        userId: userId
      });
    }, 3000);

    return {
      typing: true,
      userId: userId
    };
  },

  // STOP TYPING
  stopTyping(io, socket, data) {
    const { conversationId, userId } = data || {};

    if (!conversationId || !userId) {
      return { error: "conversationId and userId are required" };
    }

    socket.to(conversationId).emit(`stop_typing_${conversationId}`, {
      userId: userId,
      timestamp: new Date().toISOString()
    });

    return {
      typing: false,
      userId: userId
    };
  },

  // UPDATE PRESENCE
  async updatePresence(io, socket, data) {
    const { userId, status = "online" } = data;

    if (!userId) {
      throw new Error("userId is required");
    }

    // Update cache presence
    await cache.set(`user:${userId}:presence`, {
      status: status,
      timestamp: new Date().toISOString()
    }, 300);

    if (status === "offline") {
      // Store last seen timestamp
      await cache.set(`user:${userId}:last_seen`, new Date().toISOString(), 86400); // 24 hours
    }

    // Get user's active conversations
    const conversations = await cache.smembers(`user:${userId}:conversations`);

    // Notify all conversations
    conversations.forEach(conversationId => {
      socket.to(conversationId).emit(`presence_update_${conversationId}`, {
        userId: userId,
        status: status,
        last_seen: status === "offline" ? new Date().toISOString() : null,
        timestamp: new Date().toISOString()
      });
    });

    return {
      userId: userId,
      status: status,
      updated: true
    };
  },

  // GET CONVERSATION METADATA
  async getConversationMetadata(socket, data) {
    const { conversationId, userId } = data;

    if (!conversationId || !userId) {
      throw new Error("conversationId and userId are required");
    }

    const conversation = await ChatModel.getConversation(conversationId);

    // Try cache first, fallback to database
    const cacheKey = `conversation:${conversationId}:unread:${userId}`;
    let unreadCount = await cache.get(cacheKey);

    if (unreadCount === null) {
      unreadCount = await ChatModel.getUnreadCount(conversationId, userId);
      await cache.set(cacheKey, unreadCount, 60); // Cache for 1 minute
    }

    const messageCount = await ChatModel.getMessageCount(conversationId);

    return {
      ...conversation,
      unreadCount: unreadCount,
      messageCount: messageCount
    };
  },
  async handleDisconnect(io, socket) {
    try {
      // Get user ID from socket (you'll need to store this on connection)
      const userId = socket.userId; // Assuming you set this during auth

      if (!userId) return;

      // Update presence to offline
      await cache.set(`user:${userId}:presence`, {
        status: "offline",
        timestamp: new Date().toISOString()
      }, 300);

      await cache.set(`user:${userId}:last_seen`, new Date().toISOString(), 86400);

      // Get user's conversations
      const conversations = await cache.smembers(`user:${userId}:conversations`);

      // Notify all conversations
      conversations.forEach(conversationId => {
        socket.to(conversationId).emit(`presence_update_${conversationId}`, {
          userId: userId,
          status: "offline",
          last_seen: new Date().toISOString(),
          timestamp: new Date().toISOString()
        });
      });

      // Clean up cache
      await cache.del(`user:${userId}:conversations`);

      console.log(`👋 User ${userId} disconnected`);
    } catch (err) {
      console.error("❌ Error handling disconnect:", err);
    }
  },
  async getConversations(req, res) {
    try {
      const { userId } = req.params;

      if (!userId) {
        return res.status(400).json({ error: "userId is required" });
      }

      // Get conversations from database
      const conversations = await ChatModel.getUserConversations(parseInt(userId));

      // Format response - same structure as socket events
      const formattedConversations = conversations.map(conv => {
        console.log(`🔍 Processing conversation ${conv.id}: other_user_id=${conv.other_user_id}, name=${conv.other_user_name}`);

        const conversation = {
              id: conv.id,
              conversation_name: conv.conversation_type === 'global_notice'
                ? conv.conversation_name
                : conv.other_user_name,
              participant1_id: conv.participant1_id,
              participant2_id: conv.participant2_id,
              last_message: conv.last_message,
              last_message_at: conv.last_message_at,
              unread_count: conv.participant1_id == userId ?
                (conv.unread_count_participant1 || 0) :
                (conv.unread_count_participant2 || 0),
              is_archived: conv.is_archived || false,
              conversation_type: conv.conversation_type,
              is_readonly: conv.is_readonly,
              created_at: conv.created_at,
              updated_at: conv.updated_at,
            };

        // Include other participant details if available
        if (conv.other_user_id) {
          conversation.other_participant = {
            id: conv.other_user_id,
            name: conv.other_user_name || 'Unknown User',
            email: conv.other_user_email,
            avatar: conv.other_user_avatar,
            status: conv.other_user_status || 'offline'
          };
        } else {
          conversation.other_participant = null;
        }

        return conversation;
      });

      res.json({
        success: true,
        conversations: formattedConversations
      });

    } catch (error) {
      console.error("❌ Error getting conversations:", error);
      res.status(500).json({ error: "Failed to get conversations" });
    }
  },
  async getConversationByChatId(io, socket, data) {
    try {
      const { chatId, userId } = data;

      if (!userId) {
        return socket.emit("get_conversation:error", {
          success: false,
          error: "userId is required"
        });
      }

      if (!chatId) {
        return socket.emit("get_conversation:error", {
          success: false,
          error: "chatId is required"
        });
      }

      // 🔹 Get single conversation
      const conv = await ChatModel.getUserConversationByChatId(
        chatId,
        parseInt(userId)
      );

      if (!conv) {
        return socket.emit("get_conversation:error", {
          success: false,
          message: "Conversation not found"
        });
      }

      // 🔹 Format response (same as REST API)
      const conversation = {
        id: conv.id,
        participant1_id: conv.participant1_id,
        participant2_id: conv.participant2_id,
        last_message: conv.last_message,
        last_message_at: conv.last_message_at,
        unread_count:
          conv.participant1_id == userId
            ? (conv.unread_count_participant1 || 0)
            : (conv.unread_count_participant2 || 0),
        is_archived: conv.is_archived || false,
        created_at: conv.created_at,
        updated_at: conv.updated_at,
        other_participant: conv.other_user_id
          ? {
              id: conv.other_user_id,
              name: conv.other_user_name || "Unknown User",
              email: conv.other_user_email,
              avatar: conv.other_user_avatar,
              status: conv.other_user_status || "offline"
            }
          : null
      };

      // ✅ Emit success response
      socket.emit("get_conversation:success", {
        success: true,
        conversation
      });

    } catch (error) {
      console.error("❌ Socket get conversation error:", error);

      socket.emit("get_conversation:error", {
        success: false,
        error: "Failed to get conversation"
      });
    }
  },
  
  async getConversationsChats(req, res) {
    try {
      const { conversationId, status , last_message_at} = req.params;

      if (!conversationId) {
        return res.status(400).json({ error: "chatid is required" });
      }
       const conversations = await ChatModel.getConversationWithUserschats(conversationId,status , last_message_at);
 
      

      res.json({
        success: true,
        conversations: conversations
      });

    } catch (error) {
      console.error("❌ Error getting conversations:", error);
      res.status(500).json({ error: "Failed to get conversations" });
    }
  },
  
  async getChatMessages(req, res) {
    try {
      const { conversationId } = req.params;
      const {
        before_sequence,
        after_sequence,
        limit = 50
      } = req.query;

      // ---------- Validation ----------
      if (!conversationId) {
        return res.status(400).json({
          success: false,
          error: "Conversation ID is required"
        });
      }

      const parsedLimit = parseInt(limit);
      if (isNaN(parsedLimit) || parsedLimit < 1 || parsedLimit > 1000) {
        return res.status(400).json({
          success: false,
          error: "Limit must be between 1 and 1000"
        });
      }

      if (before_sequence && isNaN(parseInt(before_sequence))) {
        return res.status(400).json({
          success: false,
          error: "before_sequence must be a valid number"
        });
      }

      if (after_sequence && isNaN(parseInt(after_sequence))) {
        return res.status(400).json({
          success: false,
          error: "after_sequence must be a valid number"
        });
      }

      if (before_sequence && after_sequence) {
        return res.status(400).json({
          success: false,
          error: "Cannot use both before_sequence and after_sequence"
        });
      }

      // ---------- Build Options ----------
      const options = { limit: parsedLimit };

      if (before_sequence) {
        options.beforeSequence = parseInt(before_sequence);
      }

      if (after_sequence) {
        options.afterSequence = parseInt(after_sequence);
      }

      // ---------- Fetch ----------
      const result = await ChatModel.getConversationMessages(conversationId, options);

      return res.status(200).json(result);

    } catch (error) {
      console.error("ChatController.getMessages:", error);
      return res.status(500).json({
        success: false,
        error: "Failed to fetch messages",
        message: error.message
      });
    }
  },
  async checkNewMessages(req, res) {
    try {
      const { conversationId } = req.params;
      const { last_known_sequence } = req.query;

      if (!conversationId || !last_known_sequence) {
        return res.status(400).json({
          success: false,
          error: "conversationId and last_known_sequence are required"
        });
      }

      const lastSeq = parseInt(last_known_sequence);
      if (isNaN(lastSeq)) {
        return res.status(400).json({
          success: false,
          error: "last_known_sequence must be a number"
        });
      }

      const maxSeq = await ChatModel.getMaxSequenceNumber(conversationId);

      const hasNewMessages = maxSeq > lastSeq;
      const newMessageCount = hasNewMessages ? (maxSeq - lastSeq) : 0;

      return res.status(200).json({
        success: true,
        hasNewMessages,
        newMessageCount,
        currentMaxSequence: maxSeq,
        lastKnownSequence: lastSeq
      });

    } catch (error) {
      console.error("ChatController.checkNewMessages:", error);
      return res.status(500).json({
        success: false,
        error: "Failed to check for new messages"
      });
    }
  }
 
};
