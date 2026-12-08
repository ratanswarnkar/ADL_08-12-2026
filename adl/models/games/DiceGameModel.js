import pool from '../../config/db.js';

/**
 * Record a dice game result in history
 */
export const insertDiceHistory = async ({
  userId,
  betAmount,
  selectedNumbers,
  diceResult,
  isWin,
  winAmount = 0
}) => {
  const sql = `
    INSERT INTO live_dice_history 
    (user_id, bet_amount, selected_numbers, dice_result, is_win, win_amount)
    VALUES (?, ?, ?, ?, ?, ?)
  `;

  const [result] = await pool.query(sql, [
    userId,
    betAmount,
    String(selectedNumbers),
    diceResult,
    isWin ? 1 : 0,
    winAmount
  ]);

  return result.insertId;
};

/**
 * Get dice history for a specific user
 */
export const getDiceHistoryByUser = async (userId, limit = 20) => {
  const [rows] = await pool.query(
    `SELECT * FROM live_dice_history 
     WHERE user_id = ? 
     ORDER BY id DESC LIMIT ?`,
    [userId, Number(limit)]
  );
  return rows;
};

/**
 * Get overall dice history
 */
export const getAllDiceHistory = async (limit = 50) => {
  const sql = `
    SELECT d.*, u.name AS username, u.avatar_url AS user_avatar
    FROM live_dice_history d
    LEFT JOIN users u ON u.id = d.user_id
    ORDER BY d.id DESC LIMIT ?
  `;
  const [rows] = await pool.query(sql, [Number(limit)]);
  return rows;
};

/**
 * Get today's total dice earnings / profit
 */
export const getTodayDiceEarnings = async () => {
  const sql = `
    SELECT 
      COUNT(*) AS total_games,
      COALESCE(SUM(bet_amount), 0) AS total_bet_amount,
      COALESCE(SUM(win_amount), 0) AS total_win_amount,
      (COALESCE(SUM(bet_amount), 0) - COALESCE(SUM(win_amount), 0)) AS net_house_earnings
    FROM live_dice_history
    WHERE created_at >= CURDATE()
  `;
  const [rows] = await pool.query(sql);
  return rows[0] || { total_games: 0, total_bet_amount: 0, total_win_amount: 0, net_house_earnings: 0 };
};
