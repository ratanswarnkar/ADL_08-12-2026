import pool from "../config/db.js";

function generateRoomCode() {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let code = "";
  for (let i = 0; i < 6; i++)
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  return code;
}
export const VipLevelService = {
      getAllVipLevel: async () => {
        const [rows] = await pool.query(
          `SELECT * FROM  vip_level WHERE status='1' AND is_deleted='0'`
        );
        return rows || null;
      },
      getAllVipLevelIndetification: async () => {
        const [rows] = await pool.query(
          `SELECT * FROM  vip_level_identification WHERE status='1' AND is_deleted='0'`
        );
        return rows || null;
      },
      getAllVipLevelPrevillages: async () => {
        const [rows] = await pool.query(
          `SELECT * FROM  vip_level_privillages WHERE status='1' AND is_deleted='0'`
        );
        return rows || null;
      },
      purchaseVipLevel: async ({ user_id, vip_level_id, amount }) => {
  const connection = await pool.getConnection();

  try {
    await connection.beginTransaction();

    // Check user
    const [[user]] = await connection.query(
      `SELECT id FROM users WHERE id = ?`,
      [user_id]
    );

    if (!user) {
      throw new Error("User not found");
    }

    // Get wallet balance
    const [[wallet]] = await connection.query(
      `SELECT golds, diamonds
       FROM user_wallets
       WHERE user_id = ? FOR UPDATE`,
      [user_id]
    );

    if (!wallet) {
      throw new Error("Wallet not found");
    }

    const golds = Number(wallet.golds || 0);
    const diamonds = Number(wallet.diamonds || 0);
    const totalBalance = golds + diamonds;

    if (totalBalance < Number(amount)) {
      throw new Error("Insufficient wallet balance");
    }

    // Get VIP level
    const [[vipLevel]] = await connection.query(
      `SELECT id, level_name, validity
       FROM vip_level
       WHERE id = ? AND is_deleted = '0'`,
      [vip_level_id]
    );

    if (!vipLevel) {
      throw new Error("Invalid VIP level");
    }

    let remaining = Number(amount);

    // Deduct from golds first
    if (golds >= remaining) {
      await connection.query(
        `UPDATE user_wallets
         SET golds = golds - ?
         WHERE user_id = ?`,
        [remaining, user_id]
      );
    } else {
      // Deduct all golds
      await connection.query(
        `UPDATE user_wallets
         SET golds = 0
         WHERE user_id = ?`,
        [user_id]
      );

      remaining -= golds;

      // Deduct remaining from diamonds
      await connection.query(
        `UPDATE user_wallets
         SET diamonds = diamonds - ?
         WHERE user_id = ?`,
        [remaining, user_id]
      );
    }

    // Purchase entry
    await connection.query(
      `INSERT INTO vip_level_purchases
      (user_id, vip_level_id, amount, valid_days, created_at)
      VALUES (?, ?, ?, ?, NOW())`,
      [
        user_id,
        vip_level_id,
        amount,
        vipLevel.validity
      ]
    );

    // Update user VIP
    await connection.query(
      `UPDATE users
       SET vip_level_id = ?
       WHERE id = ?`,
      [vip_level_id, user_id]
    );

    await connection.commit();

    return {
      user_id,
      vip_level_id,
      vip_level_name: vipLevel.level_name,
      amount
    };

  } catch (err) {
    await connection.rollback();
    throw err;
  } finally {
    connection.release();
  }
}
}