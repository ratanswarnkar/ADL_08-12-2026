import db from "../config/db.js";

export const getHomeBanner = async () => {
    const [rows] = await db.query(
      "SELECT *  FROM sliders"
    );
    return rows;
  };

