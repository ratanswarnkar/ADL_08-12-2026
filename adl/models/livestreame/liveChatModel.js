import db from '../../config/db.js';

// ✅ Save message
export const saveLiveMessage = async ({
  liveId,
  userId,
  message,
  customMessage,
  type
}) => {

  const [result] = await db.query(
    `INSERT INTO live_chat_messages 
     (live_id, user_id, message, type, custom_message)
     VALUES (?, ?, ?, ?, ?)`,
    [
      liveId,
      userId,
      message,
      type || "text",
      JSON.stringify(customMessage || null)
    ]
  );

  return {
    id: result.insertId,
    created_at: new Date()
  };
};

// ✅ Get chat history
export const getLiveMessages = async (liveId, limit = 50) => {
  const [rows] = await db.query(
    `SELECT m.*, u.name, u.avatar_url
     FROM live_chat_messages m
     JOIN users u ON u.id = m.user_id
     WHERE m.live_id = ?
     ORDER BY m.id DESC
     LIMIT ?`,
    [liveId, limit]
  );

  return rows;
};