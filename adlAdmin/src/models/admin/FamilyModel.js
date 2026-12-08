import db from "../../config/db.js";

class FamilyModel {

 static async getFamilyList({search,status,limit,offset}) {

  let sql = `
    SELECT 
      f.*,
      u.name AS owner_name
    FROM families f
    LEFT JOIN users u ON u.id = f.head_id
    WHERE 1=1
  `;

  const params = [];

  if (search) {
    sql += " AND f.name LIKE ?";
    params.push(`%${search}%`);
  }

  if (status) {
    sql += " AND f.status=?";
    params.push(status);
  }

  sql += " ORDER BY f.id DESC LIMIT ? OFFSET ?";
  params.push(limit, offset);

  const [rows] = await db.query(sql, params);

  return rows;

}
 static async countFamilies({search,status}) {

  let sql = `SELECT COUNT(*) AS total FROM families WHERE 1=1`;
  const params = [];

  if (search) {
    sql += " AND name LIKE ?";
    params.push(`%${search}%`);
  }

  if (status) {
    sql += " AND status=?";
    params.push(status);
  }

  const [rows] = await db.query(sql, params);

  return rows[0].total;

}
 static async updateFamilyStatus(id,status){

  await db.query(
    `UPDATE families SET status=? WHERE id=?`,
    [status,id]
  );

}
 static async deleteFamily(id){

  await db.query(
    `DELETE FROM families WHERE id=?`,
    [id]
  );

}
 static async getFamilyById(id){

  const [rows] = await db.query(
    `SELECT * FROM families WHERE id=?`,
    [id]
  );

  return rows[0];

}
 static async getFamilyMembers(family_id){
    const [rows] = await db.query(
    `SELECT 
      fm.user_id,
      fm.role,
      u.name,
      u.avatar_url
        FROM family_members fm
        JOIN users u ON u.id=fm.user_id
        WHERE fm.family_id=?`,
        [family_id]
        );
    return rows;
   }
  static async getAllLevels() {

    const [rows] = await db.query(`
      SELECT id, level, required_exp, max_members, created_at
      FROM family_levels
      ORDER BY level ASC
    `);

    return rows;

  }
  static async createLevel({ level, required_exp, max_members }) {

    await db.query(`
      INSERT INTO family_levels
      (level, required_exp, max_members)
      VALUES (?, ?, ?)
    `, [level, required_exp, max_members]);

  }
  static async updateLevel({ id, level, required_exp, max_members }) {

    await db.query(`
      UPDATE family_levels
      SET level = ?, required_exp = ?, max_members = ?
      WHERE id = ?
    `, [level, required_exp, max_members, id]);

  }
  static async deleteLevel(id) {

    await db.query(`
      DELETE FROM family_levels
      WHERE id = ?
    `, [id]);

  }
   static async getExpLogs(limit = 50, offset = 0) {

    const [rows] = await db.query(`
      SELECT 
        l.id,
        f.name AS family_name,
        us.name AS sender_name,
        ur.name AS receiver_name,
        l.gift_coin,
        l.exp_points,
        l.created_at
      FROM family_exp_logs l
      LEFT JOIN families f ON f.id = l.family_id
      LEFT JOIN users us ON us.id = l.sender_id
      LEFT JOIN users ur ON ur.id = l.receiver_id
      ORDER BY l.id DESC
      LIMIT ? OFFSET ?
    `,[limit,offset]);

    return rows;

  }


  // Count logs
  static async countLogs(){

    const [rows] = await db.query(`
      SELECT COUNT(*) AS total
      FROM family_exp_logs
    `);

    return rows[0].total;

  }


}
export default FamilyModel;