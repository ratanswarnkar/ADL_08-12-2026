import pool from '../../config/db.js';

/**
 * Get active spin wheel items for a given tier (100, 1000, 10000)
 */
export const getSpinItemsByTier = async (tier = '100') => {
  const [rows] = await pool.query(
    `SELECT * FROM live_spin_items 
     WHERE tier = ? AND is_active = 1 
     ORDER BY probability DESC`,
    [String(tier)]
  );
  return rows;
};

/**
 * Record spin result in spin history
 */
export const insertSpinHistory = async ({
  userId,
  tier = '100',
  spinCost,
  itemId,
  rewardName,
  rewardType,
  rewardValue = 0
}) => {
  const sql = `
    INSERT INTO live_spin_history 
    (user_id, tier, spin_cost, item_id, reward_name, reward_type, reward_value)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `;

  const [result] = await pool.query(sql, [
    userId,
    String(tier),
    spinCost,
    itemId,
    rewardName,
    rewardType,
    rewardValue
  ]);

  return result.insertId;
};

/**
 * Get user's spin history
 */
export const getUserSpinHistory = async (userId, limit = 20) => {
  const [rows] = await pool.query(
    `SELECT * FROM live_spin_history 
     WHERE user_id = ? 
     ORDER BY id DESC LIMIT ?`,
    [userId, Number(limit)]
  );
  return rows;
};

/**
 * Get today's total spin earnings/coins consumed
 */
export const getTodaySpinHistory = async () => {
  const [rows] = await pool.query(
    `SELECT 
       COUNT(*) AS total_spins,
       COALESCE(SUM(spin_cost), 0) AS total_coins_spent,
       COALESCE(SUM(reward_value), 0) AS total_rewards_given
     FROM live_spin_history
     WHERE created_at >= CURDATE()`
  );
  return rows[0] || { total_spins: 0, total_coins_spent: 0, total_rewards_given: 0 };
};
