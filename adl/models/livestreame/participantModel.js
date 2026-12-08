import db from '../../config/db.js';

export const addParticipant = async (liveId, userId) => {

  // 🔥 Get host_id
  const [liveRows] = await db.query(
    `SELECT host_id FROM live_streams WHERE id = ?`,
    [liveId]
  );

  const hostId = liveRows[0]?.host_id;

  // ✅ Decide role
  const role = (hostId == userId) ? "host" : "listener";

  await db.query(
    `INSERT INTO live_participants (live_id, user_id, role, is_active)
     VALUES (?, ?, ?, 1)
     ON DUPLICATE KEY UPDATE 
       role = VALUES(role),
       is_active = 1`,
    [liveId, userId, role]
  );

  return role;
};
export const updateRole = async (liveId, userId, role) => {
  await db.query(
    `UPDATE live_participants SET role = ? WHERE live_id = ? AND user_id = ?`,
    [role, liveId, userId]
  );
};
export const removeParticipant = async (liveId, userId) => {
  const [result] = await db.query(
    `UPDATE live_participants 
     SET is_active = 0 
     WHERE live_id = ? AND user_id = ?`,
    [liveId, userId]
  );

  return result.affectedRows > 0;
};

export const removeAllParticipants = async (liveId) => {
  await db.query(
    `UPDATE live_participants 
     SET is_active = 0 
     WHERE live_id = ?`,
    [liveId]
  );
};