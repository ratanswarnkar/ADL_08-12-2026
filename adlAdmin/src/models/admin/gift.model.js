import pool from "../../config/db.js";

const Gift = {

  /* ================= NORMAL GIFT SECTION ================= */

  async getList({ where, params, limit, offset }) {
    const sql = `
      SELECT
        g.*,
        c.name AS category_name,
        s.name AS subcategory_name
      FROM gifts g
      LEFT JOIN gift_categories c ON c.id = g.category_id
      LEFT JOIN gift_subcategories s ON s.id = g.subcategory_id
      ${where}
      ORDER BY g.id DESC
      LIMIT ? OFFSET ?
    `;

    return pool.query(sql, [...params, limit, offset]);
  },
   async getGiftById(gift_id) {
      const [rows] = await pool.query(
        `SELECT id, name, icon, coin_value
         FROM gifts
         WHERE id = ? AND status = 1 AND is_deleted='0'
         LIMIT 1`,
        [gift_id]
      );
      return rows.length ? rows[0] : null;
    },

  async count({ where, params }) {
    const sql = `
      SELECT COUNT(*) AS total
      FROM gifts g
      ${where}
    `;
    return pool.query(sql, params);
  },

  async getById(id) {
    return pool.query(
      `SELECT * FROM gifts WHERE id = ? AND is_deleted = 0`,
      [id]
    );
  },

  async create(data) {
    return pool.query(`INSERT INTO gifts SET ?`, data);
  },

  async update(id, data) {
    return pool.query(
      `UPDATE gifts SET ? WHERE id = ?`,
      [data, id]
    );
  },
  async getUserById (userid)  {
  const [rows] = await pool.query(
    "SELECT * FROM users WHERE id = ? LIMIT 1",
    [userid]
  );
  return rows.length ? rows[0] : null;
},

  async toggleStatus(id, status) {
    return pool.query(
      `UPDATE gifts SET status = ? WHERE id = ?`,
      [status, id]
    );
  },

  async softDelete(id) {
    return pool.query(
      `UPDATE gifts SET is_deleted = 1 WHERE id = ?`,
      [id]
    );
  },


  /* ================= ROOM GIFT SECTION ================= */

  async roomGiftGetList({ where, params, limit, offset }) {
    const sql = `
      SELECT
        g.*,
        c.name AS category_name,
        s.name AS subcategory_name
      FROM room_gifts g
      LEFT JOIN room_gift_categories c ON c.id = g.category_id
      LEFT JOIN room_gift_subcategories s ON s.id = g.subcategory_id
      ${where}
      ORDER BY g.id DESC
      LIMIT ? OFFSET ?
    `;

    return pool.query(sql, [...params, limit, offset]);
  },
 async luckyGiftGetList({ limit, offset }) {
  const sql = `
    SELECT
      g.*,
      c.name AS category_name,
      s.name AS subcategory_name
    FROM room_gifts g
    LEFT JOIN room_gift_categories c ON c.id = g.category_id
    LEFT JOIN room_gift_subcategories s ON s.id = g.subcategory_id
    WHERE g.category_id = ? AND g.is_deleted=0
    ORDER BY g.id DESC
    LIMIT ? OFFSET ?
  `;

  return pool.query(sql, [7, limit, offset]);
},

  async roomGiftCount({ where, params }) {
    const sql = `
      SELECT COUNT(*) AS total
      FROM room_gifts g
      ${where}
    `;
    return pool.query(sql, params);
  },
  async luckyGiftCount({ where, params }) {
    const sql = `
      SELECT COUNT(*) AS total
      FROM room_gifts g
      WHERE g.category_id = 7 AND g.is_deleted=0
    `;
    return pool.query(sql, params);
  },
  async getRoomGiftById(id) {
      return pool.query(
        `SELECT * FROM room_gifts WHERE id = ?`,
        [id]
      );
    },
  async updateRoomGift(id, data) {
      return pool.query(
        `UPDATE room_gifts SET ? WHERE id = ?`,
        [data, id]
      );
    },

  async roomGiftUpdateStatus(id, status) {
    const [result] = await pool.query(
      `UPDATE room_gifts
       SET status = ?
       WHERE id = ? AND is_deleted = 0`,
      [status, id]
    );

    return result.affectedRows > 0;
  },

  async roomGiftSoftDelete(id) {
    const [result] = await pool.query(
      `UPDATE room_gifts
       SET is_deleted = 1
       WHERE id = ?`,
      [id]
    );

    return result.affectedRows > 0;
  },
  async createRoomGift(data) {
  return pool.query(`INSERT INTO room_gifts SET ?`, data);
},

async getRoomSubcategories(categoryId) {
  return pool.query(
    `SELECT id, name
     FROM room_gift_subcategories
     WHERE category_id = ? AND is_deleted = 0`,
    [categoryId]
  );
},
async getLuckySettings() {
  return pool.query(`SELECT * FROM lucky_settings ORDER BY min_coin ASC`);
},

async updateRanges(min,max,percent){
    await pool.query(`DELETE FROM lucky_settings`);
    for(let i=0;i<min.length;i++){
    await pool.query(
     `INSERT INTO lucky_settings
        (min_coin,max_coin,earning_percent)
        VALUES (?,?,?)
        `,
        [min[i],max[i],percent[i]]
    );
    
    }

},
async updateMatrix(data){
   await pool.query(`DELETE FROM earning_matrix`);
  for (let coin in data) {

    for (let multiplier in data[coin]) {

      const amount = data[coin][multiplier] || 0;

      await pool.query(
        `INSERT INTO earning_matrix (coin, multiplier, amount)
         VALUES (?, ?, ?)`,
        [coin, multiplier, amount]
      );

    }

  }

},

async updateLuckySettings(data) {
  return pool.query(
    `UPDATE lucky_settings 
     SET win_percent = ?, 
         max_multiplier = ?, 
         is_guaranteed = ?
     WHERE id = 1`,
    [data.win_percent, data.max_multiplier, data.is_guaranteed]
  );
},

};

export default Gift;