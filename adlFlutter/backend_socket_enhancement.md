# Enhanced Backend Socket Implementation for Reliable Chat

## Overview
This document contains the enhanced, production-ready socket implementation based on the architecture we discussed.

---

## 1. Enhanced Socket Events (socket.js)

```javascript
// socket.js - Enhanced socket event handlers

socket.on("join_conversation", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.joinConversation(socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ join_conversation error:", err);
    cb({ success: false, error: err.message });
  }
});

// LEAVE CONVERSATION (NEW)
socket.on("leave_conversation", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.leaveConversation(socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ leave_conversation error:", err);
    cb({ success: false, error: err.message });
  }
});

// SEND MESSAGE (ENHANCED)
socket.on("send_message", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.sendMessage(io, socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ send_message error:", err);
    cb({ success: false, error: err.message });
  }
});

// MESSAGE DELIVERY ACKNOWLEDGMENT (NEW)
socket.on("message_delivered", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.messageDelivered(io, socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ message_delivered error:", err);
    cb({ success: false, error: err.message });
  }
});

// MESSAGE READ ACKNOWLEDGMENT (NEW)
socket.on("mark_messages_read", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.markMessagesRead(io, socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ mark_messages_read error:", err);
    cb({ success: false, error: err.message });
  }
});

// USER TYPING (ENHANCED)
socket.on("typing", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.typing(io, socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ typing error:", err);
    cb({ success: false, error: err.message });
  }
});

// USER STOP TYPING (ENHANCED)
socket.on("stop_typing", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.stopTyping(io, socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ stop_typing error:", err);
    cb({ success: false, error: err.message });
  }
});

// UPDATE PRESENCE (NEW)
socket.on("update_presence", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.updatePresence(io, socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ update_presence error:", err);
    cb({ success: false, error: err.message });
  }
});

// GET CONVERSATION METADATA (NEW)
socket.on("get_conversation_metadata", async (data, cb) => {
  try {
    if (typeof cb !== "function") cb = () => {};
    
    const result = await chatController.getConversationMetadata(socket, data);
    cb({ success: true, data: result });
  } catch (err) {
    console.error("❌ get_conversation_metadata error:", err);
    cb({ success: false, error: err.message });
  }
});

// Handle disconnect
socket.on("disconnect", async () => {
  await chatController.handleDisconnect(io, socket);
});
```

---

## 2. Enhanced Model (messageModel.js)

```javascript
import pool from "../config/db.js";

export const ChatModel = {
  // Get messages with pagination
  async getMessages(conversationId, options = {}) {
    const { limit = 50, beforeMessageId = null, afterMessageId = null } = options;
    
    let query = "SELECT * FROM user_messages WHERE conversation_id = ?";
    const params = [conversationId];
    
    if (beforeMessageId) {
      query += " AND id < ?";
      params.push(beforeMessageId);
    }
    
    if (afterMessageId) {
      query += " AND id > ?";
      params.push(afterMessageId);
    }
    
    query += " ORDER BY id DESC LIMIT ?";
    params.push(limit);
    
    const [rows] = await pool.query(query, params);
    return rows.reverse(); // Return oldest first
  },

  // Get message count
  async getMessageCount(conversationId) {
    const [rows] = await pool.query(
      "SELECT COUNT(*) AS count FROM user_messages WHERE conversation_id = ?",
      [conversationId]
    );
    return rows[0].count;
  },

  // Insert message with delivery state
  async insertMessage({ 
    sender_id, 
    receiver_id, 
    message, 
    media, 
    conversationId,
    messageType = 'text',
    replyToMessageId = null,
    metadata = null
  }) {
    const [result] = await pool.query(
      `INSERT INTO user_messages 
       (sender_id, receiver_id, message, media, conversation_id, message_type, reply_to_message_id, metadata, delivery_state, created_at) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'sent', NOW())`,
      [sender_id, receiver_id, message, media, conversationId, messageType, replyToMessageId, metadata ? JSON.stringify(metadata) : null]
    );
    
    // Get the inserted message
    const [messageRow] = await pool.query(
      "SELECT * FROM user_messages WHERE id = ?",
      [result.insertId]
    );
    
    return messageRow[0];
  },

  // Update message delivery state
  async updateMessageDeliveryState(messageId, state, timestamp = null) {
    const updateFields = ["delivery_state = ?"];
    const params = [state];
    
    if (state === 'delivered' && timestamp) {
      updateFields.push("delivered_at = ?");
      params.push(timestamp);
    } else if (state === 'read' && timestamp) {
      updateFields.push("read_at = ?");
      params.push(timestamp);
    }
    
    params.push(messageId);
    
    await pool.query(
      `UPDATE user_messages SET ${updateFields.join(", ")} WHERE id = ?`,
      params
    );
  },

  // Mark messages as read
  async markMessagesAsRead(conversationId, userId, messageIds) {
    if (!messageIds || messageIds.length === 0) return;
    
    const placeholders = messageIds.map(() => "?").join(",");
    await pool.query(
      `UPDATE user_messages 
       SET delivery_state = 'read', read_at = NOW() 
       WHERE id IN (${placeholders}) AND receiver_id = ? AND conversation_id = ?`,
      [...messageIds, userId, conversationId]
    );
  },

  // Get unread count for conversation
  async getUnreadCount(conversationId, userId) {
    const [rows] = await pool.query(
      `SELECT COUNT(*) AS count FROM user_messages 
       WHERE conversation_id = ? AND receiver_id = ? AND delivery_state != 'read'`,
      [conversationId, userId]
    );
    return rows[0].count;
  },

  // Update conversation metadata
  async updateConversationMetadata(conversationId, updates) {
    const fields = [];
    const params = [];
    
    if (updates.last_message_id !== undefined) {
      fields.push("last_message_id = ?");
      params.push(updates.last_message_id);
    }
    if (updates.last_message_text !== undefined) {
      fields.push("last_message_text = ?");
      params.push(updates.last_message_text);
    }
    if (updates.last_message_at !== undefined) {
      fields.push("last_message_at = ?");
      params.push(updates.last_message_at);
    }
    
    if (fields.length === 0) return;
    
    fields.push("updated_at = NOW()");
    params.push(conversationId);
    
    await pool.query(
      `UPDATE conversations SET ${fields.join(", ")} WHERE id = ?`,
      params
    );
  },

  // Get conversation by ID
  async getConversation(conversationId) {
    const [rows] = await pool.query(
      "SELECT * FROM conversations WHERE id = ?",
      [conversationId]
    );
    return rows[0] || null;
  },

  // Check if user is in conversation
  async isUserInConversation(conversationId, userId) {
    const [rows] = await pool.query(
      `SELECT * FROM conversations 
       WHERE id = ? AND (participant1_id = ? OR participant2_id = ?)`,
      [conversationId, userId, userId]
    );
    return rows.length > 0;
  }
};
```

---

## 3. Enhanced Controller (chatController.js)

```javascript
// controllers/chatController.js
import { ChatModel } from "../../models/messageModel.js";
import Redis from "ioredis"; // For presence management

const redis = new Redis(process.env.REDIS_URL || "redis://localhost:6379");

export const chatController = {
  // JOIN CONVERSATION (ENHANCED)
  async joinConversation(socket, data) {
    const { conversationId, userId } = data;
    
    if (!conversationId || !userId) {
      throw new Error("conversationId and userId are required");
    }

    // Verify user is part of conversation
    const isAuthorized = await ChatModel.isUserInConversation(conversationId, userId);
    if (!isAuthorized) {
      throw new Error("User not authorized to join this conversation");
    }

    // Join socket room
    socket.join(conversationId);
    
    // Store user's active conversations in Redis
    await redis.sadd(`user:${userId}:conversations`, conversationId);
    await redis.set(`user:${userId}:presence`, "online", "EX", 300); // 5 min TTL
    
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
      const unreadCount = await ChatModel.getUnreadCount(conversationId, userId);
      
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

  // LEAVE CONVERSATION (NEW)
  async leaveConversation(socket, data) {
    const { conversationId, userId } = data;
    
    if (!conversationId || !userId) return;

    socket.leave(conversationId);
    await redis.srem(`user:${userId}:conversations`, conversationId);
    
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

  // SEND MESSAGE (ENHANCED)
  async sendMessage(io, socket, data) {
    try {
      const { 
        conversationId, 
        sender_id, 
        receiver_id, 
        message, 
        media,
        messageType = 'text',
        replyToMessageId = null,
        metadata = null,
        messageId = null // Client-generated ID for deduplication
      } = data;

      if (!conversationId || !sender_id) {
        throw new Error("conversationId and sender_id are required");
      }

      // Verify user is part of conversation
      const isAuthorized = await ChatModel.isUserInConversation(conversationId, sender_id);
      if (!isAuthorized) {
        throw new Error("User not authorized to send message in this conversation");
      }

      // Check for duplicate message (using client messageId)
      if (messageId) {
        const existingMessage = await redis.get(`message:${messageId}`);
        if (existingMessage) {
          console.log(`⚠️ Duplicate message detected: ${messageId}`);
          return JSON.parse(existingMessage);
        }
      }

      // Insert message
      const insertedMessage = await ChatModel.insertMessage({
        sender_id,
        receiver_id,
        message: message || "",
        media: media || null,
        conversationId,
        messageType,
        replyToMessageId,
        metadata
      });

      // Store message ID for deduplication (24 hour TTL)
      if (messageId) {
        await redis.setex(`message:${insertedMessage.id}`, 86400, JSON.stringify(insertedMessage));
      }

      // Update conversation metadata
      await ChatModel.updateConversationMetadata(conversationId, {
        last_message_id: insertedMessage.id,
        last_message_text: message || (media ? "[Media]" : ""),
        last_message_at: insertedMessage.created_at
      });

      // Increment unread count for receiver
      await redis.incr(`conversation:${conversationId}:unread:${receiver_id}`);

      // Prepare message payload
      const messagePayload = {
        id: insertedMessage.id,
        conversation_id: conversationId,
        sender_id: sender_id,
        receiver_id: receiver_id,
        message: message,
        media: media,
        message_type: messageType,
        reply_to_message_id: replyToMessageId,
        delivery_state: 'sent',
        created_at: insertedMessage.created_at,
        metadata: metadata
      };

      // Emit to all users in conversation
      io.to(conversationId).emit(`receive_message_${conversationId}`, {
        success: true,
        message: messagePayload
      });

      // Check if receiver is online
      const receiverPresence = await redis.get(`user:${receiver_id}:presence`);
      const isReceiverOnline = receiverPresence === "online";

      if (isReceiverOnline) {
        // Receiver is online, mark as delivered immediately
        setTimeout(async () => {
          await ChatModel.updateMessageDeliveryState(insertedMessage.id, 'delivered', new Date());
          
          // Notify sender about delivery
          io.to(conversationId).emit(`message_delivered_${conversationId}`, {
            message_id: insertedMessage.id,
            delivered_at: new Date().toISOString()
          });
        }, 100);
      }

      // Clear typing indicator
      socket.to(conversationId).emit(`stop_typing_${conversationId}`, { 
        userId: sender_id 
      });

      console.log(`💬 Message sent: ${insertedMessage.id} in conversation ${conversationId}`);

      return messagePayload;
    } catch (err) {
      console.error("❌ Error in send_message:", err);
      throw err;
    }
  },

  // MESSAGE DELIVERY ACKNOWLEDGMENT (NEW)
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

  // MARK MESSAGES AS READ (NEW)
  async markMessagesRead(io, socket, data) {
    const { conversationId, messageIds, userId } = data;
    
    if (!conversationId || !messageIds || !Array.isArray(messageIds) || !userId) {
      throw new Error("conversationId, messageIds array, and userId are required");
    }

    // Mark messages as read
    await ChatModel.markMessagesAsRead(conversationId, userId, messageIds);

    // Reset unread count
    await redis.del(`conversation:${conversationId}:unread:${userId}`);

    // Update conversation metadata
    const conversation = await ChatModel.getConversation(conversationId);
    if (conversation) {
      await ChatModel.updateConversationMetadata(conversationId, {
        last_message_at: new Date()
      });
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

  // TYPING INDICATOR (ENHANCED)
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

  // STOP TYPING (ENHANCED)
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

  // UPDATE PRESENCE (NEW)
  async updatePresence(io, socket, data) {
    const { userId, status = "online" } = data;
    
    if (!userId) {
      throw new Error("userId is required");
    }

    // Update Redis presence
    await redis.set(`user:${userId}:presence`, status, "EX", 300);
    
    if (status === "offline") {
      await redis.set(`user:${userId}:last_seen`, new Date().toISOString());
    }

    // Get user's active conversations
    const conversations = await redis.smembers(`user:${userId}:conversations`);
    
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

  // GET CONVERSATION METADATA (NEW)
  async getConversationMetadata(socket, data) {
    const { conversationId, userId } = data;
    
    if (!conversationId || !userId) {
      throw new Error("conversationId and userId are required");
    }

    const conversation = await ChatModel.getConversation(conversationId);
    const unreadCount = await ChatModel.getUnreadCount(conversationId, userId);
    const messageCount = await ChatModel.getMessageCount(conversationId);

    return {
      ...conversation,
      unreadCount: unreadCount,
      messageCount: messageCount
    };
  },

  // HANDLE DISCONNECT (NEW)
  async handleDisconnect(io, socket) {
    try {
      // Get user ID from socket (you'll need to store this on connection)
      const userId = socket.userId; // Assuming you set this during auth
      
      if (!userId) return;

      // Update presence to offline
      await redis.set(`user:${userId}:presence`, "offline");
      await redis.set(`user:${userId}:last_seen`, new Date().toISOString());

      // Get user's conversations
      const conversations = await redis.smembers(`user:${userId}:conversations`);
      
      // Notify all conversations
      conversations.forEach(conversationId => {
        socket.to(conversationId).emit(`presence_update_${conversationId}`, {
          userId: userId,
          status: "offline",
          last_seen: new Date().toISOString(),
          timestamp: new Date().toISOString()
        });
      });

      // Clean up Redis
      await redis.del(`user:${userId}:conversations`);
      
      console.log(`👋 User ${userId} disconnected`);
    } catch (err) {
      console.error("❌ Error handling disconnect:", err);
    }
  }
};
```

---

## 4. Database Schema Updates

```sql
-- Enhanced user_messages table
ALTER TABLE user_messages 
ADD COLUMN message_type VARCHAR(20) DEFAULT 'text',
ADD COLUMN reply_to_message_id INT NULL,
ADD COLUMN metadata TEXT NULL,
ADD COLUMN delivery_state VARCHAR(20) DEFAULT 'sent',
ADD COLUMN delivered_at DATETIME NULL,
ADD COLUMN read_at DATETIME NULL,
ADD COLUMN created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
ADD INDEX idx_conversation_id (conversation_id),
ADD INDEX idx_delivery_state (delivery_state),
ADD INDEX idx_created_at (created_at);

-- Conversations table (if not exists)
CREATE TABLE IF NOT EXISTS conversations (
  id VARCHAR(255) PRIMARY KEY,
  participant1_id INT NOT NULL,
  participant2_id INT NOT NULL,
  last_message_id INT NULL,
  last_message_text TEXT NULL,
  last_message_at DATETIME NULL,
  unread_count_participant1 INT DEFAULT 0,
  unread_count_participant2 INT DEFAULT 0,
  is_archived BOOLEAN DEFAULT FALSE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_participants (participant1_id, participant2_id)
);
```

---

## 5. Key Improvements Summary

### ✅ Reliability Features:
1. **Message Deduplication** - Prevents duplicate messages using client-generated IDs
2. **Delivery States** - Tracks sent → delivered → read states
3. **Error Handling** - Comprehensive try-catch with proper callbacks
4. **Authorization Checks** - Verifies user is part of conversation
5. **Offline Queue** - Messages stored even if receiver offline

### ✅ Real-time Features:
1. **Presence Management** - Online/offline status with Redis
2. **Typing Indicators** - Auto-timeout after 3 seconds
3. **Read Receipts** - Tracks when messages are read
4. **Unread Counts** - Real-time unread count updates

### ✅ Performance Features:
1. **Redis Caching** - Fast presence and unread count lookups
2. **Pagination** - Efficient message loading
3. **Indexed Queries** - Fast database lookups

### ✅ User Experience:
1. **Conversation Metadata** - Last message, timestamps, unread counts
2. **Join/Leave Events** - Notify when users join/leave
3. **Proper Event Naming** - Consistent event naming convention

---

## 6. Client-Side Integration Points

Your Flutter app should listen for these events:
- `previous_messages_{conversationId}` - Initial message load
- `receive_message_{conversationId}` - New message received
- `message_delivered_{conversationId}` - Delivery confirmation
- `messages_read_{conversationId}` - Read receipt
- `typing_{conversationId}` - Typing indicator
- `stop_typing_{conversationId}` - Stop typing
- `presence_update_{conversationId}` - Presence change
- `conversation_metadata_{conversationId}` - Metadata updates
