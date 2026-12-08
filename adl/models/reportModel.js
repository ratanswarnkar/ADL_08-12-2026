import db from "../config/db.js";

// ✅ Create Report
export const createReport = async (data) => {
  const { user_id, type, message, image } = data;

  const [result] = await db.query(
    `INSERT INTO reports (user_id, type, message, image)
     VALUES (?, ?, ?, ?)`,
    [user_id, type, message, image || null]
  );

  return result;
};

// ✅ Get User Reports
export const getUserReports = async (user_id) => {
  const [rows] = await db.query(
    `SELECT * FROM reports WHERE user_id = ? ORDER BY id DESC`,
    [user_id]
  );
  return rows;
};

// ✅ Admin: All Reports
export const getAllReports = async () => {
  const [rows] = await db.query(
    `SELECT * FROM reports ORDER BY id DESC`
  );
  return rows;
};

// ✅ Admin: Reply
export const replyReport = async (id, reply, status) => {
  const [result] = await db.query(
    `UPDATE reports 
     SET admin_reply = ?, status = ?
     WHERE id = ?`,
    [reply, status, id]
  );
  return result;
};