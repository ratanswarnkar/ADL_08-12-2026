import db from "../config/db.js";

export const RoomMediaModel = {

  async getByRoomId(roomId) {
  const sql = `
    SELECT 
      rm.*,
      rmu.media_url as music_url,
      rmu.time_duration as duration
    FROM room_media rm
    LEFT JOIN room_music rmu 
      ON rmu.id = rm.media_url
    WHERE rm.room_id = ? AND rm.is_playing = 1
  `;

  const [rows] = await db.query(sql, [roomId]);
  return rows[0] || null;
},
async getByRoomIdNext(roomId) {
  const sql = `
    SELECT 
      rm.*,
      rmu.media_url as music_url,
      rmu.time_duration as duration
    FROM room_media rm
    LEFT JOIN room_music rmu 
      ON rmu.id = rm.media_url
    WHERE rm.room_id = ? AND rm.media_type='audio' AND rm.is_playing = 1
  `;

  const [rows] = await db.query(sql, [roomId]);
  return rows[0] || null;
},

async getByRoomIdNew(roomId) {
  const sql = `
    SELECT 
      rm.*,
      rmu.media_url as music_url,
      rmu.time_duration as duration
    FROM room_media rm
    LEFT JOIN room_music rmu 
      ON rmu.id = rm.media_url
    WHERE rm.room_id = ? 
  `;

  const [rows] = await db.query(sql, [roomId]);
  return rows[0] || null;
},


   async removeByRoomId(roomId) {
    const test = await db.query(
      "DELETE FROM `room_media` WHERE room_id = ?",
      [roomId]
    );
    return true;
  },

async createRoomMedia(data) {
  const { roomId, userId, music_id, media_type } = data;
      console.log(data,'get room media data');
  // Check if room already exists
  const [existingRows] = await db.query(
    `
    SELECT id
    FROM room_media
    WHERE room_id = ?
    LIMIT 1
    `,
    [roomId]
  );

  if (existingRows.length > 0) {
    // Update existing room media
    await db.query(
      `
      UPDATE room_media
      SET
        media_type = ?,
        media_url = ?,
        host_user_id = ?,
        current_times= ?, is_playing= ?
      WHERE room_id = ?
      `,
      [media_type, music_id, userId,0, 1,roomId]
    );

    console.log(`Updated room_media for room ${roomId}`);
  } else {
    // Insert new room media
    await db.query(
      `
      INSERT INTO room_media
      (
        room_id,
        media_type,
        media_url,
        host_user_id,
        current_times,is_playing
      )
      VALUES (?, ?, ?, ?, ?,?)
      `,
      [roomId, media_type, music_id, userId,0,1]
    );

    console.log(`Inserted room_media for room ${roomId}`);
  }
},
  async updateStopState(roomId, payload) {
    const {
      is_playing=1,
      current_time,
      last_action
    } = payload;

      await db.query(
      `UPDATE room_media SET media_url= ?, is_playing = ?, current_times = ?,last_action = ? WHERE room_id = ?`,[0, is_playing,current_time,last_action,roomId]);
      },
  async updateState(roomId, payload) {
    const {
      is_playing=1,
      current_time,
      last_action,
      action_user_id
    } = payload;

    await db.query(
      `UPDATE room_media SET is_playing = ?, current_times = ?,last_action = ?,action_user_id = ? WHERE room_id = ?`,[is_playing,current_time,last_action,action_user_id,roomId]);
      },
      
       async updateMusicState(roomId, payload) {
    const {
      is_playing=1,
      current_time,
      last_action,
      action_user_id
    } = payload;

    await db.query(
      `UPDATE room_media SET is_playing = ?, media_url=?, current_times = ?,last_action = ?,action_user_id = ? WHERE room_id = ?`,[is_playing,0,current_time,last_action,action_user_id,roomId]);
      }
};
