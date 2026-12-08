import db from "../config/db.js";

export const educationModel = {
  async education() {
    const [rows] = await db.query(
      "SELECT *  FROM education WHERE status=1"
    );
    return rows;
  }
};
