import pool from "../config/db.js";

export async function createRoomUserHistory({ room_id, user_id, roomType }) {
  const sql = `
    INSERT INTO room_user_history 
    (room_id, user_id, room_type, created_at, updated_at)
    VALUES (?, ?, ?, NOW(), NOW())
    ON DUPLICATE KEY UPDATE
      room_type = VALUES(room_type),
      updated_at = NOW()
  `;

  const [result] = await pool.query(sql, [
    room_id,
    user_id,
    roomType
  ]);
   console.log("sdghcjdshkcjdsc");
  return result.insertId || null;
}

export async function getUserRecentRoomHistory(user_id, limit = 10) {
  const sql = `
    SELECT
      r.id AS id,
      r.room_code,
      r.title,
      r.themeId,
      r.roomType,
      r.roomTopicId,
      r.host_id,
      r.max_users,
      r.language,
      r.is_locked,
      r.status,
      r.created_at,
      r.ended_at,
      ruh.created_at AS joined_at,
      ruh.room_type AS current_room_type,
      u.name AS host_name,
      u.avatar_url AS host_avatar,
      u.email

    FROM room_user_history ruh
    INNER JOIN rooms r 
      ON r.id = ruh.room_id
    INNER JOIN users u 
      ON u.id = r.host_id
    WHERE ruh.user_id = ?
    ORDER BY ruh.updated_at DESC
    LIMIT ?
  `;

  const [rows] = await pool.query(sql, [user_id, limit]);
  return rows;
}


