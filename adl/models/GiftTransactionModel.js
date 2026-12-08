import pool from "../config/db.js";

export async function insertGiftTransaction({
  room_id,
  sender_id,
  receiver_id,
  gift_id,
  diamonds_used,
  host_earning,
  platform_fee,
  agency_amount,
  receiver_amount,
  admin_amount,
  lucky_bonus,
  is_lucky
}) {
  await pool.query(
    `INSERT INTO gift_transactions
     (room_id, sender_id, receiver_id, gift_id, diamonds_used, host_earning, platform_fee, agency_amount, receiver_amount, admin_amount,lucky_gift_amount,is_lucky	)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ? ,?)`,
    [
      room_id,
      sender_id,
      receiver_id,
      gift_id,
      diamonds_used,
      host_earning,
      platform_fee,
      agency_amount,
      receiver_amount,
      admin_amount,
      lucky_bonus,
      is_lucky
    ]
  );
};
export async function insertGiftPurchase({
  user_id,
  gift_id,
  diamonds_used
}) {
  const [result] = await pool.query(
    `INSERT INTO gift_purchase_transactions
     (user_id, gift_id, diamonds_used)
     VALUES (?, ?, ?)`,
    [user_id, gift_id, diamonds_used]
  );

  // ✅ return last insert id
  return result.insertId;
}
export async function getGiftTransactionsByUser(
  user_id,
  limit = 20,
  offset = 0
) {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM gift_purchase_transactions 
    WHERE user_id = ?
    ORDER BY created_at DESC
    LIMIT ? OFFSET ?
    `,
    [user_id, limit, offset]
  );
  return rows;
};

export async function getRoomGiftTransactionsByUser(
  user_id
) {
  const [rows] = await pool.query(
    `
    SELECT 
        gt.gift_id,
        rg.name AS gift_name,
        rg.image AS gift_image,
        COUNT(gt.id) AS total_gifts,
        SUM(gt.diamonds_used) AS total_diamonds,
        SUM(gt.host_earning) AS total_host_earning,
        SUM(gt.publisher_earning) AS total_publisher_earning,
        SUM(gt.agency_amount) AS total_agency_amount,
        SUM(gt.receiver_amount) AS total_receiver_amount,
        SUM(gt.admin_amount) AS total_admin_amount,
        SUM(gt.lucky_gift_amount) AS total_lucky_amount
    FROM gift_transactions gt
    LEFT JOIN room_gifts rg 
      ON rg.id = gt.gift_id
      WHERE gt.sender_id = ?
      AND gt.is_availble = 1
        GROUP BY gt.gift_id
        ORDER BY total_diamonds DESC
    `,
    [user_id]
  );

  return rows;
}
export async function getGiftPurchaseById(id) {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM gift_purchase_transactions
    WHERE id = ?
    LIMIT 1
    `,
    [id]
  );
  return rows.length ? rows[0] : null;
}

export async function getGiftById(id) {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM gifts
    WHERE id = ?
    LIMIT 1
    `,
    [id]
  );

  return rows.length ? rows[0] : null;
}

