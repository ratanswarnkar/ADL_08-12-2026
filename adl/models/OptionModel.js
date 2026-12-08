import pool from "../config/db.js";

export const OptionModel = {
//   getOptions(questionIds) {
//     return pool.query(
//       `SELECT * FROM question_options WHERE question_id IN (?) ORDER BY position`,
//       [questionIds]
//     );
//   },
//   async getOptions(questionIds) {
//     const placeholders = questionIds.map(() => "?").join(",");

//     return pool.query(
//       `SELECT * FROM question_options WHERE question_id IN (${placeholders}) ORDER BY question_id, position`,
//       questionIds
//     );
//   },
async getOptions(questionIds) {
  const [rows] = await pool.query(
    `SELECT * FROM question_options WHERE question_id IN (?) ORDER BY position`,
    [questionIds]
  );
  return rows;
},


  getOptionsByIds(optionIds) {
    return pool.query(
      `SELECT * FROM question_options WHERE id IN (?)`,
      [optionIds]
    );
  }
};
