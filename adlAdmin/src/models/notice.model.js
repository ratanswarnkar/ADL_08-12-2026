import pool from "../config/db.js";

class NoticeModel {

  // 🔹 Create topic + first message
  static async createTopicNotice(convId,topicName, message) {

    const [conv] = await pool.query(
      `INSERT INTO conversations
       (id,participant1_id, conversation_name, conversation_type, is_readonly)
       VALUES (?,?, ?, 'global_notice', 1)`,
      [convId,1, topicName] // 1 = admin id
    );

    const conversationId = conv.insertId;

    await pool.query(
      `INSERT INTO user_messages
       (conversation_id, sender_id, message)
       VALUES (?, ?, ?)`,
      [conversationId, 1, message]
    );

    return conversationId;
  }

  // 🔹 Get all topics
  static async getAllTopics() {
    const [rows] = await pool.query(
      `SELECT * FROM conversations
       WHERE conversation_type = 'global_notice'
       ORDER BY created_at DESC`
    );
    return rows;
  }
  static async getTopicMessages(conversationId) {
  const [rows] = await pool.query(
    `SELECT id, message, sender_id, created_at
     FROM user_messages
     WHERE conversation_id = ?
     ORDER BY created_at ASC`,
    [conversationId]
  );

  return rows;
}
  static async getLatestTopic() {
  const [rows] = await pool.query(
    `SELECT * FROM conversations
     WHERE conversation_type = 'global_notice'
     ORDER BY id DESC
     LIMIT 1`
  );
  return rows[0] || null;
}

  // 🔹 Get messages
  static async getTopicMessages(conversationId) {
    const [rows] = await pool.query(
      `SELECT * FROM user_messages
       WHERE conversation_id = ?
       ORDER BY created_at ASC`,
      [conversationId]
    );
    return rows;
  }

  // 🔹 Send new message
  static async sendTopicMessage(conversationId, message) {
    await pool.query(
      `INSERT INTO user_messages
       (conversation_id, sender_id, message)
       VALUES (?, ?, ?)`,
      [conversationId, 1, message]
    );
  }
  static async deleteTopic(conversationId) {
      await pool.query(
        `DELETE FROM user_messages
         WHERE conversation_id = ?`,
        [conversationId]
      );
      await pool.query(
        `DELETE FROM conversations
         WHERE id = ?
         AND conversation_type = 'global_notice'`,
        [conversationId]
      );
    }
}

export default NoticeModel;