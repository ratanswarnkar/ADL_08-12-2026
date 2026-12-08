import pool from "../../config/db.js";
import slugify from "slugify";

const EducationModel = {

  async create({ name, status }) {
    const slug = slugify(name, { lower: true, strict: true });

    return pool.query(
      `INSERT INTO education (name, slug, status)
       VALUES (?, ?, ?)`,
      [name, slug, status]
    );
  },

  async getById(id) {
    const [[row]] = await pool.query(
      `SELECT * FROM education WHERE id = ? AND is_deleted = 0`,
      [id]
    );
    return row;
  },

  async update(id, { name, status }) {
    const slug = slugify(name, { lower: true, strict: true });

    return pool.query(
      `UPDATE education
       SET name = ?, slug = ?, status = ?
       WHERE id = ?`,
      [name, slug, status, id]
    );
  },

  async softDelete(id) {
    return pool.query(
      `UPDATE education SET is_deleted = 1 WHERE id = ?`,
      [id]
    );
  }

};

export default EducationModel;
