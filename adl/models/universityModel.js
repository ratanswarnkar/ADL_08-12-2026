 import pool from "../config/db.js";
 export const getUniversity = async () => {
      try {
        const [rows] = await pool.query("SELECT * FROM university");
        return rows;
      } catch (error) {
        console.error("university Error:", error);
        throw error;
      }
    };