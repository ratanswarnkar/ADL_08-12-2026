import db from "../config/db.js";

export const InterestModel = {
  async getActiveInterests() {
    const [rows] = await db.query(
      "SELECT id, interest_name  FROM interests WHERE status = 1 ORDER BY interest_name ASC"
    );
    return rows;
  }
};
