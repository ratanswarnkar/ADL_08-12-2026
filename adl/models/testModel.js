import pool from "../config/db.js";

export const TestModel = {
  // Get single test by ID
async getTest(testId) {
  const [rows] = await pool.query(
    "SELECT * FROM personality_tests WHERE id = ?",
    [testId]
  );
  return rows[0]; // return single row
},
  // Get all active tests
  async getAllTests() {
    const [rows] = await pool.query(
      "SELECT * FROM personality_tests WHERE status = 1"
    );
    return rows;
  },
};

