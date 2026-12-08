import pool from "../config/db.js";

export const saveUserSpecis = async (data) => {
  const {
    user_id,
    education,
    school,
    occupation,
    spoken_language,
    about_me
  } = data;

  // 1️⃣ Create dynamic fields only for provided values
  const fields = [];
  const params = [];

  if (education !== undefined) {
    fields.push("education = ?");
    params.push(education || null);
  }

  if (school !== undefined) {
    fields.push("school = ?");
    params.push(school || null);
  }

  if (occupation !== undefined) {
    fields.push("occupation = ?");
    params.push(occupation || null);
  }

  if (spoken_language !== undefined) {
    const spokenLangFormat = Array.isArray(spoken_language)
      ? spoken_language.join(",")
      : spoken_language;
    fields.push("spoken_language = ?");
    params.push(spokenLangFormat || null);
  }

  if (about_me !== undefined) {
    fields.push("about_me = ?");
    params.push(about_me || null);
  }

  // ❗ No data to update
  if (fields.length === 0) {
    return { updated: false };
  }

  // ADD WHERE CONDITION
  const sql = `
    UPDATE user_specis 
    SET ${fields.join(", ")}
    WHERE user_id = ?
  `;
  
  params.push(user_id);

  const [result] = await pool.query(sql, params);

  // 2️⃣ INSERT if row does not exist
  if (result.affectedRows === 0) {
    const insertSql = `
      INSERT INTO user_specis (user_id, ${fields.map(f => f.split("=")[0]).join(", ")})
      VALUES (${["?"].concat(fields.map(() => "?")).join(", ")})
    `;

    const insertParams = [user_id, ...params.slice(0, -1)];

    const [insertResult] = await pool.query(insertSql, insertParams);
    return insertResult;
  }

  return result;
};

 export const getUserSpecis = async (user_id) => {
  const [rows] = await pool.query(
    "SELECT * FROM user_specis WHERE user_id = ? ORDER BY id ASC",
    [user_id]
  );
   return rows.length > 0 ? rows[0] : null;
};
 
