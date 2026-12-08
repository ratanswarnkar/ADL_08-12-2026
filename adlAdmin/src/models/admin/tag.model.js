import db from "../../config/db.js";

class Tag {

  static async getAll(query = {}) {

    let sql = "SELECT * FROM admin_tags WHERE 1=1";
    const params = [];

    if (query.search) {
      sql += " AND name LIKE ?";
      params.push(`%${query.search}%`);
    }

    if (query.status !== undefined && query.status !== "") {
      sql += " AND status = ?";
      params.push(query.status);
    }

    sql += " ORDER BY id DESC";

    // Get total count
    const countSql = sql.replace(/SELECT \*/g, 'SELECT COUNT(*) as total');
    const [[{total}]] = await db.query(countSql, params);

    // Get paginated results
    if (query.limit && query.offset !== undefined) {
      sql += " LIMIT ? OFFSET ?";
      params.push(query.limit, query.offset);
    }

    const [rows] = await db.query(sql, params);

    return { rows, total };
  }


  static async create(data) {

    const [result] = await db.query(
      `INSERT INTO admin_tags  (name, description, icon, status)
       VALUES (?, ?, ?, ?)`,
      [
        data.name,
        data.description,
        data.icon,
        data.status
      ]
    );

    return result;
  }


  static async getById(id) {

    const [rows] = await db.query(
      "SELECT * FROM admin_tags  WHERE id = ?",
      [id]
    );

    return rows[0];
  }


  static async update(id, data) {

    await db.query(
      `UPDATE admin_tags 
       SET name=?, description=?, icon=?, status=?
       WHERE id=?`,
      [
        data.name,
        data.description,
        data.icon,
        data.status,
        id
      ]
    );

  }


  static async updateStatus(id, status) {

    await db.query(
      "UPDATE admin_tags  SET status=? WHERE id=?",
      [status, id]
    );

  }


  static async delete(id) {

    await db.query(
      "DELETE FROM admin_tags  WHERE id=?",
      [id]
    );

  }
  static async assignTag(user_id, tag_id, valid_days, admin_id) {

  // 1️⃣ Check existing tag
  const [rows] = await db.query(
    `SELECT * FROM user_tags 
     WHERE user_id = ? AND tag_id = ?
     ORDER BY id DESC LIMIT 1`,
    [user_id, tag_id]
  );

  if (rows.length > 0) {

    const tag = rows[0];

    // 2️⃣ Check if still valid
    const [validCheck] = await db.query(
      `SELECT 
        CASE 
          WHEN DATE_ADD(created_at, INTERVAL valid_days DAY) >= NOW() 
          THEN 1 ELSE 0 
        END AS is_valid
       FROM user_tags
       WHERE id = ?`,
      [tag.id]
    );

    if (validCheck[0].is_valid === 1) {
      // ❌ Already active
      return { success: false, message: "Tag already assigned & active" };
    }

    // 3️⃣ Expired → Update existing record
    await db.query(
      `UPDATE user_tags 
       SET valid_days = ?, 
           created_at = NOW(),
           assigned_by = ?
       WHERE id = ?`,
      [valid_days, admin_id, tag.id]
    );

    return { success: true, message: "Tag reassigned (updated)" };

  }

  // 4️⃣ No record → Fresh insert
  await db.query(
    `INSERT INTO user_tags 
     (user_id, tag_id, valid_days, assigned_by, created_at)
     VALUES (?, ?, ?, ?, NOW())`,
    [user_id, tag_id, valid_days, admin_id]
  );

  return { success: true, message: "Tag assigned successfully" };

}


  static async removeTag(user_id, tag_id) {

    await db.query(
      "DELETE FROM user_tags WHERE user_id=? AND tag_id=?",
      [user_id, tag_id]
    );

  }


  static async getUserTags(user_id) {

    const [rows] = await db.query(
      `SELECT t.*
       FROM user_tags ut
       JOIN admin_tags t ON t.id = ut.tag_id
       WHERE ut.user_id = ?`,
      [user_id]
    );

    return rows;

  }
   static async getAllActive() {

    const [rows] = await db.query(`
      SELECT *
      FROM admin_tags
      WHERE status = 1 AND is_deleted=0
      ORDER BY name ASC
    `);

    return rows;

  }
  static async getById(id){

    const [rows] = await db.query(
      "SELECT * FROM admin_tags WHERE id=?",
      [id]
    );

    return rows[0];

  }
}

export default Tag;