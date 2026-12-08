import db from "../../config/db.js";

const Gold = {

  /* ======================
     GOLD PACKAGES
  ====================== */

  async getList({ where, params, limit, offset }) {
    const sql = `
      SELECT *
      FROM gold_packages
      ${where}
      ORDER BY id DESC
      LIMIT ? OFFSET ?
    `;
    return db.query(sql, [...params, limit, offset]);
  },

  async count({ where, params }) {
    return db.query(
      `SELECT COUNT(*) AS total FROM gold_packages ${where}`,
      params
    );
  },

  async updateStatus(id, status) {
    return db.query(
      `UPDATE gold_packages SET status=? WHERE id=?`,
      [status, id]
    );
  },

  async updatePopular(id, is_popular) {
    return db.query(
      `UPDATE gold_packages SET is_popular=? WHERE id=?`,
      [is_popular, id]
    );
  },

  async getById(id) {
    return db.query(
      `SELECT * FROM gold_packages WHERE id=?`,
      [id]
    );
  },


  /* ======================
     GOLD PURCHASES
  ====================== */

  async getPurchaseList({ where, params, limit, offset }) {
    const sql = `
      SELECT
        gp.*,
        p.package_name,
        u.name AS user_name
      FROM gold_purchases gp
      LEFT JOIN gold_packages p ON p.id = gp.package_id
      LEFT JOIN users u ON u.id = gp.user_id
      ${where}
      ORDER BY gp.id DESC
      LIMIT ? OFFSET ?
    `;
    return db.query(sql, [...params, limit, offset]);
  },

  async countPurchases({ where, params }) {
    const sql = `
      SELECT COUNT(*) AS total
      FROM gold_purchases gp
      LEFT JOIN users u ON u.id = gp.user_id
      ${where}
    `;
    return db.query(sql, params);
  },


  /* ======================
     GOLD TRANSACTIONS
  ====================== */

  async getTransactionList({ where, params, limit, offset }) {
    const sql = `
      SELECT
        gt.*,
        u.name AS user_name
      FROM gold_transactions gt
      LEFT JOIN users u ON u.id = gt.user_id
      ${where}
      ORDER BY gt.id DESC
      LIMIT ? OFFSET ?
    `;
    return db.query(sql, [...params, limit, offset]);
  },

  async countTransactions({ where, params }) {
    const sql = `
      SELECT COUNT(*) AS total
      FROM gold_transactions gt
      LEFT JOIN users u ON u.id = gt.user_id
      ${where}
    `;
    return db.query(sql, params);
  },
  async create(data) {
  return db.query(
    `INSERT INTO gold_packages SET ?`,
    data
  );
},

async update(id, data) {
  return db.query(
    `UPDATE gold_packages SET ? WHERE id=?`,
    [data, id]
  );
}

};

export default Gold;