import db from "../config/db.js";

export const occupationsModel = {
  async occupations() {
    const [rows] = await db.query(
      "SELECT *  FROM occupations "
    );
    return rows;
  }
};
