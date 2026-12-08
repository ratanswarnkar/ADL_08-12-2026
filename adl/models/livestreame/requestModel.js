import db from "../../config/db.js";

// ✅ Create or Re-create Request
export const createRequest = async (liveId, userId, type = "audio") => {
  await db.query(
    `INSERT INTO live_join_requests (live_id, user_id, request_type, status)
     VALUES (?, ?, ?, 'pending')
     ON DUPLICATE KEY UPDATE 
       status = 'pending',
       request_type = VALUES(request_type),
       updated_at = NOW()`,
    [liveId, userId, type]
  );
};

// ✅ Update Request Status
export const updateRequest = async (liveId, userId, status) => {
  await db.query(
    `UPDATE live_join_requests 
     SET status = ?, updated_at = NOW()
     WHERE live_id = ? AND user_id = ?`,
    [status, liveId, userId]
  );
};

// ✅ Get Pending Requests (Host Dashboard)
export const getPendingRequests = async (liveId) => {
  const [rows] = await db.query(
    `SELECT jr.*, u.name
     FROM live_join_requests jr
     JOIN users u ON u.id = jr.user_id
     WHERE jr.live_id = ? AND jr.status = 'pending'
     ORDER BY jr.created_at ASC`,
    [liveId]
  );
  return rows;
};
export const getAllRequests = async (liveId) => {

  const [rows] = await db.query(
    `SELECT 
        r.user_id,
        u.name,
        u.avatar_url as profile_image
     FROM live_join_requests r
     JOIN users u ON u.id = r.user_id
     WHERE r.live_id = ?
     ORDER BY r.created_at ASC`,
    [liveId]
  );

  return rows;
};
// ✅ Get Single User Request
export const getUserRequest = async (liveId, userId) => {
  const [rows] = await db.query(
    `SELECT * FROM live_join_requests 
     WHERE live_id = ? AND user_id = ?`,
    [liveId, userId]
  );
  return rows[0];
};

// ✅ Cancel Request (User Action)
export const cancelRequest = async (liveId, userId) => {
  await db.query(
    `UPDATE live_join_requests 
     SET status = 'cancelled', updated_at = NOW()
     WHERE live_id = ? AND user_id = ?`,
    [liveId, userId]
  );
};

// ✅ Delete Old Requests (Cleanup - Optional)
export const deleteOldRequests = async (liveId) => {
  await db.query(
    `DELETE FROM live_join_requests 
     WHERE live_id = ? AND status IN ('rejected','cancelled')`,
    [liveId]
  );
};

// ✅ Count Pending Requests (for UI badge)
export const countPendingRequests = async (liveId) => {
  const [rows] = await db.query(
    `SELECT COUNT(*) as total 
     FROM live_join_requests 
     WHERE live_id = ? AND status = 'pending'`,
    [liveId]
  );
  return rows[0].total;
};