import pool from "../config/db.js";

export async function getUserAgency(receiver_id) {
  const [rows] = await pool.query(
    `SELECT agency_id
     FROM agency_agent
     WHERE user_id = ?
       AND status = 1
     LIMIT 1`,
    [receiver_id]
  );

  return rows.length ? rows[0].agency_id : null;
}
 
export async function creditAgency(agency_id, amount) {
  await pool.query(
    `UPDATE agencies SET wallet = wallet + ? WHERE id = ?`,
    [amount, agency_id]
  );
}

export async function creditUser(user_id, amount) {
  await pool.query(
    `UPDATE user_wallets SET diamonds = diamonds + ? WHERE user_id = ?`,
    [amount, user_id]
  );
}

export async function goldcreditUser(user_id, amount) {
  await pool.query(
    `UPDATE user_wallets SET golds = golds + ? WHERE user_id = ?`,
    [amount, user_id]
  );
}

export async function creditAdmin(amount) {
  await pool.query(
    `UPDATE admins SET balance = balance + ? WHERE id = 1`,[amount]
  );
}
