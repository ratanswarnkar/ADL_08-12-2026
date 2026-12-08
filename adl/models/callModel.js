import pool from "../config/db.js";
import { v4 as uuidv4 } from "uuid";
export const VoiceCallService = {

createCallRequest: async ({ user_id, filter_type, location, gender }) => {
  // Check if user already has active request
  const [existingCall] = await pool.query(
    `SELECT id FROM call_connected WHERE user_id = ? AND status IN ('request', 'connected') LIMIT 1`,
    [user_id]
  );

  if (existingCall.length > 0) {
    await pool.query(
      `UPDATE call_connected SET filter_type = ?, location = ?, gender = ?, status = 'request', created_at = NOW() WHERE id = ?`,
      [filter_type, null, gender, existingCall[0].id] // location is always null
    );
    return await VoiceCallService.getCallById(existingCall[0].id);
  } else {
    const [result] = await pool.query(
      `INSERT INTO call_connected (user_id, filter_type, location, gender, status) VALUES (?, ?, NULL, ?, 'request')`,
      [user_id, filter_type, gender] // location is always null
    );
    return await VoiceCallService.getCallById(result.insertId);
  }
},

findMatch: async ({ user_id, filter_type, location, gender }) => {
  let query = `
    SELECT cc.*, u.name, u.avatar_url, u.gender as user_gender
    FROM call_connected cc
    JOIN users u ON cc.user_id = u.id
    WHERE cc.status = 'request' AND cc.user_id != ?
    AND cc.created_at > DATE_SUB(NOW(), INTERVAL 5 MINUTE)
  `;
  
  const params = [user_id];
  
  // Only filter by gender, ignore location since it's always null
  if (filter_type === 'male') query += ` AND u.gender = 'male'`;
  else if (filter_type === 'female') query += ` AND u.gender = 'female'`;
  // 'all' filter matches any gender
  
  query += ` ORDER BY cc.created_at ASC LIMIT 1`;
  
  const [rows] = await pool.query(query, params);
  return rows[0] || null;
},

createMatchedCall: async ({ user1_id, user2_id, filter_type }) => {

     const call_id = uuidv4();
    await pool.query(
    `UPDATE call_connected SET status = 'connected',call_id= ?

     WHERE user_id = ? AND status = 'request'

     ORDER BY created_at DESC LIMIT 1`,

    [call_id,user1_id]

  );

  // Update user2's record to connected
  await pool.query(

    `UPDATE call_connected SET status = 'connected' , call_id= ?

     WHERE user_id = ? AND status = 'request'

     ORDER BY created_at DESC LIMIT 1`,

    [call_id,user2_id]

  );
  await pool.query(
    `UPDATE users 
     SET last_call_match = NOW()
     WHERE id IN (?, ?)`,
    [user1_id, user2_id]
  );

  const [rows] = await pool.query(

    `SELECT * FROM call_connected

     WHERE user_id = ? AND status = 'connected' AND call_id= ?

     ORDER BY created_at DESC LIMIT 1`,

    [user1_id,call_id]

  );
   return rows[0];

},

  updateCallStatus: async ({ call_id, status }) => {
    await pool.query(`UPDATE call_connected SET status = ? WHERE call_id = ?`, [status, call_id]);
    const [call] = await pool.query(`SELECT * FROM call_connected WHERE call_id = ?`, [call_id]);
    return call[0];
  },

  getCallById: async (call_id) => {
    const [rows] = await pool.query(
      `SELECT cc.*, u.name, u.avatar_url FROM call_connected cc JOIN users u ON cc.user_id = u.id WHERE cc.call_id = ?`,
      [call_id]
    );
    return rows[0] || null;
  },

  isUserInActiveCall: async (user_id) => {
    const [rows] = await pool.query(
      `SELECT id FROM call_connected WHERE user_id = ? AND status IN ('request', 'connected') LIMIT 1`,
      [user_id]
    );
    return rows.length > 0;
  },

  cleanupOldRequests: async () => {
    await pool.query(`UPDATE call_connected SET status = 'ended' WHERE status = 'request' AND created_at < DATE_SUB(NOW(), INTERVAL 5 MINUTE)`);
  },
  endConnectedCalls: async (user_id, opponent_user_id) => {
    const sql = `
      UPDATE call_connected 
      SET status = 'ended'
      WHERE status = 'connected' 
      AND user_id IN (?, ?)
    `;
    const [result] = await pool.query(sql, [user_id, opponent_user_id]);
    return result.affectedRows;
  },

  /** End pending request call for a user */
  endPendingRequest: async (user_id) => {
    const sql = `
      UPDATE call_connected 
      SET status = 'ended' 
      WHERE user_id = ? 
      AND status = 'request'
    `;
    const [result] = await pool.query(sql, [user_id]);
    return result.affectedRows;
  }
};