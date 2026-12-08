import pool from "../../config/db.js";

class Medal {

  /* CREATE MEDAL */
  static async create(data) {

    const sql = `
      INSERT INTO medals
      (name, description, icon, status)
      VALUES (?, ?, ?, ?)
    `;

    const [result] = await pool.query(sql, [
      data.name,
      data.description,
      data.icon,
      data.status
    ]);

    return result;
  }


  /* GET ALL MEDALS */
  static async getAll(filters = {}) {

    let sql = `SELECT * FROM medals WHERE is_deleted = 0`;
    const params = [];

    if (filters.search) {
      sql += ` AND name LIKE ?`;
      params.push(`%${filters.search}%`);
    }

    if (filters.status !== undefined && filters.status !== "") {
      sql += ` AND status = ?`;
      params.push(filters.status);
    }

    sql += ` ORDER BY id DESC`;

    // Get total count
    const countSql = sql.replace(/SELECT \*/g, 'SELECT COUNT(*) as total');
    const [[{total}]] = await pool.query(countSql, params);

    // Get paginated results
    if (filters.limit && filters.offset !== undefined) {
      sql += ` LIMIT ? OFFSET ?`;
      params.push(filters.limit, filters.offset);
    }

    const [rows] = await pool.query(sql, params);

    return { rows, total };
  }


  /* GET BY ID */
  static async getById(id) {

    const [rows] = await pool.query(
      `SELECT * FROM medals WHERE id = ?`,
      [id]
    );

    return rows[0];
  }


  /* UPDATE MEDAL */
  static async update(id, data) {

    const sql = `
      UPDATE medals
      SET name=?, description=?, icon=?, status=?
      WHERE id=?
    `;

    const [result] = await pool.query(sql, [
      data.name,
      data.description,
      data.icon,
      data.status,
      id
    ]);

    return result;
  }


  /* UPDATE STATUS */
  static async updateStatus(id, status) {

    const [result] = await pool.query(
      `UPDATE medals SET status=? WHERE id=?`,
      [status, id]
    );

    return result;
  }


  /* SOFT DELETE */
  static async delete(id) {

    const [result] = await pool.query(
      `UPDATE medals SET deleted_at=NOW(),is_deleted=1 WHERE id=?`,
      [id]
    );

    return result;
  }
  static async getById(id) {

  const [rows] = await pool.query(
    "SELECT * FROM medals WHERE id = ?",
    [id]
  );

  return rows[0];
}
  static async update(id, data) {
    
      await pool.query(
        `UPDATE medals 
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
  static async getAllActive(){

  const [rows] = await pool.query(
    "SELECT * FROM medals WHERE status=1 ORDER BY id DESC"
  );

  return rows;

}
  static async getUserMedals(user_id){

    const [rows] = await pool.query(`
      SELECT m.*
      FROM user_medals um
      JOIN medals m ON m.id = um.medal_id
      WHERE um.user_id=?
    `,[user_id]);

    return rows;

  }
  static async assignMedal(user_id, medal_id, valid_days, admin_id) {

  const [rows] = await pool.query(
    `SELECT * FROM user_medals 
     WHERE user_id = ? AND medal_id = ?
     ORDER BY id DESC LIMIT 1`,
    [user_id, medal_id]
  );

  if (rows.length > 0) {

    const medal = rows[0];

    const [check] = await pool.query(
      `SELECT 
        CASE 
          WHEN DATE_ADD(created_at, INTERVAL valid_days DAY) >= NOW()
          THEN 1 ELSE 0 
        END AS is_valid
       FROM user_medals WHERE id = ?`,
      [medal.id]
    );

    if (check[0].is_valid === 1) {
      return { success: false, message: "Medal already active" };
    }

    await pool.query(
      `UPDATE user_medals 
       SET valid_days = ?, created_at = NOW(), assigned_by = ?
       WHERE id = ?`,
      [valid_days, admin_id, medal.id]
    );

    return { success: true, message: "Medal reassigned" };

  }

  await pool.query(
    `INSERT INTO user_medals 
     (user_id, medal_id, valid_days, assigned_by, created_at)
     VALUES (?, ?, ?, ?, NOW())`,
    [user_id, medal_id, valid_days, admin_id]
  );

  return { success: true, message: "Medal assigned" };

}
  static async removeMedal(user_id, medal_id){

    await pool.query(`
      DELETE FROM user_medals
      WHERE user_id=? AND medal_id=?
    `,[user_id,medal_id]);

  }

    
    

}

export default Medal;