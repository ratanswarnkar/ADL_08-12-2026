import db from "../config/db.js";

class Tag {

  static async getAll(query) {

    let sql = "SELECT * FROM admin_tags  WHERE 1=1";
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

    const [rows] = await db.query(sql, params);

    return rows;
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