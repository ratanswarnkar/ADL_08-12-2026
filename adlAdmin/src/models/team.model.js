import pool from "../config/db.js";

const TeamModel = {

  /* ======================
     GET ALL TEAM MEMBERS
  ====================== */
  async getAll(filters = {}) {

    let sql = `
      SELECT 
        id,
        name,
        email,
        role,
        status,
        created_at
      FROM admins
      WHERE 1=1`;
    const params = [];

    if (filters.search) {
      sql += ` AND (name LIKE ? OR email LIKE ?)`;
      params.push(`%${filters.search}%`, `%${filters.search}%`);
    }

    sql += ` ORDER BY id DESC`;

    // Get total count
    const countSql = sql.replace(/SELECT.*?FROM/, 'SELECT COUNT(*) as total FROM');
    const [[{total}]] = await pool.query(countSql, params);

    // Get paginated results
    if (filters.limit && filters.offset !== undefined) {
      sql += ` LIMIT ? OFFSET ?`;
      params.push(filters.limit, filters.offset);
    }

    const [rows] = await pool.query(sql, params);

    return { rows, total };
  },


  /* ======================
     CREATE TEAM MEMBER
  ====================== */
  async create(data) {

    await pool.query(`
      INSERT INTO admins
      (name, email, password, role, status)
      VALUES (?, ?, ?, ?, 1)
    `, [
      data.name,
      data.email,
      data.password,
      data.role
    ]);

  },


  /* ======================
     DELETE TEAM MEMBER
  ====================== */
  async delete(id) {

    await pool.query(`
      DELETE FROM admins
      WHERE id = ?
    `, [id]);

  }

};

export default TeamModel;