import pool from "../config/db.js";
 export const insertAnswer = async (user_id, question, answers) => {
  const sql = `
    INSERT INTO user_questions (user_id, question, answer)
    VALUES (?, ?, ?)
  `;
 
  const [result] = await pool.query(sql, [user_id, question, answers]);
  return result.insertId;
};
 export const updateAnswer = async (id, user_id, question, answers) => {
  const sql = `
    UPDATE user_questions 
    SET question = ?, answer = ?
    WHERE id = ? AND user_id = ?
  `;
  const [result] = await pool.query(sql, [question, answers, id, user_id]);
  return result;
};
 export const getAnswersByUserId = async (user_id) => {
  const [rows] = await pool.query(
    "SELECT * FROM user_questions WHERE user_id = ? ORDER BY id ASC",
    [user_id]
  );
  return rows;
};

 export const getAnswersByUserIdQuestion = async (user_id, question) => {
  const [rows] = await pool.query(
    "SELECT id FROM user_questions WHERE user_id = ? AND question = ? LIMIT 1",
    [user_id, question]
  );
  return rows.length > 0 ? rows[0].id : null;
};
