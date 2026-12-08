import pool from "../config/db.js";

export const UserVoiceMatchStore = async (user_id, match_user_id, status) => {
  const sql = `
    INSERT INTO user_voice_matches (user_id, matched_user_id, match_status)
    VALUES (?, ?, ?)
  `;

  const [result] = await pool.query(sql, [user_id, match_user_id, status]);
  return result.insertId;
};
export const checkMutualLike = async (user_id, match_user_id)=> {
  const sql = `
    SELECT COUNT(*) AS total
    FROM user_voice_match
    WHERE 
      (user_id = ? AND match_user_id = ? AND status = 'like')
      OR
      (user_id = ? AND match_user_id = ? AND status = 'like')
  `;

  const [rows] = await db.query(sql, [
    user_id, match_user_id,
    match_user_id, user_id
  ]);

  return rows[0].total === 2; // BOTH liked each other
};


