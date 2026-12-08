import db from "../config/db.js";

export async function sendFriendRequest(user_id, friend_id) {
  const sql = `
    INSERT INTO friends (user_id, friend_id, status)
    VALUES (?, ?, 'accepted')
    ON DUPLICATE KEY UPDATE status = 'accepted'
  `;
  const [result] = await db.query(sql, [user_id, friend_id]);
  return result;
}
export async function getFriendListWithUserDetails(user_id) {
  const sql = `
    SELECT DISTINCT
      u.id,
      u.name,
      u.age,
      u.gender,
      u.username,
      u.avatar_url
    FROM friends f
    INNER JOIN users u 
      ON u.id = CASE
        WHEN f.user_id = ? THEN f.friend_id
        ELSE f.user_id
      END
    WHERE 
      (f.user_id = ? OR f.friend_id = ?)
      AND f.status = 'accepted'
      AND u.id != ?
  `;

  const [rows] = await db.query(sql, [
    user_id,
    user_id,
    user_id,
    user_id
  ]);

  return rows;
}
 