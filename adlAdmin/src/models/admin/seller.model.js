import db from "../../config/db.js";

export const SellerModel = {
    
  async createSellerRequest(data) {
    await db.query(
      `INSERT INTO sellers 
       (name,email,password,mobile,address,payment_type, request_status)
       VALUES ( ?,?,?,?,?,?, 'approved')`,
      [data.name,data.email,data.password,data.mobile,data.address, data.payment_type]
    );
  },
  async createSeller(data){
   const [result] = await db.query(
    `INSERT INTO agencies 
     (name, email,password, mobile, address, payment_type, request_status, created_at)
     VALUES (?, ?, ?, ?,?, ?, 'pending', NOW())`,
    [
      data.name,
      data.email,
      data.password,
      data.mobile,
      data.address,
      data.payment_type
    ]
  );

  return result.insertId;
},
  async updateSellerStatus (agencyId, status){
      await db.query(
        "UPDATE sellers SET request_status = ? WHERE id = ?",
        [status, agencyId]
      );
   },
   async deleteSeller(id) {
      await db.query(
        `UPDATE sellers SET is_deleted = 1 WHERE id = ?`,
        [id]
      );
    },
  // 🔹 2️⃣ Get All Seller Requests (Admin)
  async getSellerprofile(user_id) {
    const [rows] = await db.query(
      `SELECT * FROM sellers 
       WHERE user_id = ?
       ORDER BY id DESC`,[user_id]
    );
    return rows;
  },
  async getAllSeller(search = "", limit = 10, offset = 0) {

  try {

    search = String(search || "");

    let where = `WHERE s.is_deleted = 0`;
    let params = [];

    if (search) {

      where += ` AND (
        u.name LIKE ? OR
        u.email LIKE ? OR
        s.name LIKE ? OR
        pt.name LIKE ?
      )`;

      const searchValue = `%${search}%`;

      params.push(
        searchValue,
        searchValue,
        searchValue,
        searchValue
      );

    }

    /* =========================
       TOTAL COUNT
    ========================= */

    const [countRows] = await db.query(
      `
      SELECT COUNT(*) AS total
      FROM sellers s
      LEFT JOIN users u ON u.id = s.user_id
      LEFT JOIN payment_types pt ON pt.id = s.payment_type
      ${where}
      `,
      params
    );



    /* =========================
       MAIN DATA WITH BALANCE
    ========================= */

    const [rows] = await db.query(
      `
      SELECT
        s.*,
        u.name AS uname,
        u.email AS uemail,
        u.phone As uphone,
        u.avatar_url,
        pt.name AS payment_type_name,

        IFNULL(st.total_gold_purchased, 0) AS total_gold_purchased,
        IFNULL(st.total_gold_sold, 0) AS total_gold_sold,
        (
          IFNULL(st.total_gold_purchased, 0) -
          IFNULL(st.total_gold_sold, 0)
        ) AS remaining_balance

      FROM sellers s

      LEFT JOIN users u 
        ON u.id = s.user_id

      LEFT JOIN payment_types pt 
        ON pt.id = s.payment_type

      LEFT JOIN (
          SELECT
            seller_id,

            SUM(
              CASE 
                WHEN type IN ('admin_credit', 'self_topup')
                THEN gold_amount
                ELSE 0
              END
            ) AS total_gold_purchased,

            SUM(
              CASE 
                WHEN type = 'user_transfer'
                THEN gold_amount
                ELSE 0
              END
            ) AS total_gold_sold

          FROM seller_transactions
          WHERE status = 'success'
          GROUP BY seller_id
      ) st ON st.seller_id = s.user_id
      ${where}
      ORDER BY s.id DESC
      LIMIT ? OFFSET ?
      `,
      [...params, Number(limit), Number(offset)]
    );
    return {
      total: countRows[0].total,
      data: rows
    };
  } catch (error) {
    console.error("getAllSeller Error:", error);
    throw error;
  }
},
  async getSellerRequests() {
    const [rows] = await db.query(
      `SELECT * FROM sellers 
       WHERE request_status = 'pending'
       ORDER BY id DESC`
    );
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
  async addGold(id, amount) {
      await db.query(
        `UPDATE sellers 
         SET wallet_gold = wallet_gold + ?
         WHERE id = ?`,
        [amount, id]
      );
    },
  async deductGold(id, amount) {
      const [result] = await db.query(
        `UPDATE sellers 
         SET wallet_gold = wallet_gold - ?
         WHERE id = ? AND wallet_gold >= ?`,
        [amount, id, amount]
      );
    
      return result.affectedRows > 0;
    },

  // models/TransactionModel.js

  async insertTransaction(data) {

  try {

    // =====================================
    // DEFAULT STATUS
    // =====================================
    let status = data.status || "pending";


    // =====================================
    // FORCE SUCCESS FOR ADMIN TRANSACTION
    // =====================================
    if (
      data.type === "admin_credit" ||
      data.type === "admin_debit"
    ) {

      status = "success";

    }


    // =====================================
    // INSERT TRANSACTION
    // =====================================
    await db.query(

      `INSERT INTO seller_transactions
      (
        seller_id,
        user_id,
        type,
        gold_amount,
        inr_amount,
        exchange_rate,
        txn_hash,
        remark,
        order_number,
        status,
        created_at
      )

      VALUES
      (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())`,

      [

        data.seller_id,

        data.user_id || null,

        data.type,

        data.gold_amount,

        data.inr_amount || null,

        data.exchange_rate || null,

        data.txn_hash || null,

        data.remark || null,

        data.order_number || null,

        status

      ]

    );


    return true;

  } catch (error) {

    console.log(error);

    throw error;

  }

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
  },
  
  async getSellerTransactions(
  sellerId,
  limit = 20,
  offset = 0,
  search = "",
  status = ""
        ) {
  try {

    let where = `WHERE seller_id = ?`;
    const params = [sellerId];

    // 🔍 Search by order number
    if (search) {
      where += ` AND order_number LIKE ?`;
      params.push(`%${search}%`);
    }

    // 🔘 Filter by status
    if (status) {
      where += ` AND status = ?`;
      params.push(status);
    }

    const [rows] = await db.query(
      `SELECT 
          id,
          seller_id,
          order_number,
          type,
          gold_amount,
          inr_amount,
          exchange_rate,
          remark,txn_hash,
          status,
          created_at
       FROM seller_transactions
       ${where}
       ORDER BY id DESC
       LIMIT ? OFFSET ?`,
      [...params, Number(limit), Number(offset)]
    );

    return rows;

  } catch (error) {
    console.error("getSellerTransactions Error:", error);
    throw error;
  }
},
  async getTransactionCount(sellerId) {
    try {

      const [rows] = await db.query(
        `SELECT COUNT(*) AS total
         FROM seller_transactions
         WHERE seller_id = ?`,
        [sellerId]
      );

      return rows[0].total;

    } catch (error) {
      console.error("getTransactionCount Error:", error);
      throw error;
    }
  },
  async getTransactionById(transactionId) {
    try {

      const [rows] = await db.query(
        `SELECT *
         FROM seller_transactions
         WHERE id = ?`,
        [transactionId]
      );

      return rows[0] || null;

    } catch (error) {
      console.error("getTransactionById Error:", error);
      throw error;
    }
  },
  async processTransactionStatus(transactionId, newStatus) {

  const connection = await db.getConnection();
  await connection.beginTransaction();

//   try {

    // 1️⃣ Get transaction
    const [rows] = await connection.query(
      `SELECT * 
       FROM seller_transactions
       WHERE id = ? 
       FOR UPDATE`,
      [transactionId]
    );

    const transaction = rows[0];

    if (!transaction) {
      await connection.rollback();
      connection.release();
      return {
        success: false,
        message: "Transaction not found"
      };
    }

    // 2️⃣ Prevent double success credit
    if (transaction.status === "success") {
      await connection.rollback();
      connection.release();
      return {
        success: false,
        message: "Already completed"
      };
    }

    // 3️⃣ If status = success → credit wallet
    if (newStatus === "success") {

      await connection.query(
        `UPDATE sellers
         SET wallet_gold = wallet_gold + ?
         WHERE id = ?`,
        [transaction.gold_amount, transaction.seller_id]
      );
    }

    // 4️⃣ Update transaction status
    await connection.query(
      `UPDATE seller_transactions
       SET status = ?, updated_at = NOW()
       WHERE id = ?`,
      [newStatus, transactionId]
    );

    await connection.commit();
    connection.release();

    return { success: true };

//   } catch (error) {

//     await connection.rollback();
//     connection.release();

//     console.error("processTransactionStatus Error:", error);

//     return {
//       success: false,
//       message: "Database error"
//     };
//   }
},
  async deleteTransaction(transactionId) {
    try {

      const [result] = await db.query(
        `DELETE FROM seller_transactions
         WHERE id = ?`,
        [transactionId]
      );

      return result.affectedRows > 0;

    } catch (error) {
      console.error("deleteTransaction Error:", error);
      throw error;
    }
  },
  async getSellerForUpdate(connection, id) {
      const [[seller]] = await connection.query(
        `SELECT * FROM sellers WHERE id = ? FOR UPDATE`,
        [id]
      );
      return seller;
    },
  async getSellerById(id) {
    const [[seller]] = await db.query(
      `SELECT * FROM sellers WHERE id = ?`,
      [id]
    );
    return seller;
  },

  async updateWallet(id, balance) {
    await db.query(
      `UPDATE sellers SET wallet_gold = ? WHERE id = ?`,
      [balance, id]
    );
  },

  async insertGoldTransaction(data) {
    await db.query(
      `INSERT INTO seller_gold_transactions
       (seller_id, type, gold_amount, old_balance, new_balance, created_by)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [
        data.seller_id,
        data.type,
        data.gold_amount,
        data.old_balance,
        data.new_balance,
        data.created_by
      ]
    );
  }

}
