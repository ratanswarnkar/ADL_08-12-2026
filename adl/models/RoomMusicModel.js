import db from "../config/db.js";

class RoomMusicModel {
  static async create(data) {
    const sql = `
      INSERT INTO room_music
      (room_id,title, media_url, media_type, status,time_duration)
      VALUES (?,?, ?, ?, ?, ?)
    `;
    const [result] = await db.query(sql, [
      data.room_id,
      data.title,
      data.media_url,
      data.media_type,
      data.status ?? 1,
      data.time_duration
    ]);

    return { id: result.insertId, ...data };
  }

 static async getByRoomId(room_id) {
  const sql = `
    SELECT 
      id,
      room_id,
      title,
      media_url,
      media_type,
      status,
      created_at
    FROM room_music
    WHERE room_id IN (0, ?) 
      AND status = 1
    ORDER BY 
      room_id DESC,  -- room-specific first
      id DESC
  `;

  const [rows] = await db.query(sql, [room_id]);
  return rows;
}

  
  static async getMusicById(id) {
  const sql = `
    SELECT 
      id,
      room_id,
      title,
      media_url,
      media_type,
      status,
      created_at
    FROM room_music
    WHERE id = ?
    LIMIT 1
  `;

  const [rows] = await db.query(sql, [id]);
  return rows[0] || null;
}
 static async getNextMusic(roomId, currentMusicId) {
  try {
    currentMusicId = Number(currentMusicId);

    // Get next music
    let [rows] = await db.query(
      `
      SELECT *
      FROM room_music
      WHERE room_id = ?
        AND id > ?
      ORDER BY id ASC
      LIMIT 1
      `,
      [roomId, currentMusicId]
    );

    // Next song found
    if (rows.length > 0) {
      return rows[0];
    }

    // No next song, start again from first song (cycle mode)
    [rows] = await db.query(
      `
      SELECT *
      FROM room_music
      WHERE room_id = ?
      ORDER BY id ASC
      LIMIT 1
      `,
      [roomId]
    );

    if (rows.length > 0) {
      return rows[0];
    }

    return null;
  } catch (error) {
    console.error("getNextMusic Error:", error);
    throw error;
  }
}

  static async deleteById(id) {
  const sql = `
    DELETE FROM room_music
    WHERE id = ?
  `;

  const [result] = await db.query(sql, [id]);
  return result.affectedRows > 0;
}

}

export default RoomMusicModel;
