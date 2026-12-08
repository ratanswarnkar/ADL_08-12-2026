import db from "../config/db.js";

class RoomRewardModel {

  static async getTodayRoomTotal(room_id) {
    const [rows] = await db.query(
      `SELECT SUM(diamonds_used) as total
       FROM gift_transactions
       WHERE room_id = ?
       AND DATE(created_at) = CURDATE()`,
      [room_id]
    );

    return rows[0]?.total || 0;
  }

  static async getRoomHost(room_id) {
    const [rows] = await db.query(
      `SELECT host_id FROM rooms WHERE id = ?`,
      [room_id]
    );
    return rows[0];
  }

  static async isBonusGiven(room_id) {
    const [rows] = await db.query(
      `SELECT id FROM room_rewards
       WHERE room_id = ?
       AND reward_date = CURDATE()
       AND bonus_given = 1`,
      [room_id]
    );
    return rows.length > 0;
  }

     static async insertReward(data) {
      await db.query(
        `INSERT INTO room_rewards
         (room_id, total_gifting, bonus_amount, bonus_given, reward_date)
         VALUES (?, ?, ?, 1, CURDATE())`,
        [
          data.room_id,
          data.total_gifting,
          data.bonus_amount
        ]
      );
    }

  static async creditHostWallet(connection, host_id, amount) {
    await db.query(
      `UPDATE user_wallets
       SET golds = golds + ?
       WHERE user_id = ?`,
      [amount, host_id]
    );
  }
  static async getRewardHistoryByHost(host_id) {
  const [rows] = await db.query(
    `
    SELECT 
        rr.id,
        rr.room_id,
        rr.total_gifting,
        rr.bonus_amount,
        rr.reward_date,
        rr.created_at
    FROM room_rewards rr
    JOIN rooms r ON r.id = rr.room_id
    WHERE r.host_id = ?
    ORDER BY rr.id DESC
    `,
    [host_id]
  );

  return rows;
}
}

export default RoomRewardModel;