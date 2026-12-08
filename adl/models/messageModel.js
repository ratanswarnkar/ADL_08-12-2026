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
    message_type,
    replyToMessageId = null,
    metadata = null
  }) {
    const [result] = await pool.query(
      `INSERT INTO user_messages
       (sender_id, receiver_id, message, media, conversation_id, message_type, reply_to_message_id, metadata, delivery_state, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'sent', NOW())`,
      [sender_id, receiver_id, message, media, conversationId, message_type, replyToMessageId, metadata ? JSON.stringify(metadata) : null]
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

  // Get unread count for conversation (from database)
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
    // First try to find in conversations table
    try {
      const [rows] = await pool.query(
        `SELECT * FROM conversations
         WHERE id = ? AND (participant1_id = ? OR participant2_id = ?)`,
        [conversationId, userId, userId]
      );
      if (rows.length > 0) {
        return true;
      }
    } catch (error) {
      // Conversations table might not exist, continue with fallback
      console.log('Conversations table not found, using fallback authorization');
    }

    // Fallback: Allow if conversation ID contains the user ID
    // For conversation IDs like "conv_12_21", check if userId is part of it
    if (conversationId && typeof conversationId === 'string') {
      const parts = conversationId.split('_');
      if (parts.length >= 3 && parts[0] === 'conv') {
        const user1 = parseInt(parts[1]);
        const user2 = parseInt(parts[2]);
        return user1 === userId || user2 === userId;
      }
    }

    return false;
  },

  // Create conversation if it doesn't exist
  async createConversationIfNotExists(conversationId, participant1Id, participant2Id) {
    try {
      // Check if conversation exists
      const existing = await this.getConversation(conversationId);
      if (existing) {
        return existing;
      }

      // Create new conversation
      const [result] = await pool.query(
        `INSERT INTO conversations (id, participant1_id, participant2_id, created_at, updated_at)
         VALUES (?, ?, ?, NOW(), NOW())
         ON DUPLICATE KEY UPDATE updated_at = NOW()`,
        [conversationId, participant1Id, participant2Id]
      );

      console.log(`✅ Created conversation: ${conversationId}`);
      return await this.getConversation(conversationId);
    } catch (error) {
      console.log('Could not create conversation (table might not exist):', error.message);
      return null;
    }
  },

  // Get all conversations for a user with participant details
//   async getUserConversations(userId) {
//     try {
//       const sql = `
//         SELECT
//           c.id,
//           c.participant1_id,
//           c.participant2_id,
//           c.is_archived,
//           c.created_at,
//           c.updated_at,
//           COALESCE(c.unread_count_participant1, 0) as unread_count_participant1,
//           COALESCE(c.unread_count_participant2, 0) as unread_count_participant2,
//           -- Get last message from user_messages table
//           (SELECT message FROM user_messages
//           WHERE conversation_id = c.id
//           ORDER BY created_at DESC LIMIT 1) as last_message,
//           (SELECT created_at FROM user_messages
//           WHERE conversation_id = c.id
//           ORDER BY created_at DESC LIMIT 1) as last_message_at,
//           -- Other participant details
//           u.id as other_user_id,
//           u.name as other_user_name,
//           u.email as other_user_email,
//           u.avatar_url as other_user_avatar,
//           u.status as other_user_status
//         FROM conversations c
//         LEFT JOIN users u ON u.id = (
//           CASE
//             WHEN c.participant1_id = ? THEN c.participant2_id
//             ELSE c.participant1_id
//           END
//         )
//         WHERE c.participant1_id = ? OR c.participant2_id = ?
//         ORDER BY c.updated_at DESC
//       `;

//       const [rows] = await pool.query(sql, [userId, userId, userId]);
//       return rows;
//     } catch (error) {
//       console.log('Could not get user conversations:', error.message);
//       return [];
//     }
//   },
async getUserConversations(userId) {
  try {

    const sql = `
      SELECT
        c.id,
        c.participant1_id,
        c.participant2_id,
        c.conversation_name,
        c.conversation_type,
        c.is_readonly,
        c.is_archived,
        c.created_at,
        c.updated_at,

        CASE 
          WHEN c.participant1_id = ? 
            THEN COALESCE(c.unread_count_participant1, 0)
          WHEN c.participant2_id = ? 
            THEN COALESCE(c.unread_count_participant2, 0)
          ELSE 0
        END AS unread_count,

        um.message AS last_message,
        um.created_at AS last_message_at,

        u.id AS other_user_id,
        u.name AS other_user_name,
        u.email AS other_user_email,
        u.avatar_url AS other_user_avatar,
        u.status AS other_user_status

      FROM conversations c

      LEFT JOIN user_messages um 
        ON um.id = (
          SELECT id FROM user_messages
          WHERE conversation_id = c.id
          ORDER BY created_at DESC
          LIMIT 1
        )

      LEFT JOIN users u 
        ON u.id = (
          CASE
            WHEN c.conversation_type = 'global_notice' 
              THEN c.participant1_id
            WHEN c.participant1_id = ? 
              THEN c.participant2_id
            ELSE c.participant1_id
          END
        )

      WHERE 
        c.participant1_id = ?
        OR c.participant2_id = ?
        OR c.conversation_type = 'global_notice'

      ORDER BY 
        CASE 
          WHEN c.conversation_type = 'global_notice' THEN 0
          ELSE 1
        END ASC,
        um.created_at DESC
    `;

    const [rows] = await pool.query(sql, [
      userId,
      userId,
      userId,
      userId,
      userId
    ]);

    return rows;

  } catch (error) {
    console.log('Could not get user conversations:', error.message);
    return [];
  }
},
   async getUserConversationByChatId(chatId, userId) {
  try {
    const sql = `
      SELECT
        c.id,
        c.participant1_id,
        c.participant2_id,
        c.is_archived,
        c.created_at,
        c.updated_at,
        COALESCE(c.unread_count_participant1, 0) AS unread_count_participant1,
        COALESCE(c.unread_count_participant2, 0) AS unread_count_participant2,

        -- Last message
        (
          SELECT message
          FROM user_messages
          WHERE conversation_id = c.id
          ORDER BY created_at DESC
          LIMIT 1
        ) AS last_message,

        (
          SELECT created_at
          FROM user_messages
          WHERE conversation_id = c.id
          ORDER BY created_at DESC
          LIMIT 1
        ) AS last_message_at,

        -- Other participant details
        u.id AS other_user_id,
        u.name AS other_user_name,
        u.email AS other_user_email,
        u.avatar_url AS other_user_avatar,
        u.status AS other_user_status

      FROM conversations c
      LEFT JOIN users u ON u.id = (
        CASE
          WHEN c.participant1_id = ? THEN c.participant2_id
          ELSE c.participant1_id
        END
      )

      WHERE c.id = ?
        AND (c.participant1_id = ? OR c.participant2_id = ?)

      LIMIT 1
    `;

    const [rows] = await pool.query(sql, [
      userId,
      chatId,
      userId,
      userId
    ]);

    return rows.length ? rows[0] : null;

  } catch (error) {
    console.error("❌ getUserConversationByChatId error:", error.message);
    return null;
  }
},



  // Get conversation with user details for both participants
   async getConversationWithUsers(conversationId) {
    try {
      const sql = `
        SELECT
          c.id,
          c.participant1_id,
          c.participant2_id,
          c.is_archived,
          c.created_at,
          c.updated_at,
          COALESCE(c.unread_count_participant1, 0) as unread_count_participant1,
          COALESCE(c.unread_count_participant2, 0) as unread_count_participant2,
          -- Get last message from user_messages table
          (SELECT message FROM user_messages
           WHERE conversation_id = c.id
           ORDER BY created_at DESC LIMIT 1) as last_message,
          (SELECT created_at FROM user_messages
           WHERE conversation_id = c.id
           ORDER BY created_at DESC LIMIT 1) as last_message_at,
          -- Participant 1 details
          u1.id as participant1_user_id,
          u1.name as participant1_name,
          u1.email as participant1_email,
          u1.avatar_url as participant1_avatar,
          u1.status as participant1_status,
          -- Participant 2 details
          u2.id as participant2_user_id,
          u2.name as participant2_name,
          u2.email as participant2_email, 
          u2.status as participant2_status
        FROM conversations c
        LEFT JOIN users u1 ON c.participant1_id = u1.id
        LEFT JOIN users u2 ON c.participant2_id = u2.id
        WHERE c.id = ?
      `;

      const [rows] = await pool.query(sql, [conversationId]);
      return rows[0] || null;
    } catch (error) {
      console.log('Could not get conversation with users:', error.message);
      return null;
    }
  },
  
   async getConversationWithUserschats(conversationId,status , last_message_at) {
    try {
        
        if(status=='latest' , last_message_at==null){
          const sql = `
                 SELECT  * FROM user_messages  WHERE conversation_id = ? ORDER BY created_at DESC LIMIT 100`;
             }

      const [rows] = await pool.query(sql, [conversationId]);
      return rows || null;
    } catch (error) {
      console.log('Could not get conversation with users getConversationWithUserschats:', error.message);
      return null;
    }
  },
   async getConversationMessages(conversationId, options) {
    //   try {
        const {
          beforeSequence = null,
          afterSequence = null,
          limit = 50,
        } = options;
    
        let sql;
        let params;
        let messages = [];
    
        // ========================================
        // SMART CONDITION-BASED ROUTING
        // Single API handles all cases based on parameters
        // ========================================
    
        // CASE 1: Load NEWER messages (afterSequence provided)
        // Used for: Syncing new messages, gap detection
        if (afterSequence) {
          sql = `
            SELECT 
              id,
              conversation_id,
              sender_id,
              receiver_id,
              message,
              media,
              is_read,
              created_at,
              message_type,
              reply_to_message_id,
              metadata,
              delivery_state,
              delivered_at,
              read_at,
              sequence_number
            FROM user_messages 
            WHERE conversation_id = ?
              AND sequence_number > ?
            ORDER BY sequence_number ASC 
            LIMIT ?
          `;
          params = [conversationId, parseInt(afterSequence), parseInt(limit)];
          
          const [rows] = await pool.query(sql, params);
          messages = rows; // Already in correct order (oldest to newest)
        }
        
        // CASE 2: Load OLDER messages (beforeSequence provided)
        // Used for: History pagination, scrolling up
        else if (beforeSequence) {
          sql = `
            SELECT 
              id,
              conversation_id,
              sender_id,
              receiver_id,
              message,
              media,
              is_read,
              created_at,
              message_type,
              reply_to_message_id,
              metadata,
              delivery_state,
              delivered_at,
              read_at,
              sequence_number
            FROM user_messages 
            WHERE conversation_id = ?
              AND sequence_number < ?
            ORDER BY sequence_number DESC 
            LIMIT ?
          `;
          params = [conversationId, parseInt(beforeSequence), parseInt(limit)];
          
          const [rows] = await pool.query(sql, params);
          messages = rows.reverse(); // Reverse so oldest is first
        }
        
        // CASE 3: INITIAL LOAD (no sequence parameters)
        // Used for: First time opening chat, refresh
        else {
          sql = `
            SELECT 
              id,
              conversation_id,
              sender_id,
              receiver_id,
              message,
              media,
              is_read,
              created_at,
              message_type,
              reply_to_message_id,
              metadata,
              delivery_state,
              delivered_at,
              read_at,
              sequence_number
            FROM user_messages 
            WHERE conversation_id = ?
            ORDER BY sequence_number DESC 
            LIMIT ?
          `;
          params = [conversationId, parseInt(limit)];
          
          const [rows] = await pool.query(sql, params);
          messages = rows.reverse(); // Reverse so oldest is first
        }
    
        // ========================================
        // GAP DETECTION (automatic when afterSequence is used)
        // ========================================
        let hasGap = false;
        let gapInfo = null;
    
        if (afterSequence) {
          // Check if there's a gap by comparing with max sequence
          const [maxSeqResult] = await pool.query(
            `SELECT MAX(sequence_number) as max_seq, COUNT(*) as count 
             FROM user_messages 
             WHERE conversation_id = ?`,
            [conversationId]
          );
          
          const maxSeq = maxSeqResult[0]?.max_seq || 0;
          const totalMessages = maxSeqResult[0]?.count || 0;
          
          if (maxSeq > afterSequence) {
            const expectedCount = maxSeq - afterSequence;
            const actualCount = messages.length;
            
            hasGap = actualCount < expectedCount;
            gapInfo = {
              lastKnownSequence: parseInt(afterSequence),
              currentMaxSequence: maxSeq,
              missingCount: maxSeq - afterSequence,
              receivedCount: actualCount,
              totalMessages: totalMessages
            };
          }
        }
    
        // ========================================
        // BUILD PAGINATION METADATA
        // ========================================
        const pagination = {
          oldestSequence: messages.length > 0 ? messages[0].sequence_number : null,
          newestSequence: messages.length > 0 ? messages[messages.length - 1].sequence_number : null,
          oldestTimestamp: messages.length > 0 ? messages[0].created_at : null,
          newestTimestamp: messages.length > 0 ? messages[messages.length - 1].created_at : null,
          hasMore: messages.length === parseInt(limit),
          count: messages.length,
          requestedLimit: parseInt(limit)
        };
    
        // ========================================
        // TRANSFORM MESSAGES (match your frontend format)
        // ========================================
        const transformedMessages = messages.map(msg => ({
          id: msg.id, // Keep your existing ID format
          conversation_id: msg.conversation_id,
          sender_id: msg.sender_id,
          recipient_id: msg.receiver_id,
          content: msg.message,
          media_url: msg.media,
          is_read: Boolean(msg.is_read),
          timestamp: msg.created_at,
          type: msg.message_type || 'text',
          reply_to_message_id: msg.reply_to_message_id ? msg.reply_to_message_id : null,
          metadata: msg.metadata ? JSON.parse(msg.metadata) : {},
          delivery_state: msg.delivery_state || 'sent',
          delivered_at: msg.delivered_at,
          read_at: msg.read_at,
          sequence_number: msg.sequence_number, // Include for client-side tracking
          db_id: msg.id // Original DB ID for reference
        }));
    
        // ========================================
        // RETURN RESULT
        // ========================================
        return {
          success: true,
          conversations: transformedMessages, // Keep your existing field name
          pagination: pagination,
          hasGap: hasGap,
          gapInfo: gapInfo
        };
    
    //   } catch (error) {
    //     console.error('Error fetching conversation messages:', error);
    //     throw error;
    //   }
    },
 
   async getMaxSequenceNumber(conversationId) {
      try {
        const [result] = await pool.query(`
          SELECT MAX(sequence_number) as max_seq FROM user_messages WHERE conversation_id = ?`,
          [conversationId]
        );
        return result[0]?.max_seq || 0;
      } catch (error) {
        console.error('Error getting max sequence:', error);
        return 0;
      }
    }
};
