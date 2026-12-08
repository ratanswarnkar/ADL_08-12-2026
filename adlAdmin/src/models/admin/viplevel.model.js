import pool from "../../config/db.js";

const VipLevel = {

  async vipLevelGetList({ where = "WHERE is_deleted = 0", params = [], limit = 10, offset = 0 }) {
    const sql = `
      SELECT *
      FROM vip_level
      ${where}
      ORDER BY id DESC
      LIMIT ? OFFSET ?
    `;

    return pool.query(sql, [...params, Number(limit), Number(offset)]);
  },

  async vipLevelCount({ where = "WHERE is_deleted = 0", params = [] }) {
    const sql = `
      SELECT COUNT(*) AS total
      FROM vip_level
      ${where}
    `;
    return pool.query(sql, params);
  },

  async vipLevelGetById(id) {
    return pool.query(
      `SELECT * FROM vip_level WHERE id = ? AND is_deleted = 0`,
      [id]
    );
  },

  async vipLevelCreate(data) {
    return pool.query(
      `INSERT INTO vip_level SET ?`,
      data
    );
  },

  async vipLevelUpdate(id, data) {
    return pool.query(
      `UPDATE vip_level SET ? WHERE id = ?`,
      [data, id]
    );
  },

  async vipLevelToggleStatus(id, status) {
    return pool.query(
      `UPDATE vip_level SET status = ? WHERE id = ?`,
      [status, id]
    );
  },

  async vipLevelSoftDelete(id) {
    return pool.query(
      `UPDATE vip_level SET is_deleted = 1 WHERE id = ?`,
      [id]
    );
  },

  async getVipLevelById(id){
    const [rows] = await pool.query(
      "SELECT * FROM vip_level WHERE id=? AND is_deleted=0",
      [id]
    );
    return rows[0];
  },

  async updateVipLevel(id, data){
    await pool.query(
      `UPDATE vip_level
       SET level_name=?,
           level_image=?,
           level_bg=?,
           availble_privillages=?,
           validity=?,
           validity_type=?,
           amount=?
       WHERE id=?`,
      [
        data.level_name,
        data.level_image,
        data.level_bg,
        data.availble_privillages,
        data.validity,
        data.validity_type,
        data.amount,
        id
      ]
    );
  },

/* ============================================================
   ================= VIP IDENTIFICATION =======================
============================================================ */

async getVipIdentification(level_id){
  const [rows] = await pool.query(
    `SELECT * FROM vip_level_identification
     WHERE level_id=?`,
    [level_id]
  );

  return rows;
},

async toggleVipIdentification(id, status){
  await pool.query(
    `UPDATE vip_level_identification
     SET status=?
     WHERE id=?`,
    [status, id]
  );
},

async createVipIdentification(data){
  await pool.query(
    `INSERT INTO vip_level_identification SET ?`,
    data
  );
},


/* ============================================================
   ================= VIP PRIVILEGES ===========================
============================================================ */

    async getVipPrivileges(level_id){
      const [rows] = await pool.query(
        `SELECT * FROM vip_level_privillages
         WHERE level_id=?`,
        [level_id]
      );
    
      return rows;
    },
    
    async toggleVipPrivilege(id, status){
      await pool.query(
        `UPDATE vip_level_privillages
         SET status=?
         WHERE id=?`,
        [status, id]
      );
    },
    
    async createVipPrivilege(data){
      await pool.query(
        `INSERT INTO vip_level_privillages SET ?`,
        data
      );
},
    async assignVipLevel(user_id, vip_level_id ) {
    
      // 1️⃣ Get level details (for validity)
      const [level] = await pool.query(
        `SELECT validity, validity_type 
         FROM vip_level
         WHERE id = ?`,
        [vip_level_id]
      );
    
      if (!level.length) {
        throw new Error("VIP Level not found");
      }
    
      const { validity, validity_type } = level[0];
    
      // 2️⃣ Calculate expiry
      let expiryDate = new Date();
    
      if (validity_type === "days") {
        expiryDate.setDate(expiryDate.getDate() + validity);
      } else if (validity_type === "months") {
        expiryDate.setMonth(expiryDate.getMonth() + validity);
      }
      // 3️⃣ Insert OR Update (important 🔥)
      const [result] = await pool.query(
        `INSERT INTO user_vip_levels (user_id, vip_level_id, expiry_date)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE
           vip_level_id = VALUES(vip_level_id),
           expiry_date = VALUES(expiry_date)`,
        [user_id, vip_level_id, expiryDate]
      );
      return {
        user_id,
        vip_level_id,
        expiry_date: expiryDate
      };
},
    async purchaseVipLevel({ userid, vip_level_id }) {
        try {
           const [[vipLevel]] = await pool.query(
            `SELECT id, level_name,validity FROM vip_level WHERE id = ? AND is_deleted='0'`,
            [vip_level_id]
          );
    
          if (!vipLevel) {
            throw new Error("Invalid VIP level");
          }
            
          const validityDays=vipLevel.validity;
           await pool.query(
            `INSERT INTO vip_level_purchases 
             (user_id, vip_level_id, amount,valid_days, created_at)
             VALUES (?, ?, ?,?, NOW())`,
            [userid, vip_level_id, '0',validityDays]
          );
           await pool.query(
            `UPDATE users SET vip_level_id = ? WHERE id = ?`,
            [vip_level_id, userid]
          );
           return {
            userid,
            vip_level_id,
            vip_level_name: vipLevel.level_name      
         };
    
        } catch (error) {
           throw error;
        } 
  }

};

export default VipLevel;