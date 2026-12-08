import db from "../../config/db.js";
class FamilyRulesModel {

  static async getAll() {
    const [rows] = await db.query(
      `SELECT * FROM family_rules ORDER BY sort_order ASC`
    );
    return rows;
  }

  static async getById(id) {
    const [rows] = await db.query(
      `SELECT * FROM family_rules WHERE id = ?`,
      [id]
    );
    return rows[0];
  }

  static async create(data) {
    await db.query(
      `INSERT INTO family_rules (title, description, sort_order)
       VALUES (?,?,?)`,
      [data.title, data.description, data.sort_order]
    );
  }

  static async updateRule(id, data) {
    await db.query(
      `UPDATE family_rules 
       SET title=?, description=?, sort_order=? 
       WHERE id=?`,
      [data.title, data.description, data.sort_order, id]
    );
  }

  static async delete(id) {
    await db.query(
      `DELETE FROM family_rules WHERE id=?`,
      [id]
    );
  }
}

// export default FamilyModel;
export default  FamilyRulesModel;