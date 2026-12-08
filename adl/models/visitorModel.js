import db from "../config/db.js";

export const addVisitorService = async (user_id, visitor_id) => {
  if (user_id === visitor_id) return; // prevent self visit

  // Insert OR update last_visited
  const sql = `
    INSERT INTO visitors (user_id, visitor_id)
    VALUES (?, ?)
    ON DUPLICATE KEY UPDATE last_visited = NOW()
  `;

  await db.query(sql, [user_id, visitor_id]);

  return true;
};

export const getVisitorsService = async (user_id) => {
  const [rows] = await db.query(
    `SELECT 
        v.visitor_id,
        u.username,
        u.avatar_url,
        v.last_visited
     FROM visitors v
     JOIN users u ON v.user_id = u.id
     WHERE v.visitor_id = ?
     ORDER BY v.last_visited DESC`,
    [user_id]
  );

  return rows;
};

export const getVisitorCountService = async (user_id) => {
  const [[result]] = await db.query(
    `SELECT COUNT(*) AS total_visitors 
     FROM visitors 
     WHERE visitor_id = ?`,
    [user_id]
  );

  return result.total_visitors;
};
