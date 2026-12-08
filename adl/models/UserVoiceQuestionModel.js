import pool from "../config/db.js";

export const UserVoiceQuestionModel = {
 async InsertUserQuestionOption(questionId,preferredAnswer,userId,voiceUrl) {
  const [rows] = await pool.query(
    `INSERT INTO user_voice_question (question_id, question_option_id, user_id, voice_url) VALUE(?,?,?,?)`,
    [questionId,preferredAnswer,userId,voiceUrl]
      );
      return true;
  },
   async getRandomUsersWithQuestions(limit = 10,userId) {
           const sql = `
          SELECT 
            u.id AS user_id,
            u.name,
            u.gender,
            u.rashi,
            u.age,
            u.avatar_url AS avatar,
            q.id AS question_id,
            q.question,
            uvq.question_option_id,
            uvq.voice_url,
            uvq.status,
            uvq.created_at
          FROM users u
          INNER JOIN user_voice_question uvq ON uvq.user_id = u.id
          INNER JOIN voice_test_question q ON q.id = uvq.question_id
          WHERE uvq.status = 1
            AND u.id != ?
            AND uvq.id >= (
              SELECT FLOOR(RAND() * (SELECT MAX(id) FROM user_voice_question))
            )
          LIMIT ?
        `;
        
        const [rows] = await pool.query(sql, [userId, limit]);
        return rows;
  },
  async getUsersWithQuestionsByUserId(userId) {
  const sql = `
    SELECT 
      u.id AS user_id,
      u.name,
      u.gender,
      u.avatar_url AS avatar,
      q.id AS question_id,
      q.question,
      uvq.question_option_id,
      uvq.voice_url,
      uvq.status,
      uvq.created_at
    FROM users u
    JOIN user_voice_question uvq 
      ON uvq.user_id = u.id
    JOIN voice_test_question q 
      ON q.id = uvq.question_id
    WHERE uvq.status = 1
      AND u.id = ?
    ORDER BY uvq.created_at DESC
  `;

  const [rows] = await pool.query(sql, [userId]);
  return rows;
}

}