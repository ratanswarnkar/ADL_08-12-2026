import db from '../../../config/db.js';

const Category = {

  // 👉 Get all
  async getAll() {
    const [rows] = await db.query(
      "SELECT * FROM product_categories ORDER BY id DESC"
    );
    return rows;
  },
  async getSubcategories () {
  const [rows] = await db.query(`
    SELECT 
      s.*, 
      c.name AS category_name
    FROM subcategories s
    LEFT JOIN categories c ON c.id = s.category_id
    ORDER BY s.id DESC
  `);

  return rows;
},

  // 👉 Get by ID
  async getById(id) {
    const [rows] = await db.query(
      "SELECT * FROM product_categories WHERE id = ?",
      [id]
    );
    return rows[0];
  },

  // 👉 Create
  async create(data) {
    const { name, slug, image, status } = data;

    const [result] = await db.query(
      `INSERT INTO product_categories 
      (name, slug, image, status, created_at, updated_at) 
      VALUES (?, ?, ?, ?, NOW(), NOW())`,
      [name, slug, image, status]
    );

    return result;
  },

  // 👉 Update
  async update(id, data) {
    const { name, slug, image, status } = data;

    const [result] = await db.query(
      `UPDATE product_categories 
       SET name=?, slug=?, image=?, status=?, updated_at=NOW() 
       WHERE id=?`,
      [name, slug, image, status, id]
    );

    return result;
  },

  // 👉 Delete
  async delete(id) {
    const [result] = await db.query(
      "DELETE FROM product_categories WHERE id = ?",
      [id]
    );
    return result;
  }

};

export default Category;