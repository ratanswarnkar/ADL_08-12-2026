import db from "../config/db.js";

export const countryModel = {
  async getcountry() {
    const [rows] = await db.query(
      "SELECT *  FROM country"
    );
    return rows;
  }
};
