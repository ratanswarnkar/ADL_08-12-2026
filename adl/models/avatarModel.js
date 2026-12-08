import pool from "../config/db.js";

    export const insertAvatar = async (avatar_url) => {
      const sql = `
        INSERT INTO avatars (avatar_url)
        VALUES (?)
      `;
      const [result] = await pool.query(sql, [ avatar_url]);
      return result.insertId;
    };
    export const getAvatars = async () => {
      try {
        const [rows] = await pool.query("SELECT * FROM avatars WHERE type='male'");
        return rows;
      } catch (error) {
        console.error("getAvatars Error:", error);
        throw error;
      }
    };
    export const getfemaleAvatars = async () => {
      try {
        const [rows] = await pool.query("SELECT * FROM avatars WHERE type='female'");
        return rows;
      } catch (error) {
        console.error("getAvatars Error:", error);
        throw error;
      }
    };
    
     export const getsplashImg = async () => {
      try {
        const [rows] = await pool.query("SELECT * FROM splashImages WHERE status=1");
        return rows;
      } catch (error) {
        console.error("get splash Error:", error);
        throw error;
      }
    };
