import db from "../config/db.js";

export const languageModel = {
  async languages() {
    const [rows] = await db.query(
      "SELECT *  FROM spoken_languages WHERE status=1"
    );
    return rows;
  }
};
