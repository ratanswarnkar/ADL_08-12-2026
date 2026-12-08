import pool from "../config/db.js";

export const QuestionModel = {
  async getQuestions(testId) {
    // Since test_id column doesn't exist, return all questions
    // The controller can filter if needed
    const sql = `SELECT q.* FROM profile_questions q ORDER BY q.id`;
    const [rows] = await pool.query(sql);
    return rows;
  }
};

export const getQuestionsWithOptions = async () => {
  const sql = `
    SELECT q.id AS question_id, q.question, o.id AS option_id, o.option_text, o.sort_order
    FROM profile_questions q
    LEFT JOIN profile_question_options o ON q.id = o.question_id
    ORDER BY q.id, o.sort_order
  `;

  const [rows] = await pool.query(sql);

  const data = [];
  const map = new Map();

  rows.forEach(row => {
    if (!map.has(row.question_id)) {
      map.set(row.question_id, {
        question_id: row.question_id,
        question: row.question,
        options: []
      });
      data.push(map.get(row.question_id));
    }

    if (row.option_id) {
      map.get(row.question_id).options.push({
        option_id: row.option_id,
        option_text: row.option_text,
        sort_order: row.sort_order
      });
    }
  });

  return data;
};
