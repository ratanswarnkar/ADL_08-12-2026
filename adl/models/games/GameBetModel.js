import pool from '../../config/db.js';

/**
 * Record a user's bet within an active database transaction
 */
export const insertBet = async (connection, {
  roundId,
  userId,
  gameType,
  betTarget,
  betAmount
}) => {
  const dbClient = connection || pool;
  const sql = `
    INSERT INTO live_game_bets 
    (round_id, user_id, game_type, bet_target, bet_amount, status)
    VALUES (?, ?, ?, ?, ?, 'pending')
  `;

  const [result] = await dbClient.query(sql, [
    roundId,
    userId,
    gameType,
    String(betTarget),
    betAmount
  ]);

  return result.insertId;
};

/**
 * Get all bets for a specific round with user info
 */
export const getBetsByRound = async (roundId) => {
  const sql = `
    SELECT b.id, b.round_id, b.user_id, b.bet_target, b.bet_amount, b.payout_amount, b.status, b.created_at,
           u.name AS username, u.avatar_url AS user_avatar
    FROM live_game_bets b
    LEFT JOIN users u ON u.id = b.user_id
    WHERE b.round_id = ?
    ORDER BY b.id ASC
  `;

  const [rows] = await pool.query(sql, [roundId]);
  return rows;
};

/**
 * Get summary breakdown of coins and unique users per target seat/slot for a round
 */
export const getRoundSeatSummary = async (roundId) => {
  const sql = `
    SELECT 
      bet_target,
      COUNT(DISTINCT user_id) AS user_count,
      COALESCE(SUM(bet_amount), 0) AS total_coins
    FROM live_game_bets
    WHERE round_id = ?
    GROUP BY bet_target
  `;

  const [rows] = await pool.query(sql, [roundId]);
  return rows;
};

/**
 * Get winning bets for a round
 */
export const getWinningBets = async (roundId, winningTarget) => {
  const sql = `
    SELECT b.id, b.user_id, b.bet_amount, b.bet_target
    FROM live_game_bets b
    WHERE b.round_id = ? AND b.bet_target = ? AND b.status = 'pending'
  `;

  const [rows] = await pool.query(sql, [roundId, String(winningTarget)]);
  return rows;
};

/**
 * Mark all losing bets as 'lost'
 */
export const markLosingBets = async (connection, roundId, winningTarget) => {
  const dbClient = connection || pool;
  const sql = `
    UPDATE live_game_bets 
    SET status = 'lost'
    WHERE round_id = ? AND bet_target != ? AND status = 'pending'
  `;

  const [result] = await dbClient.query(sql, [roundId, String(winningTarget)]);
  return result.affectedRows;
};

/**
 * Update payout for an individual winning bet
 */
export const updateBetPayout = async (connection, betId, payoutAmount) => {
  const dbClient = connection || pool;
  const sql = `
    UPDATE live_game_bets 
    SET payout_amount = ?, status = 'won'
    WHERE id = ?
  `;

  const [result] = await dbClient.query(sql, [payoutAmount, betId]);
  return result.affectedRows > 0;
};

/**
 * Refund all pending bets for a cancelled round
 */
export const markRefundedBets = async (connection, roundId) => {
  const dbClient = connection || pool;
  const sql = `
    UPDATE live_game_bets 
    SET status = 'refunded', payout_amount = bet_amount
    WHERE round_id = ? AND status = 'pending'
  `;

  const [result] = await dbClient.query(sql, [roundId]);
  return result.affectedRows;
};
