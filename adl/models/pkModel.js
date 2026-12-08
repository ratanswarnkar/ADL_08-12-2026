import db from "../config/db.js";

export const PKModel = {

  createPK(pk) {
    return db.query(
      `INSERT INTO pk_sessions 
       (pk_uid, room_id, mode, duration, status, created_by)
       VALUES (?, ?, ?, ?, 'waiting', ?)`,
      [pk.pk_uid, pk.room_id, pk.mode, pk.duration, pk.created_by]
    );
  },

  addParticipants(pk_id, users) {
    const values = users.map(u => [pk_id, u.user_id, u.team]);
    return db.query(
      `INSERT INTO pk_participants (pk_id, user_id, team) VALUES ?`,
      [values]
    );
  },

  markAccepted(pk_id, user_id) {
    return db.query(
      `UPDATE pk_participants 
       SET accepted = 1
       WHERE pk_id = ? AND user_id = ?`,
      [pk_id, user_id]
    );
  },

  updatePkGiftValue(pk_id, user_id, gift_coin) {
    return db.query(
      `UPDATE pk_participants 
       SET gift_value = gift_value + ? 
       WHERE pk_id = ? AND user_id = ?`,
      [gift_coin, pk_id, user_id]
    );
  },

  startPK(pk_id, start, end) {
    return db.query(
      `UPDATE pk_sessions 
       SET status = 'running', start_time = ?, end_time = ?
       WHERE id = ?`,
      [start, end, pk_id]
    );
  },

  endPK(pk_id, winner) {
    return db.query(
      `UPDATE pk_sessions 
       SET status = 'ended', winner = ?
       WHERE id = ?`,
      [winner, pk_id]
    );
  },

  // 🔧 FIX HERE
  async getRunningByRoom(room_id) {
    const [rows] = await db.query(
      `SELECT * FROM pk_sessions
       WHERE room_id = ? AND status = 'running'
       ORDER BY id DESC
       LIMIT 1`,
      [room_id]
    );
    return rows[0];
  },
  async  getParticipant(pk_id, user_id) {
  const [rows] = await db.query(
    `SELECT team FROM pk_participants 
     WHERE pk_id = ? AND user_id = ?`,
    [pk_id, user_id]
  );
  return rows[0] || null;
}
};
