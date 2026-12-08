import pool from "../../config/db.js";

class RoomGiftSubcategoryModel {

  /* 🔹 Get Subcategories With Search + Pagination */
  static async getAll({ search = "", category_id = "", limit = 10, offset = 0 }) {

    let where = "WHERE s.is_deleted = 0";
    let params = [];

    if (search) {
      where += " AND s.name LIKE ?";
      params.push(`%${search}%`);
    }

    if (category_id) {
      where += " AND s.category_id = ?";
      params.push(category_id);
    }

    // Count
    const [[countRow]] = await pool.query(
      `SELECT COUNT(*) as total
       FROM room_gift_subcategories s
       ${where}`,
      params
    );

    // Data
    const [rows] = await pool.query(
      `SELECT s.*, c.name AS category_name
       FROM room_gift_subcategories s
       JOIN room_gift_categories c ON c.id = s.category_id
       ${where}
       ORDER BY s.id DESC
       LIMIT ? OFFSET ?`,
      [...params, Number(limit), Number(offset)]
    );

    return {
      total: countRow.total,
      data: rows
    };
  }

  /* 🔹 Update Status */
  static async updateStatus(id, status) {
    const [result] = await pool.query(
      `UPDATE room_gift_subcategories
       SET status = ?
       WHERE id = ? AND is_deleted = 0`,
      [status, id]
    );

    return result.affectedRows > 0;
  }

  /* 🔹 Soft Delete */
  static async softDelete(id) {
    const [result] = await pool.query(
      `UPDATE room_gift_subcategories
       SET is_deleted = 1
       WHERE id = ?`,
      [id]
    );

    return result.affectedRows > 0;
  }

}

export default RoomGiftSubcategoryModel;