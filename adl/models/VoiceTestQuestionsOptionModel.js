
import pool from "../config/db.js";

export const VoiceTestQuestionsOptionModel = {
  async getVoiceQuestionOption() {
      const [rows] = await pool.query(
        `SELECT * FROM voice_test_question_option WHERE status=?`,
        [1]
      );
      return rows;
    },
}
