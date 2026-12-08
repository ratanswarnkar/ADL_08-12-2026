import pool from "../../config/db.js";

const InterestModel = {

  async getAll() {
    const [rows] = await pool.query(
      `SELECT * FROM interests WHERE is_deleted = 0 ORDER BY id DESC`
    );
    return rows;
  },

  async getById(id) {
    const [[row]] = await pool.query(
      `SELECT * FROM interests WHERE id = ? AND is_deleted = 0`,
      [id]
    );
    return row;
  },

  async create(data) {
    const { interest_name } = data;
    return pool.query(
      `INSERT INTO interests (interest_name) VALUES (?)`,
      [interest_name]
    );
  },

async update(id, data) {
  const { interest_name, status } = data;

  return pool.query(
    `UPDATE interests
     SET interest_name = ?, status = ?
     WHERE id = ? AND is_deleted = 0`,
    [interest_name, status, id]
  );
},

  async softDelete(id) {
    return pool.query(
      `UPDATE interests SET is_deleted = 1 WHERE id = ?`,
      [id]
    );
  }
  
};

export default InterestModel;
