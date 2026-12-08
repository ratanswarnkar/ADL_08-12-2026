import db from "../../config/db.js";

export const LivePKModel = {

  createPK(pk) {
    return db.query(
      `INSERT INTO live_pk_sessions 
       (pk_uid, live_id, mode, duration, status, created_by)
       VALUES (?, ?, ?, ?, 'waiting', ?)`,
      [pk.pk_uid, pk.live_id, pk.mode, pk.duration, pk.created_by]
    );
  },
  pkPending(pk_uid) {
      return db.query(
        `SELECT * 
         FROM live_pk_sessions
         WHERE pk_uid = ? 
         AND status = 'waiting'
         LIMIT 1`,
        [pk_uid]
      );
    },

  addParticipants(pk_id, users) {
    const values = users.map(u => [pk_id, u.user_id, u.team]);
    return db.query(
      `INSERT INTO live_pk_participants (pk_id, user_id, team) VALUES ?`,
      [values]
    );
  },

  markAccepted(pk_id, user_id) {
    return db.query(
      `UPDATE live_pk_participants 
       SET accepted = 1
       WHERE pk_id = ? AND user_id = ?`,
      [pk_id, user_id]
    );
  },

  updateGift(pk_id, user_id, gift_coin) {
    return db.query(
      `UPDATE live_pk_participants 
       SET gift_value = gift_value + ?
       WHERE pk_id = ? AND user_id = ?`,
      [gift_coin, pk_id, user_id]
    );
  },

  startPK(pk_id, start, end) {
    return db.query(
      `UPDATE live_pk_sessions 
       SET status='running', start_time=?, end_time=?
       WHERE id=?`,
      [start, end, pk_id]
    );
  },

  endPK(pk_id, winner) {
    return db.query(
      `UPDATE live_pk_sessions 
       SET status='ended', winner=?
       WHERE id=?`,
      [winner, pk_id]
    );
  }

};