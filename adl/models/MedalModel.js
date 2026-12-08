import pool from "../config/db.js";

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

    let sql = `SELECT * FROM medals WHERE is_deleted= 0`;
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

    const [rows] = await pool.query(sql, params);

    return rows;
  }


  /* GET BY ID */
  static async getById(id) {

    const [rows] = await pool.query(
      `SELECT * FROM medals WHERE id = ?`,
      [id]
    );

    return rows[0];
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
  static async assignMedal(user_id, medal_id){

    await pool.query(`
      INSERT INTO user_medals (user_id, medal_id)
      VALUES (?,?)
    `,[user_id,medal_id]);

  }
  static async removeMedal(user_id, medal_id){

    await pool.query(`
      DELETE FROM user_medals
      WHERE user_id=? AND medal_id=?
    `,[user_id,medal_id]);

  }

    
    

}

export default Medal;