import db from "../config/db.js";

export const RoomFollowerModel = {

  async followRoom(room_id, user_id) {
    const sql = `
      INSERT INTO room_followers (room_id, user_id, status)
      VALUES (?, ?, 1)
      ON DUPLICATE KEY UPDATE
        status = 1,
        updated_at = CURRENT_TIMESTAMP
    `;
    await db.query(sql, [room_id, user_id]);
  },

  async unfollowRoom(room_id, user_id) {
    const sql = `
      UPDATE room_followers
      SET status = 0
      WHERE room_id = ? AND user_id = ?
    `;
    await db.query(sql, [room_id, user_id]);
  },

  async getRoomFollowers(room_id) {
    const sql = `
      SELECT user_id
      FROM room_followers
      WHERE room_id = ? AND status = 1
    `;
    const [rows] = await db.query(sql, [room_id]);
    return rows;
  },

 async getUserFollowedRooms(user_id) {
  const sql = `
    SELECT r.*, u.username AS host_name, u.avatar_url AS host_avatar, u.email
    FROM room_followers rf
    INNER JOIN rooms r ON r.id = rf.room_id
    INNER JOIN users u ON u.id = r.host_id
    WHERE rf.user_id = ? AND rf.status = 1
  `;
  const [rows] = await db.query(sql, [user_id]);
  return rows;
},
 
  async checkFollowStatus(room_id, user_id) {
    const sql = `
      SELECT status
      FROM room_followers
      WHERE room_id = ? AND user_id = ?
    `;
    const [rows] = await db.query(sql, [room_id, user_id]);
    return rows[0]?.status ?? 0;
  }

};
