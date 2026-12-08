import pool from "../config/db.js";

export const ResponseModel = {
  saveResponses(userId, testId, answers) {
    return Promise.all(
      answers.map((a) =>
        pool.query(
          `INSERT INTO user_responses (user_id, test_id, question_id, option_id) VALUES (?,?,?,?)`,
          [userId, testId, a.question_id, a.option_id]
        )
      )
    );
  },

  saveResult(userId, testId, data) {
    return pool.query(
      `INSERT INTO test_results (user_id, test_id, result_data) VALUES (?,?,?)`,
      [userId, testId, JSON.stringify(data)]
    );
  },
  
  async getResultsWithTest(userId) {
  const [rows] = await pool.query(
    `SELECT tr.*, pt.title, pt.description,pt.image
     FROM test_results tr
     JOIN personality_tests pt ON pt.id = tr.test_id
     WHERE tr.user_id = ?
     ORDER BY tr.created_at DESC`,
    [userId]
  );
   return rows;
}

};
