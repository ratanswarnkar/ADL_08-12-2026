import db from '../../config/db.js';

// ✅ Create Live
export const createLive = async (hostId, channelName) => {
  const [result] = await db.query(
    `INSERT INTO live_streams (host_id, channel_name) VALUES (?, ?)`,
    [hostId, channelName]
  );
  return result.insertId;
};

// ✅ End Live
export const endLive = async (liveId) => {
  await db.query(
    `UPDATE live_streams 
     SET is_live = 0, ended_at = NOW() 
     WHERE id = ?`,
    [liveId]
  );
};

// ✅ Get Live Details
export const getLiveById = async (liveId) => {
  const [rows] = await db.query(
    `SELECT * FROM live_streams WHERE id = ?`,
    [liveId]
  );
  return rows[0];
};

// ✅ Check if Live Active
export const isLiveActive = async (liveId) => {
  const [rows] = await db.query(
    `SELECT id FROM live_streams 
     WHERE id = ? AND is_live = 1`,
    [liveId]
  );
  return rows.length > 0;
};

// ✅ Get Live by Host
export const getLiveByHost = async (hostId) => {
  const [rows] = await db.query(
    `SELECT * FROM live_streams 
     WHERE host_id = ? AND is_live = 1`,
    [hostId]
  );
  return rows[0];
};

// ✅ Increment Viewer Count
export const incrementViewer = async (liveId) => {
  await db.query(
    `UPDATE live_streams 
     SET total_viewers = total_viewers + 1 
     WHERE id = ?`,
    [liveId]
  );
};

// ✅ Decrement Viewer Count
export const decrementViewer = async (liveId) => {
  await db.query(
    `UPDATE live_streams 
     SET total_viewers = GREATEST(total_viewers - 1, 0) 
     WHERE id = ?`,
    [liveId]
  );
};

// ✅ Get Active Lives (for listing)
export const getActiveLives = async () => {
  const [rows] = await db.query(
    `SELECT 
        ls.id,
        ls.host_id,
        ls.channel_name,
        ls.started_at,
        u.name AS host_name,
        u.avatar_url AS host_image
     FROM live_streams ls
     JOIN users u ON u.id = ls.host_id
     WHERE ls.is_live = 1
     ORDER BY ls.started_at DESC`
  );

  return rows;
};
export const getUserById = async (userId) => {
  const [rows] = await db.query(
    `SELECT id, name FROM users WHERE id = ?`,
    [userId]
  );
  return rows[0];
};