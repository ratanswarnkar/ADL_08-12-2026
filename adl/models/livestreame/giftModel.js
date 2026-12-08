import db from '../../config/db.js';
// ✅ Get Gift Details
export const getGiftById = async (giftId) => {
  const [rows] = await db.query(
    `SELECT * FROM room_gifts WHERE id = ?`,
    [giftId]
  );
  return rows[0];
};

// ✅ Check User Balance
export const getUserBalance = async (userId) => {
  const [rows] = await db.query(
    `SELECT golds AS coins FROM user_wallets WHERE user_id = ?`,
    [userId]
  );
  return rows[0]?.coins || 0;
};
// ✅ Atomic Deduct (VERY IMPORTANT)
export const safeDeductCoins = async (userId, amount) => {
  const [result] = await db.query(
    `UPDATE user_wallets 
     SET golds = golds - ? 
     WHERE user_id = ? AND golds >= ?`,
    [amount, userId, amount]
  );
  return result.affectedRows > 0;
};

// ✅ Deduct Coins (IMPORTANT)
export const deductCoins = async (userId, amount) => {
  await db.query(
    `UPDATE user_wallets 
     SET golds = golds - ? 
     WHERE user_id = ? AND golds >= ?`,
    [amount, userId, amount]
  );
};

// ✅ Add Coins to Host
export const addCoins = async (userId, amount) => {
  await db.query(
    `UPDATE user_wallets 
     SET golds = golds + ? 
     WHERE user_id = ?`,
    [amount, userId]
  );
};

// ✅ Save Gift Transaction
export const saveGiftTransaction = async (data) => {
  await db.query(
    `INSERT INTO live_stream_gift_transactions
     (live_id, sender_id, receiver_id, gift_id, amount, host_earning, platform_earning)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [
      data.liveId,
      data.senderId,
      data.receiverId,
      data.giftId,
      data.amount,
      data.hostAmount,
      data.platformAmount
    ]
  );
};

// ✅ Get Total Earnings of Host (Live)
export const getLiveEarnings = async (liveId) => {
  const [rows] = await db.query(
    `SELECT SUM(host_earning) as total 
     FROM live_stream_gift_transactions 
     WHERE live_id = ?`,
    [liveId]
  );
  return rows[0]?.total || 0;
};

// ✅ Top Senders (Leaderboard)
export const getTopSenders = async (liveId) => {
  const [rows] = await db.query(
    `SELECT sender_id, SUM(amount) as total
     FROM live_stream_gift_transactions
     WHERE live_id = ?
     GROUP BY sender_id
     ORDER BY total DESC
     LIMIT 10`,
    [liveId]
  );
  return rows;
};

// ✅ Get User Gift History
export const getUserGifts = async (userId) => {
  const [rows] = await db.query(
    `SELECT * FROM live_stream_gift_transactions
     WHERE sender_id = ?
     ORDER BY created_at DESC`,
    [userId]
  );
  return rows;
};