import db from "../config/db.js";

export const SellerModel = {
    
  async createSellerRequest(data) {

    // Check already exists
    const [[existing]] = await db.query(
      `SELECT id FROM sellers WHERE user_id = ?`,
      [data.user_id]
    );

    if (existing)
      throw new Error("Seller request already exists");

    await db.query(
      `INSERT INTO sellers 
       (user_id, name,email,mobile,address,payment_type, request_status)
       VALUES (?, ?,?,?,?,?, 'pending')`,
      [data.user_id, data.name,data.email,data.phone,data.address,data.payment_type]
    );
  },
  // 🔹 2️⃣ Get All Seller Requests (Admin)
  async getSellerprofile(user_id) {
    const [rows] = await db.query(
      `SELECT * FROM sellers 
       WHERE user_id = ? AND is_deleted = 0
       ORDER BY id DESC`,[user_id]
    );
    return rows[0];
  },
  async getSellerRequests() {
    const [rows] = await db.query(
      `SELECT * FROM sellers 
       WHERE request_status = 'pending' AND is_deleted = 0
       ORDER BY id DESC`
    );
    return rows;
  },
  async getAllSeller() {
      const [rows] = await db.query(`
        SELECT 
          sellers.*, 
          users.userid AS user_id,
          users.name AS username,
          users.email,
          users.avatar_url,
          users.vip_level_id
        FROM sellers
        LEFT JOIN users 
          ON users.id = sellers.user_id
        WHERE sellers.is_deleted = 0
        ORDER BY sellers.id DESC
      `);
    
      return rows;
    },
  // 🔹 3️⃣ Approve Seller
  async approveSeller(connection, seller_id) {

    const [[seller]] = await connection.query(
      `SELECT request_status 
       FROM sellers 
       WHERE id = ? FOR UPDATE`,
      [seller_id]
    );

    if (!seller)
      throw new Error("Seller not found");

    if (seller.request_status !== "pending")
      throw new Error("Already processed");

    await connection.query(
      `UPDATE sellers
       SET request_status = 'approved',
           status = 1
       WHERE id = ?`,
      [seller_id]
    );
  },
  // 🔹 4️⃣ Reject Seller
  async rejectSeller(seller_id, remark) {
    await db.query(
      `UPDATE sellers
       SET request_status = 'rejected',
           admin_remark = ?
       WHERE id = ?`,
      [remark || "Rejected by admin", seller_id]
    );
  },

  async getSellerForUpdate(connection, seller_id) {
    const [[row]] = await connection.query(
      `SELECT wallet_gold, exchange_rate 
       FROM sellers 
       WHERE id = ? FOR UPDATE`,
      [seller_id]
    );
    return row;
  },

  async addSellerWallet(connection, seller_id, gold, usdt) {
    await connection.query(
      `UPDATE sellers
       SET wallet_gold = wallet_gold + ?,
           wallet_usdt = wallet_usdt + ?
       WHERE id = ?`,
      [gold, usdt, seller_id]
    );
  },

  async deductSellerGold(connection, seller_id, gold) {
    await connection.query(
      `UPDATE sellers
       SET wallet_gold = wallet_gold - ?
       WHERE id = ?`,
      [gold, seller_id]
    );
  },

  async creditUser(connection, user_id, gold) {
    // 2 queries approach (slower)
        const [rows] = await connection.query(
          "SELECT user_id FROM user_wallets WHERE user_id = ?",
          [user_id]
        );
        
        if (rows.length > 0) {
          await connection.query(
            "UPDATE user_wallets SET golds = golds + ? WHERE user_id = ?",
            [gold, user_id]
          );
        } else {
          await connection.query(
            "INSERT INTO user_wallets (user_id, golds) VALUES (?, ?)",
            [user_id, gold]
          );
        }
  },

  async insertTransaction(connection, data) {
       const status = "success";
    await connection.query(
      `INSERT INTO seller_transactions
       (seller_id, user_id, type, gold_amount, usdt_amount, exchange_rate, order_number, status)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        data.seller_id,
        data.user_id || null,
        data.type,
        data.gold_amount,
        data.usdt_amount || null,
        data.exchange_rate || null,
        data.order_number,
        status
      ]
    );
  },

  async getHistory(seller_id) {
    const [rows] = await db.query(
      `SELECT *
       FROM seller_transactions
       WHERE seller_id = ?
       ORDER BY id DESC`,
      [seller_id]
    );
    return rows;
  }

};