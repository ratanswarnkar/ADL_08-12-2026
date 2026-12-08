// models/searchModel.js
import pool from "../config/db.js";

/**
 * Step 1: Search users
 */
export const searchUsers = async (search) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM users
    WHERE name LIKE ?
       OR room_code LIKE ?  OR userid LIKE ?
    `,
    [`%${search}%`, `%${search}%`,`%${search}%`]
  );
  return rows; // array
};

/**
 * Step 2: Get rooms by user ids
 */
export const getRoomsByUserIds = async (search) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM rooms
        WHERE title LIKE ?
       OR room_code LIKE ?
    `,
    [`%${search}%`, `%${search}%`]
  );

  return rows; // array
};
