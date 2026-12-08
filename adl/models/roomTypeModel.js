import db from "../config/db.js";

export const roomTypeModel = {
  async getroomType() {
    const [rows] = await db.query(
      "SELECT *  FROM roomType WHERE status=1"
    );
    return rows;
  },
   async getroomTheme() {
    const [rows] = await db.query(
      "SELECT *  FROM roomTheme WHERE status=1"
    );
    return rows;
  }
};