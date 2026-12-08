import pool from "../config/db.js";

export const insertDiamondPurchase = async (data, conn) => {
  const sql = `
    INSERT INTO diamond_purchases
    (user_id, package_id, diamonds, bonus_diamonds, amount, payment_method, payment_status, transaction_id,response)
    VALUES (?, ?, ?, ?, ?, ?, 'success', ?, ?)
  `;

  const [result] = await pool.query(sql, [
    data.user_id,
    data.package_id,
    data.diamonds,
    data.bonus_diamonds,
    data.amount,
    data.payment_method,
    data.transaction_id,
    data.response
  ]);

  return result.insertId;
};


export const insertGoldPurchase = async (data, conn) => {
  const sql = `
    INSERT INTO gold_purchases
    (user_id, package_id, golds, bonus_golds, amount, payment_method, payment_status, transaction_id, response)
    VALUES (?, ?, ?, ?, ?, ?, 'success', ?, ?)
  `;

  const [result] = await pool.query(sql, [
    data.user_id,
    data.package_id,
    data.golds,
    data.bonus_golds,
    data.amount,
    data.payment_method,
    data.transaction_id,
    data.response
  ]);

  return result.insertId;
};

export const getGoldPurchaseHistoryByUserId = async (user_id) => {
  const sql = `
    SELECT 
      gp.id,
      gp.package_id,
      gp.golds,
      gp.bonus_golds,
      gp.amount,
      gp.payment_method,
      gp.payment_status,
      gp.transaction_id,
      gp.created_at,
      p.package_name
    FROM gold_purchases gp
    LEFT JOIN gold_packages p ON p.id = gp.package_id
    WHERE gp.user_id = ?
    ORDER BY gp.id DESC
  `;

  const [rows] = await pool.query(sql, [user_id]);
  return rows;
};
