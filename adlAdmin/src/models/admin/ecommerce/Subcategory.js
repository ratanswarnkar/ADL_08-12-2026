import db from '../../../config/db.js';

const Subcategory = {

  // ✅ GET ALL
  getAll: async () => {
    const [rows] = await db.query(`
      SELECT 
        s.*, 
        c.name AS category_name
      FROM product_subcategories s
      LEFT JOIN product_categories c ON c.id = s.category_id
      ORDER BY s.id DESC
    `);
    return rows;
  },

  // ✅ GET BY ID
  getById: async (id) => {
    const [rows] = await db.query(
      `SELECT * FROM product_subcategories WHERE id = ?`,
      [id]
    );
    return rows[0];
  },

  // ✅ CREATE
  create: async (data) => {
    const { category_id, name, slug, image, status } = data;

    const [result] = await db.query(`
      INSERT INTO product_subcategories
      (category_id, name, slug, image, status, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, NOW(), NOW())
    `, [category_id, name, slug, image, status]);

    return result;
  },

  // ✅ UPDATE
  update: async (id, data) => {
    const { category_id, name, slug, image, status } = data;

    const [result] = await db.query(`
      UPDATE product_subcategories
      SET category_id=?, name=?, slug=?, image=?, status=?
      WHERE id=?
    `, [category_id, name, slug, image, status, id]);

    return result;
  },

  // ✅ DELETE
  delete: async (id) => {
    const [result] = await db.query(
      `DELETE FROM product_subcategories WHERE id=?`,
      [id]
    );
    return result;
  }

};

export default Subcategory;