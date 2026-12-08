
import pool from "../config/db.js";

export const VoiceQuestionModel = {
  async getVoiceQuestion() {
      const [rows] = await pool.query(
        `SELECT * FROM voice_test_question WHERE status=?`,
        [1]
      );
      return rows;
    },
}
