import pool from '../../config/db.js';

/**
 * Create a new game round
 */
export const createRound = async ({ gameType, roundNumber, roundPayload = null }) => {
  const sql = `
    INSERT INTO live_game_rounds 
    (game_type, round_number, status, round_payload, start_time)
    VALUES (?, ?, 'open', ?, NOW())
  `;

  const [result] = await pool.query(sql, [
    gameType,
    roundNumber,
    roundPayload ? JSON.stringify(roundPayload) : null
  ]);

  return result.insertId;
};

/**
 * Get the current active/open round for a game type
 */
export const getLatestOpenRound = async (gameType) => {
  const [rows] = await pool.query(
    `SELECT * FROM live_game_rounds 
     WHERE game_type = ? AND status = 'open' 
     ORDER BY id DESC LIMIT 1`,
    [gameType]
  );
  return rows[0] || null;
};

/**
 * Get round by primary ID
 */
export const getRoundById = async (roundId) => {
  const [rows] = await pool.query(
    'SELECT * FROM live_game_rounds WHERE id = ? LIMIT 1',
    [roundId]
  );
  return rows[0] || null;
};

/**
 * Get round by unique round number
 */
export const getRoundByNumber = async (roundNumber) => {
  const [rows] = await pool.query(
    'SELECT * FROM live_game_rounds WHERE round_number = ? LIMIT 1',
    [roundNumber]
  );
  return rows[0] || null;
};

/**
 * Increment pot coin totals for a specific seat atomically
 * (Used when a user bets on Seat A, B, or C)
 */
export const updateSeatCoinTotals = async (connection, roundId, seat, coins) => {
  const validSeats = {
    'A': 'total_seat_a_coins',
    'B': 'total_seat_b_coins',
    'C': 'total_seat_c_coins'
  };

  const dbClient = connection || pool;
  const upperSeat = String(seat).toUpperCase();

  if (validSeats[upperSeat]) {
    const seatCol = validSeats[upperSeat];
    const sql = `
      UPDATE live_game_rounds 
      SET \`${seatCol}\` = \`${seatCol}\` + ?,
          total_bets_amount = total_bets_amount + ?
      WHERE id = ? AND status = 'open'
    `;
    const [result] = await dbClient.query(sql, [coins, coins, roundId]);
    return result.affectedRows > 0;
  } else {
    // For Greedy or general games without A/B/C
    const sql = `
      UPDATE live_game_rounds 
      SET total_bets_amount = total_bets_amount + ?
      WHERE id = ? AND status = 'open'
    `;
    const [result] = await dbClient.query(sql, [coins, roundId]);
    return result.affectedRows > 0;
  }
};

/**
 * Update round status
 */
export const updateRoundStatus = async (roundId, status) => {
  const [result] = await pool.query(
    'UPDATE live_game_rounds SET status = ? WHERE id = ?',
    [status, roundId]
  );
  return result.affectedRows > 0;
};

/**
 * Close round and record winner, payload and earnings
 */
export const closeRound = async (connection, roundId, {
  winnerSeat,
  winnerLevel,
  roundPayload,
  totalPayout = 0,
  coinsEarning = 0
}) => {
  const dbClient = connection || pool;
  const sql = `
    UPDATE live_game_rounds 
    SET status = 'closed',
        winner_seat = ?,
        winner_level = ?,
        round_payload = ?,
        total_payout_amount = ?,
        coins_earning = ?,
        end_time = NOW()
    WHERE id = ? AND status IN ('open', 'betting_ended')
  `;

  const [result] = await dbClient.query(sql, [
    winnerSeat,
    winnerLevel,
    roundPayload ? JSON.stringify(roundPayload) : null,
    totalPayout,
    coinsEarning,
    roundId
  ]);

  return result.affectedRows > 0;
};

/**
 * Get last N closed rounds for history / client view
 */
export const getLastClosedRounds = async (gameType, limit = 10) => {
  const [rows] = await pool.query(
    `SELECT id, round_number, game_type, winner_seat, winner_level, 
            round_payload, total_seat_a_coins, total_seat_b_coins, total_seat_c_coins,
            total_bets_amount, total_payout_amount, coins_earning, start_time, end_time, created_at
     FROM live_game_rounds 
     WHERE game_type = ? AND status = 'closed'
     ORDER BY id DESC LIMIT ?`,
    [gameType, Number(limit)]
  );
  return rows;
};

/**
 * Get today's total earnings / profit and history count
 */
export const getTodayGameSummary = async (gameType) => {
  const sql = `
    SELECT 
      COUNT(*) AS total_rounds,
      COALESCE(SUM(total_bets_amount), 0) AS total_bets,
      COALESCE(SUM(total_payout_amount), 0) AS total_payout,
      COALESCE(SUM(coins_earning), 0) AS total_earnings
    FROM live_game_rounds
    WHERE game_type = ? AND status = 'closed'
      AND created_at >= CURDATE()
  `;

  const [rows] = await pool.query(sql, [gameType]);
  return rows[0] || { total_rounds: 0, total_bets: 0, total_payout: 0, total_earnings: 0 };
};

/**
 * Get user bet history across rounds
 */
export const getUserGameHistory = async (userId, gameType = null, limit = 20) => {
  let sql = `
    SELECT b.id AS bet_id, b.round_id, b.game_type, b.bet_target, b.bet_amount, 
           b.payout_amount, b.status AS bet_status, b.created_at AS bet_time,
           r.round_number, r.winner_seat, r.winner_level, r.status AS round_status
    FROM live_game_bets b
    JOIN live_game_rounds r ON r.id = b.round_id
    WHERE b.user_id = ?
  `;
  const params = [userId];

  if (gameType) {
    sql += ' AND b.game_type = ?';
    params.push(gameType);
  }

  sql += ' ORDER BY b.id DESC LIMIT ?';
  params.push(Number(limit));

  const [rows] = await pool.query(sql, params);
  return rows;
};
